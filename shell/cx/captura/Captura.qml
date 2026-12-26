// Captura e gravação: junta os atalhos, a tela de escolha, o gravador, o painel e as janelas.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.cx
import qs.cx.captura

Scope {
    id: captura

    readonly property string quadros: `${Quickshell.env("XDG_RUNTIME_DIR")}/cxos-captura/quadros`
    property string finalidade: "foto" // "foto", "video" ou "texto"
    property string modo: "retangulo" // "retangulo", "livre", "janela" ou "tela"
    readonly property alias gravador: gravador
    readonly property var editor: editor
    readonly property var previa: previa

    function monitorAtual() {
        return Hyprland.focusedMonitor?.name ?? Quickshell.screens[0]?.name ?? "";
    }

    function ambiente() {
        return {
            CXOS_PASTA: Preferencias.capPasta,
            CXOS_FORMATO: Preferencias.capFormato,
            CXOS_SALVAR: Preferencias.capSalvar ? "1" : "0",
            CXOS_COPIAR: Preferencias.capCopiar ? "1" : "0",
            CXOS_TITULO: `${Preferencias.tituloPixels}`,
            CXOS_IDIOMA: Preferencias.textoIdioma
        };
    }

    function executar(args, extra) {
        Quickshell.execDetached({ command: ["cxos-captura"].concat(args), environment: Object.assign(ambiente(), extra || {}) });
    }

    // Super+PrtScn: tela inteira (todos os monitores), sempre salva.
    function tela() {
        executar(["tela"], { CXOS_SALVAR: "1" });
    }

    // Alt+PrtScn: a janela em uso.
    function janela() {
        executar(["janela"]);
    }

    // Abre a tela de escolha. Com ela aberta, o mesmo atalho fecha; gravando, Super+Shift+R encerra.
    function abrir(para, comModo) {
        if (para === "video" && gravador.ativo) {
            gravador.parar();
            return;
        }
        if (escolha.active || espera.running) {
            fechar();
            return;
        }
        finalidade = para;
        modo = comModo || (para === "foto" ? Preferencias.capModo : "retangulo");
        espera.interval = para === "foto" ? Preferencias.capAtraso * 1000 : 0;
        espera.restart();
    }

    function fechar() {
        espera.stop();
        congelar.running = false;
        escolha.active = false;
    }

    // Todos os monitores de uma vez: fecha a escolha antes de fotografar.
    function todos() {
        const para = finalidade;
        fechar();
        if (para === "foto")
            depois.restart();
    }

    // r em pontos do monitor; escala = pixels da foto por ponto; mascara = forma livre.
    function concluir(monitor, r, escala, inteira, mascara) {
        const foto = `${quadros}/${monitor.name}.png`;
        const px = [r.x, r.y, r.width, r.height].map(v => `${Math.round(v * escala)}`);
        const para = finalidade;
        fechar();
        if (para === "video") {
            gravador.iniciar(inteira ? ["-o", monitor.name] : ["-g", `${Math.round(monitor.x + r.x)},${Math.round(monitor.y + r.y)} ${Math.round(r.width)}x${Math.round(r.height)}`]);
        } else if (para === "texto") {
            texto.reconhecer(foto, px);
        } else {
            executar(["recorte", foto].concat(px, ["-"], mascara ? [mascara] : []));
        }
    }

    // Super+Alt+R: grava o monitor em uso, sem escolher nada.
    function gravacaoRapida() {
        if (gravador.ativo)
            gravador.parar();
        else
            gravador.iniciar(["-o", monitorAtual()]);
    }

    Timer {
        id: espera

        onTriggered: congelar.running = true
    }

    Timer {
        id: depois

        interval: 200
        onTriggered: captura.tela()
    }

    Process {
        id: congelar

        command: ["cxos-captura", "congelar", captura.quadros].concat(Array.from(Quickshell.screens, s => s.name))
        stderr: StdioCollector {
            id: erroCongelar
        }
        onExited: codigo => {
            if (codigo === 0)
                escolha.active = true;
            else if (erroCongelar.text)
                Quickshell.execDetached(["notify-send", qsTr("Não deu para capturar"), erroCongelar.text.trim()]);
        }
    }

    LazyLoader {
        id: escolha

        Selecao {
            controle: captura
        }
    }

    Gravador {
        id: gravador

        onSalvo: arquivo => previa.abrir(arquivo)
    }
    Gravando {
        gravador: captura.gravador
    }
    Painel {
        id: painel

        controle: captura
    }
    Editor {
        id: editor

        controle: captura
    }
    Previa {
        id: previa
    }
    Texto {
        id: texto

        controle: captura
    }

    IpcHandler {
        target: "captura"

        function abrir(para: string): void {
            captura.abrir(para, "");
        }
        function editar(arquivo: string): void {
            editor.abrir(arquivo);
        }
        function previa(arquivo: string): void {
            previa.abrir(arquivo);
        }
        function painel(): void {
            painel.alternar();
        }
        function fundo(): void {
            gravador.ajustarFundo(captura.monitorAtual());
        }
        function segundoPlano(liga: bool): void {
            Preferencias.fundoLigado = liga;
            gravador.ajustarFundo(captura.monitorAtual());
        }
        function pausar(): void {
            gravador.pausarOuContinuar();
        }
        function rapida(): void {
            captura.gravacaoRapida();
        }
        function estado(): string {
            return `${gravador.estado} ${gravador.segundos}`;
        }
    }

    readonly property var painelGravacao: painel

    // Gravação em segundo plano ligada nos Ajustes: volta junto com a interface (só na abertura;
    // ligar depois passa pelos próprios botões).
    Timer {
        interval: 6000
        running: true
        onTriggered: if (Preferencias.fundoLigado && !gravador.fundoLigado) gravador.ajustarFundo(captura.monitorAtual())
    }
}
