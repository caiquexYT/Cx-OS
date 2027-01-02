pragma Singleton
// Atualização do Cx OS: procura (no botão, ou uma vez por dia se a pessoa ligou), avisa e pergunta, instala com
// uma cópia antes (/usr/lib/cxos/atualizar) e depois lembra de reiniciar, sem nunca reiniciar sozinho.
// Mora aqui, e não na página dos Ajustes: fechar a janela não pode cortar o pacman no meio (M-18).
// shortcut: se a interface reiniciar durante a instalação, ela termina, mas o sinal na barra some.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.cx
import "Atualizacao.js" as Regra

Singleton {
    id: raiz

    readonly property bool emAndamento: atualizar.running
    property string oQue // "sistema" ou "nvidia"
    property string registro
    property string resultado
    property string codigo // o da última instalação nesta sessão
    readonly property bool terminou: codigo === "ok"
    readonly property string pasta: `${Quickshell.env("HOME")}/.local/state/cxos`
    readonly property string arquivo: `${pasta}/atualizacao.log`

    // Lembrado entre as sessões: última busca, versão oferecida ou recusada, adiamentos e a última falha.
    property var estado: ({})
    property var lista: [] // "pacote antiga -> nova"
    readonly property bool procurando: procurar.running
    property string busca // "", "ha", "em-dia" ou "erro"
    property string notas
    property var pendente: null // reinício pendente: {desde, pacotes}
    property string mudou // o que a última atualização trocou
    property bool voltado: false // falhou e voltou à cópia: vale ao reiniciar
    property bool interrompida: false // o computador desligou no meio
    property bool reabrirInterface: false // cx.qml reabre quando der (destravado e sem gravar)
    property int agora: Date.now() / 1000

    readonly property string versao: estado.versao ?? ""
    readonly property bool avisar: Regra.deveAvisar(versao, estado.ignorada, estado.lembrarEm, agora)
    readonly property bool bateriaBaixa: UPower.onBattery && (UPower.displayDevice?.percentage ?? 1) < 0.2
    readonly property string reinicio: Regra.reinicio(pendente, estado.adiadoAte, agora, bateriaBaixa)
    readonly property var grupos: Regra.grupos(pendente?.pacotes)
    property bool reinicioAvisado: false

    signal abrirPagina

    function guardar(mudancas) {
        estado = Object.assign({}, estado, mudancas);
        guardado.setText(JSON.stringify(estado));
    }

    readonly property string perguntaVersao: qsTr("Há atualizações do Cx OS")
    readonly property string perguntaReinicio: qsTr("Reinicie para terminar a atualização")

    // Já respondida (aqui ou nos Ajustes), a pergunta sai do canto e da central.
    function fecharPergunta(titulo) {
        Avisos.todas.filter(n => n.appName === "Cx OS" && n.summary === titulo).forEach(n => n.dismiss());
    }

    function avisoSimples(titulo, texto) {
        Quickshell.execDetached(["notify-send", "-a", "Cx OS", titulo, texto]);
    }

    function mensagem(c) {
        switch (c) {
        case "ok":
            return qsTr("Atualizado.");
        case "cancelado":
            return qsTr("Atualização cancelada.");
        case "revertido":
            return qsTr("A atualização falhou no meio. O Cx OS voltou à cópia de antes: reinicie quando quiser para terminar de voltar.");
        case "parcial":
            return qsTr("A atualização falhou no meio e não deu para voltar sozinho. Reinicie e escolha \"Voltar a uma cópia anterior\" no menu de inicialização.");
        case "assinatura":
            return qsTr("Atualização recusada: um pacote não passou na conferência de assinatura. Nada mudou no computador.");
        case "sem-espaco":
            return qsTr("Falta espaço no disco. Nada mudou. Apague arquivos e tente de novo.");
        case "sem-internet":
            return qsTr("Não consegui baixar. Nada mudou. Confira a internet e tente de novo.");
        case "base-nova":
            return qsTr("A base lançou uma versão nova que o Cx OS ainda está preparando. Nada mudou; tente de novo amanhã.");
        case "sem-copia":
            return qsTr("Este computador não faz cópia antes de atualizar. Se falhar, não há volta automática.");
        case "ocupado":
            return qsTr("Já há uma atualização em andamento.");
        case "reiniciar-antes":
            return qsTr("Reinicie o computador antes de atualizar de novo.");
        default:
            return c ? qsTr("A atualização falhou. Nada mudou. Veja os detalhes em Ajustes > Atualizações.") : "";
        }
    }

    function buscar(diaria) {
        if (procurar.running || emAndamento)
            return;
        procurar.diaria = diaria;
        procurar.running = true;
    }

    // A checagem só existe quando a pessoa liga: desligada, nada aqui usa a rede.
    function conferir() {
        agora = Date.now() / 1000;
        if (!Preferencias.pronto || Preferencias.aoVivo)
            return;
        if (Preferencias.atualizacaoDiaria && !(estado.tentarEm > agora)
                && Regra.deveProcurar(new Date(), true, Preferencias.atualizacaoHora, estado.ultimaBusca))
            buscar(true);
        conferirNoite();
    }

    function responder(acao) {
        if (acao !== "ver")
            fecharPergunta(perguntaVersao);
        if (acao === "agora")
            sistema(false);
        else if (acao === "amanha")
            guardar({ lembrarEm: Regra.amanha(new Date()) });
        else if (acao === "ver")
            verNotas();
        else if (acao === "nao")
            guardar({ ignorada: versao });
    }

    function verNotas() {
        buscarNotas.running = true;
        abrirPagina();
    }

    function limpar() {
        if (emAndamento)
            return;
        registro = "";
        resultado = "";
        codigo = "";
    }

    function instalar(comando, nome) {
        if (emAndamento)
            return;
        limpar();
        oQue = nome;
        // A saída vai para um arquivo, e não para um cano da interface: se a interface cair ou reiniciar,
        // o pacman continua e termina. O "tail" do fim só entrega o registro depois de ele acabar.
        atualizar.command = ["sh", "-c", "f=$0; mkdir -p \"${f%/*}\"; setsid -f -w \"$@\" >\"$f\" 2>&1; c=$?; tail -n 200 \"$f\"; exit $c", arquivo].concat(comando);
        atualizar.running = true;
    }

    function sistema(semCopia) {
        fecharPergunta(perguntaVersao);
        instalar(["pkexec", "/usr/lib/cxos/atualizar"].concat(semCopia ? ["--sem-copia"] : []), "sistema");
    }

    // Reinício: só com um clique da pessoa.
    function reiniciarAgora() {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }

    function reiniciarNoite() {
        fecharPergunta(perguntaReinicio);
        const alvo = Regra.proximaNoite(new Date());
        guardar({ noiteAlvo: alvo, adiadoAte: alvo });
    }

    function aoDesligar() {
        fecharPergunta(perguntaReinicio);
        guardar({ noiteAlvo: 0, adiadoAte: (pendente?.desde ?? agora) + Regra.PRAZO });
    }

    function responderReinicio(acao) {
        if (acao === "agora")
            reiniciarAgora();
        else if (acao === "noite")
            reiniciarNoite();
        else if (acao === "desligar")
            aoDesligar();
    }

    // "À noite": com programa aberto não reinicia (nada de perder trabalho); sem nenhum, avisa e espera 1 minuto.
    function conferirNoite() {
        const quando = Regra.noite(estado.noiteAlvo, agora);
        if (quando === "esperar" || !pendente)
            return;
        guardar({ noiteAlvo: 0, adiadoAte: 0 });
        if (quando === "passou")
            return;
        // Os Ajustes são da própria interface: não guardam trabalho.
        if (Janelas.abertas().some(t => !(t.wayland?.appId ?? "").startsWith("org.quickshell")) || bateriaBaixa) {
            avisoSimples(qsTr("O computador não vai reiniciar sozinho"), qsTr("Há programas abertos ou a bateria está baixa. Salve e reinicie quando quiser."));
            return;
        }
        contagem.running = true;
        prazo.start();
    }

    onReinicioChanged: {
        if (reinicio === "nao") {
            reinicioAvisado = false;
        } else if (!reinicioAvisado) {
            reinicioAvisado = true;
            perguntarReinicio.running = true;
        }
    }

    Component.onCompleted: {
        try {
            estado = JSON.parse(guardado.text() || "{}");
        } catch (e) {
            estado = {};
        }
    }

    Timer {
        interval: 60000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: raiz.conferir()
    }

    Connections {
        target: Preferencias

        function onProntoChanged() {
            Qt.callLater(raiz.conferir);
        }

        function onAtualizacaoDiariaChanged() {
            Qt.callLater(raiz.conferir);
        }

        function onAtualizacaoHoraChanged() {
            Qt.callLater(raiz.conferir);
        }
    }

    FileView {
        id: guardado

        path: `${raiz.pasta}/atualizacao.json`
        blockLoading: true
        printErrors: false
    }

    Process {
        id: procurar

        property bool diaria: false

        command: ["checkupdates", "--nocolor"]
        stdout: StdioCollector {
            id: achados
        }
        onExited: saiu => {
            if (saiu !== 0 && saiu !== 2) {
                raiz.busca = "erro";
                if (procurar.diaria)
                    raiz.guardar({ tentarEm: raiz.agora + 3600 });
                return;
            }
            const texto = saiu === 0 ? achados.text.trim() : "";
            raiz.lista = texto ? texto.split("\n") : [];
            raiz.busca = texto ? "ha" : "em-dia";
            raiz.notas = "";
            const feito = procurar.diaria ? { ultimaBusca: Regra.dia(new Date()), tentarEm: 0 } : {};
            raiz.guardar(Object.assign(feito, { versao: Regra.versaoNova(texto) }));
            if (procurar.diaria && raiz.avisar)
                perguntar.running = true;
        }
    }

    // O aviso pergunta; nenhuma janela abre sozinha.
    Process {
        id: perguntar

        command: ["notify-send", "-a", "Cx OS", "-t", "0", "-A", "agora=" + qsTr("Atualizar agora"), "-A", "amanha=" + qsTr("Lembrar amanhã"),
            "-A", "ver=" + qsTr("Ver o que muda"), "-A", "nao=" + qsTr("Não atualizar"), raiz.perguntaVersao, qsTr("Quer atualizar agora, mais tarde ou nunca?")]
        stdout: SplitParser {
            onRead: acao => raiz.responder(acao)
        }
    }

    Process {
        id: perguntarReinicio

        command: ["notify-send", "-a", "Cx OS", "-t", "0", "-A", "agora=" + qsTr("Reiniciar agora"), "-A", "noite=" + qsTr("À noite"),
            "-A", "desligar=" + qsTr("Quando eu desligar"), raiz.perguntaReinicio, qsTr("Reiniciar agora, à noite ou quando eu desligar?")]
        stdout: SplitParser {
            onRead: acao => raiz.responderReinicio(acao)
        }
    }

    // Fechar ou apertar o aviso cancela; só o minuto inteiro sem resposta reinicia.
    Process {
        id: contagem

        command: ["notify-send", "-a", "Cx OS", "-u", "critical", "-t", "0", "-A", "cancelar=" + qsTr("Não reiniciar"),
            qsTr("Reiniciando em 1 minuto"), qsTr("Você escolheu reiniciar à noite para terminar a atualização.")]
        onExited: prazo.stop()
    }

    Timer {
        id: prazo

        interval: 60000
        onTriggered: raiz.reiniciarAgora()
    }

    Process {
        id: buscarNotas

        command: ["sh", "-c", "s=$(pacman-conf --repo=cxos Server | head -1) && curl -fsSL --max-time 20 \"$s/notas.txt\""]
        stdout: StdioCollector {
            id: textoNotas
        }
        onExited: saiu => raiz.notas = saiu === 0 && textoNotas.text.trim() !== "" ? Regra.semRevisao(textoNotas.text) : qsTr("Não consegui ler as notas desta versão. Confira a internet.")
    }

    Process {
        id: atualizar

        stdout: StdioCollector {
            id: saida
        }
        onExited: saiu => {
            raiz.registro = saida.text;
            const marcas = raiz.registro.match(/^CXOS-RESULTADO \S+$/gm);
            if (saiu === 126 || saiu === 127)
                raiz.codigo = "cancelado";
            else if (raiz.oQue === "sistema" && marcas)
                raiz.codigo = marcas[marcas.length - 1].split(" ")[1];
            else
                raiz.codigo = saiu === 0 ? "ok" : "falhou";
            raiz.resultado = raiz.mensagem(raiz.codigo);
            if (raiz.codigo !== "sem-copia")
                raiz.avisoSimples(qsTr("Atualizações"), raiz.resultado);
            if (raiz.oQue !== "sistema")
                return;
            if (raiz.codigo === "ok") {
                raiz.lista = [];
                raiz.busca = "em-dia";
                raiz.notas = "";
                raiz.guardar({ versao: "", falha: "", lembrarEm: 0 });
                lerSistema.aplicar = true;
            } else if (raiz.codigo !== "cancelado" && raiz.codigo !== "sem-copia") {
                raiz.guardar({ falha: raiz.codigo });
            }
            lerSistema.running = true;
        }
    }

    // O que o ajudante deixou em /var/lib/cxos/atualizacao (reinício pendente, o que mudou).
    Process {
        id: lerSistema

        property bool aplicar: false

        running: true
        command: ["sh", "-c", "b=$(cat /proc/sys/kernel/random/boot_id); d=/var/lib/cxos/atualizacao; echo \"$b\"; echo ----; cat $d/reiniciar 2>/dev/null; echo ----; cat $d/mudou 2>/dev/null; echo ----; grep -qsx \"boot=$b\" $d/voltado && echo sim; echo ----; [ -e $d/em-andamento ] && ! grep -qsx \"boot=$b\" $d/em-andamento && echo sim; true"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.split("----\n");
                raiz.pendente = Regra.pendente(p[1] ?? "", (p[0] ?? "").trim());
                raiz.mudou = p[2] ?? "";
                raiz.voltado = (p[3] ?? "").trim() === "sim";
                raiz.interrompida = (p[4] ?? "").trim() === "sim" && !raiz.emAndamento;
                // Sem reinício, vale já tudo o que der: a interface nova abre no lugar da antiga.
                if (lerSistema.aplicar && Regra.trocaInterface(raiz.mudou))
                    raiz.reabrirInterface = true;
                lerSistema.aplicar = false;
            }
        }
    }

    // O registro ao vivo, para a página.
    Process {
        id: espiar

        command: ["tail", "-n", "200", raiz.arquivo]
        stdout: StdioCollector {
            onStreamFinished: if (raiz.emAndamento) raiz.registro = text
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: raiz.emAndamento
        onTriggered: espiar.running = true
    }

    IpcHandler {
        function instalar(): void {
            raiz.sistema(false);
        }

        function procurar(): void {
            raiz.buscar(false);
        }

        // Para o teste e para quem for ajudar: o que a atualização sabe agora.
        function estado(): string {
            return JSON.stringify({ estado: raiz.estado, avisar: raiz.avisar, reinicio: raiz.reinicio, codigo: raiz.codigo, em: raiz.emAndamento, lista: raiz.lista.length, notas: raiz.notas.length });
        }

        target: "atualizacoes"
    }
}
