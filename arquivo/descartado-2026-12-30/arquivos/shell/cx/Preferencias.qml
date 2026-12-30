pragma Singleton

// Escolhas da pessoa, em ~/.config/cxos/ajustes.json. Daqui saem os arquivos que o Hyprland
// (~/.config/hypr/cxos-usuario.lua) e o hypridle (~/.config/hypr/hypridle.conf) leem.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: root

    // No pendrive o usuário não tem senha, então a tela nunca trava (ficaria sem destravar).
    readonly property bool aoVivo: Quickshell.env("CXOS_AO_VIVO") === "1"
    property bool temWindows: false // Windows no menu de arranque da placa-mãe (UEFI)
    function reiniciarNoWindows() {
        Quickshell.execDetached(["pkexec", "/usr/lib/cxos/windows", "reiniciar"]);
    }
    readonly property string config: `${Quickshell.env("HOME")}/.config`
    readonly property string comando: `qs -p ${Quickshell.shellPath("cx.qml")} ipc call`

    property alias tema: dados.tema // "auto" (claro de dia, escuro das 18h às 6h), "claro" ou "escuro"
    readonly property bool escuro: tema === "escuro" || (tema === "auto" && (hora.hours < 6 || hora.hours >= 18))
    property alias papel: dados.papel
    property alias animarFundo: dados.animarFundo
    property alias corFundo: dados.corFundo // vazio = a cor de destaque
    property alias corTexto: dados.corTexto // vazio = conforme o tema
    property alias mostrarDiaHora: dados.mostrarDiaHora
    property alias relogioDia: dados.relogioDia
    property alias relogioData: dados.relogioData
    property alias relogioHora: dados.relogioHora
    property alias relogioSegundos: dados.relogioSegundos
    property alias relogioEstilo: dados.relogioEstilo // "tracado", "fina", "forte" ou "mono"
    property alias relogioTamanho: dados.relogioTamanho
    property alias relogioOpacidade: dados.relogioOpacidade
    property alias relogioSombra: dados.relogioSombra
    property alias relogioX: dados.relogioX // fração da tela: centro do relógio
    property alias relogioY: dados.relogioY // fração da tela: topo do relógio
    property alias relogioTravado: dados.relogioTravado

    function restaurarRelogio() {
        restaurarParte("relogio");
    }
    property alias material: dados.material // "solido", "tingido" ou "vidro"
    property alias movimento: dados.movimento // "normal", "reduzido" ou "nenhum"
    property alias densidade: dados.densidade // "compacta", "normal" ou "confortavel"
    property alias cantos: dados.cantos // "quadrado", "padrao" ou "arredondado"
    property alias sombras: dados.sombras
    property alias barraTopo: dados.barraTopo
    // Economia automática: bateria abaixo do nível escolhido (20% de fábrica) liga o perfil de economia; com
    // pouca bateria ou pouca memória livre, sem vidro e com movimento mais curto.
    property alias economiaNivel: dados.economiaNivel // em %, 0 = nunca
    // Aviso de atualização: opcional e desligado de fábrica (procurar sozinho mostra o endereço IP aos servidores).
    property alias avisarAtualizacoes: dados.avisarAtualizacoes
    property alias ultimaProcura: dados.ultimaProcura // ms desde 1970
    // N-04: minutos minimizado até pausar (0 = nunca). Quem pausa e devolve é /usr/lib/cxos/congelar.
    property alias congelarMin: dados.congelarMin
    property bool poucaMemoria: false
    readonly property bool economiaBateria: economiaNivel > 0 && UPower.onBattery && (UPower.displayDevice?.percentage ?? 1) < economiaNivel / 100
    readonly property bool economia: poucaMemoria || economiaBateria
    readonly property string materialAtivo: economia && material === "vidro" ? "solido" : material
    readonly property string movimentoAtivo: economia && movimento === "normal" ? "reduzido" : movimento
    readonly property bool reduzirMovimento: movimentoAtivo !== "normal"
    property color corPapel: destaque // cor média do papel de parede, para o material tingido
    property alias teclado: dados.teclado
    property alias bloquearMin: dados.bloquearMin
    property alias telaMin: dados.telaMin
    property alias telas: dados.telas
    property alias atalhos: dados.atalhos
    property alias destaque: dados.destaque
    property alias altoContraste: dados.altoContraste
    property alias cursorTamanho: dados.cursorTamanho
    property alias textoEscala: dados.textoEscala
    property alias luzNoturna: dados.luzNoturna
    property alias temperaturaNoturna: dados.temperaturaNoturna
    property alias suspenderMin: dados.suspenderMin
    property alias naoPerturbe: dados.naoPerturbe
    property alias blocos: dados.blocos // ordem das configurações rápidas
    property alias historicoCopia: dados.historicoCopia
    property alias avisoSegundos: dados.avisoSegundos
    property alias mostrarNotas: dados.mostrarNotas
    property alias mostrarUso: dados.mostrarUso
    property alias notasX: dados.notasX
    property alias notasY: dados.notasY
    property alias usoX: dados.usoX
    property alias usoY: dados.usoY
    property alias notas: dados.notas // texto da pessoa: fica fora dos modelos
    property alias bloqueioFundo: dados.bloqueioFundo
    property alias bloqueioData: dados.bloqueioData
    property alias bloqueioAvatar: dados.bloqueioAvatar
    property alias bloqueioRelogio: dados.bloqueioRelogio
    property alias bloqueioMensagem: dados.bloqueioMensagem
    property alias somConjunto: dados.somConjunto
    property alias somEntrada: dados.somEntrada
    property alias somAvisos: dados.somAvisos
    property alias somCaptura: dados.somCaptura
    property alias somVolume: dados.somVolume
    property alias somErro: dados.somErro
    property alias simbolos: dados.simbolos
    property alias simbolosCheios: dados.simbolosCheios
    property alias temaIcones: dados.temaIcones
    property alias mostrarCalendario: dados.mostrarCalendario
    property alias mostrarMusica: dados.mostrarMusica
    property alias mostrarFotos: dados.mostrarFotos
    property alias fotosMinutos: dados.fotosMinutos
    property alias widgetsOpacidade: dados.widgetsOpacidade
    property alias calendarioX: dados.calendarioX
    property alias calendarioY: dados.calendarioY
    property alias musicaX: dados.musicaX
    property alias musicaY: dados.musicaY
    property alias fotosX: dados.fotosX
    property alias fotosY: dados.fotosY
    property alias barraCentro: dados.barraCentro
    property alias mostrarPesquisa: dados.mostrarPesquisa
    property alias mostrarData: dados.mostrarData
    property alias segundos: dados.segundos
    property alias relogio12h: dados.relogio12h
    property alias ocultarBarra: dados.ocultarBarra
    property alias fixados: dados.fixados
    property alias mostrarRecentes: dados.mostrarRecentes
    property alias entrada: dados.entrada
    property alias inicio: dados.inicio
    property alias barraAltura: dados.barraAltura // "pequena", "normal" ou "grande"
    property alias iconeTamanho: dados.iconeTamanho
    property alias fonte: dados.fonte
    property alias opacidadeVidro: dados.opacidadeVidro
    property alias opacidadeJanelas: dados.opacidadeJanelas
    property alias borda: dados.borda // largura da borda das janelas, em pontos
    property alias bordaDestaque: dados.bordaDestaque
    property alias tituloAltura: dados.tituloAltura
    property alias botoesEsquerda: dados.botoesEsquerda
    property alias tituloCentro: dados.tituloCentro
    property alias modeloAtual: dados.modeloAtual
    property alias modelos: dados.modelos // [{ id, nome, valores }]
    // Captura e gravação de tela.
    property alias capModo: dados.capModo // "retangulo", "livre", "janela" ou "tela"
    property alias capFormato: dados.capFormato // "png" ou "jpg"
    property alias capSalvar: dados.capSalvar
    property alias capCopiar: dados.capCopiar
    property alias capPasta: dados.capPasta // vazio = Imagens/Cx OS/Capturas de tela
    property alias capAtraso: dados.capAtraso
    property alias gravFps: dados.gravFps
    property alias gravQualidade: dados.gravQualidade
    property alias gravAltura: dados.gravAltura // 0 = a resolução da tela
    property alias gravCodec: dados.gravCodec
    property alias gravFormato: dados.gravFormato
    property alias gravSistema: dados.gravSistema
    property alias gravMic: dados.gravMic
    property alias gravPasta: dados.gravPasta // vazio = Vídeos/Cx OS/Gravações de tela
    property alias fundoLigado: dados.fundoLigado // gravação em segundo plano, desligada por padrão
    property alias fundoSegundos: dados.fundoSegundos
    property alias textoIdioma: dados.textoIdioma
    readonly property int tituloPixels: ({ pequena: 30, normal: 36, grande: 44 })[tituloAltura] ?? 36
    readonly property var fontes: ["Inter", "Noto Sans", "Noto Serif", "Noto Sans Mono"] // todas vêm instaladas

    // Valores de fábrica dos atalhos que a pessoa pode trocar (hyprland.lua usa os mesmos).
    readonly property var atalhosPadrao: ({
            arquivos: "SUPER + E",
            bloquear: "SUPER + L",
            area: "SUPER + D",
            visaoGeral: "SUPER + Tab",
            ajustes: "SUPER + I",
            captura: "SUPER + SHIFT + S",
            capturaPrint: "Print",
            telaInteira: "SUPER + Print",
            janelaAtiva: "ALT + Print",
            janelaEscolher: "SUPER + ALT + Print",
            gravarArea: "SUPER + SHIFT + R",
            painelGravacao: "SUPER + G",
            gravacaoRapida: "SUPER + ALT + R",
            microfoneGravacao: "SUPER + ALT + M",
            ultimosMomentos: "SUPER + ALT + G",
            textoImagem: "SUPER + SHIFT + T"
        })

    // Cor de destaque: valor usado pela interface e o nome que os apps (libadwaita) entendem (design/tokens.json).
    readonly property var destaques: Tokens.destaques

    // Temas: os valores de fábrica da aparência e da barra. Só estas chaves entram em presets,
    // "desfazer" e arquivos de tema (que são só dados: nada é executado).
    readonly property var aparenciaPadrao: ({ tema: "escuro", destaque: "#2b2d31", material: "solido", movimento: "normal", densidade: "normal", cantos: "padrao", sombras: false, altoContraste: false, textoEscala: 1, barraCentro: true, barraTopo: false, mostrarPesquisa: true, papel: "" })
    // Os presets não trocam o papel de parede nem a barra.
    readonly property var presets: ({
            "padrao": { tema: "escuro", destaque: "#2b2d31", material: "solido", movimento: "normal", densidade: "normal", cantos: "padrao", sombras: false, altoContraste: false, textoEscala: 1 },
            "leve": { material: "solido", movimento: "nenhum", densidade: "compacta", cantos: "quadrado", sombras: false },
            "acessivel": { material: "solido", movimento: "nenhum", altoContraste: true, textoEscala: 1.25 }
        })
    property var anterior: null // estado antes da última mudança, para desfazer

    // Modelos visuais (Super+C): tudo o que muda o visual. Estes são os valores de fábrica.
    readonly property var fabrica: ({ tema: "escuro", destaque: "#2b2d31", altoContraste: false, papel: "", animarFundo: true, corFundo: "",
            mostrarDiaHora: true, relogioDia: true, relogioData: true, relogioHora: true, relogioSegundos: false, relogio12h: false,
            relogioEstilo: "tracado", relogioTamanho: 1, relogioOpacidade: 1, relogioSombra: true, relogioX: 0.5, relogioY: 0.37, relogioTravado: false, corTexto: "",
            barraTopo: false, barraCentro: true, barraAltura: "normal", iconeTamanho: "normal", mostrarPesquisa: true, mostrarData: true, segundos: false, ocultarBarra: false, mostrarRecentes: true,
            cantos: "padrao", sombras: false, material: "solido", opacidadeVidro: 0.85, opacidadeJanelas: 1, movimento: "normal", densidade: "normal",
            borda: 1, bordaDestaque: false, tituloAltura: "normal", botoesEsquerda: false, tituloCentro: false,
            fonte: "Inter", textoEscala: 1, cursorTamanho: 24, avisoSegundos: 5,
            mostrarNotas: false, mostrarUso: false, notasX: 0.84, notasY: 0.08, usoX: 0.015, usoY: 0.08,
            bloqueioFundo: "area", bloqueioData: true, bloqueioAvatar: true, bloqueioRelogio: "normal", bloqueioMensagem: "",
            somConjunto: "nenhum", somEntrada: true, somAvisos: true, somCaptura: true, somVolume: true, somErro: true,
            simbolos: "contorno", simbolosCheios: false, temaIcones: "Papirus",
            mostrarCalendario: false, mostrarMusica: false, mostrarFotos: false, fotosMinutos: 5, widgetsOpacidade: 1,
            calendarioX: 0.84, calendarioY: 0.45, musicaX: 0.015, musicaY: 0.36, fotosX: 0.015, fotosY: 0.58 })
    // Listas de valores, faixas de números ou o formato de textos; o resto só confere o tipo.
    readonly property var regras: ({ tema: ["auto", "claro", "escuro"], material: ["solido", "tingido", "vidro"], movimento: ["normal", "reduzido", "nenhum"],
            densidade: ["compacta", "normal", "confortavel"], cantos: ["quadrado", "padrao", "arredondado"], barraAltura: ["pequena", "normal", "grande"],
            iconeTamanho: ["pequeno", "normal", "grande"], tituloAltura: ["pequena", "normal", "grande"], fonte: fontes, relogioEstilo: ["tracado", "fina", "forte", "mono"],
            destaque: /^#[0-9a-f]{6}$/i, corFundo: /^(#[0-9a-f]{6})?$/i, corTexto: /^(#[0-9a-f]{6})?$/i, papel: /^(\/[^\n]*)?$/,
            textoEscala: { de: 1, ate: 2 }, relogioTamanho: { de: 0.6, ate: 1.8 }, relogioOpacidade: { de: 0.25, ate: 1 }, relogioX: { de: 0, ate: 1 }, relogioY: { de: 0, ate: 1 },
            opacidadeVidro: { de: 0.5, ate: 1 }, opacidadeJanelas: { de: 0.7, ate: 1 }, cursorTamanho: { de: 24, ate: 64 }, borda: { de: 0, ate: 3 }, avisoSegundos: { de: 2, ate: 30 },
            notasX: { de: 0, ate: 1 }, notasY: { de: 0, ate: 1 }, usoX: { de: 0, ate: 1 }, usoY: { de: 0, ate: 1 },
            bloqueioFundo: ["area", "ondas", "cor"], bloqueioRelogio: ["normal", "grande"], bloqueioMensagem: /^[^\n]{0,80}$/,
            somConjunto: ["nenhum", "suave", "nitido"], simbolos: ["contorno", "arredondado", "reto"], temaIcones: ["Papirus", "Adwaita"],
            fotosMinutos: [1, 5, 30], widgetsOpacidade: { de: 0.5, ate: 1 }, calendarioX: { de: 0, ate: 1 }, calendarioY: { de: 0, ate: 1 },
            musicaX: { de: 0, ate: 1 }, musicaY: { de: 0, ate: 1 }, fotosX: { de: 0, ate: 1 }, fotosY: { de: 0, ate: 1 } })

    function valorValido(chave, v) {
        if (!(chave in fabrica) || typeof v !== typeof fabrica[chave])
            return false;
        const r = regras[chave];
        if (!r)
            return true;
        if (Array.isArray(r))
            return r.includes(v);
        if (r instanceof RegExp)
            return r.test(v);
        return v >= r.de && v <= r.ate;
    }

    // Cada parte do editor de modelos (e dos Ajustes) volta sozinha ao valor de fábrica.
    readonly property var partes: ({
            cores: ["tema", "destaque", "altoContraste"],
            fundo: ["papel", "corFundo", "animarFundo"],
            relogio: ["mostrarDiaHora", "relogioDia", "relogioData", "relogioHora", "relogioSegundos", "relogio12h", "relogioEstilo", "relogioTamanho", "relogioOpacidade", "relogioSombra", "relogioX", "relogioY", "relogioTravado", "corTexto"],
            widgets: ["mostrarNotas", "mostrarUso", "mostrarCalendario", "mostrarMusica", "mostrarFotos", "fotosMinutos", "widgetsOpacidade", "notasX", "notasY", "usoX", "usoY", "calendarioX", "calendarioY", "musicaX", "musicaY", "fotosX", "fotosY"],
            bloqueio: ["bloqueioFundo", "bloqueioData", "bloqueioAvatar", "bloqueioRelogio", "bloqueioMensagem"],
            sons: ["somConjunto", "somEntrada", "somAvisos", "somCaptura", "somVolume", "somErro"],
            icones: ["simbolos", "simbolosCheios", "temaIcones"],
            barra: ["barraTopo", "barraCentro", "barraAltura", "iconeTamanho", "mostrarPesquisa", "mostrarData", "segundos", "ocultarBarra", "mostrarRecentes", "avisoSegundos"],
            janelas: ["cantos", "sombras", "material", "opacidadeVidro", "opacidadeJanelas", "borda", "bordaDestaque", "tituloAltura", "botoesEsquerda", "tituloCentro", "movimento", "densidade"],
            letras: ["fonte", "textoEscala", "cursorTamanho"]
        })

    function atuais(chaves) {
        const v = {};
        for (const c of chaves)
            v[c] = root[c];
        return v;
    }

    function restaurarParte(nome) {
        const chaves = partes[nome];
        if (!chaves)
            return;
        anterior = atuais(chaves);
        for (const c of chaves)
            root[c] = fabrica[c];
        aplicarTema();
        aplicarAcessibilidade();
    }

    function aparenciaAtual() {
        const atual = {};
        for (const c of Object.keys(aparenciaPadrao))
            atual[c] = root[c];
        return atual;
    }

    function aplicarAparencia(valores) {
        anterior = aparenciaAtual();
        for (const c of Object.keys(aparenciaPadrao)) {
            if (c in valores && valorValido(c, valores[c]))
                root[c] = valores[c];
        }
        aplicarTema();
        aplicarAcessibilidade();
    }

    // Volta o que a última mudança (aparência ou parte) tinha antes; apertar de novo refaz.
    function desfazer() {
        const v = anterior;
        if (!v)
            return;
        anterior = atuais(Object.keys(v));
        for (const c in v) {
            if (valorValido(c, v[c]))
                root[c] = v[c];
        }
        aplicarTema();
        aplicarAcessibilidade();
    }

    // Escuro e Claro não mexem no que é acessibilidade: letra grande continua grande.
    readonly property var acessibilidade: ["altoContraste", "textoEscala", "cursorTamanho", "movimento", "avisoSegundos"]

    function semAcessibilidade(valores) {
        const v = Object.assign({}, valores);
        for (const c of acessibilidade)
            delete v[c];
        return v;
    }

    readonly property var modelosProntos: [
        { id: "escuro", nome: qsTr("Escuro"), valores: semAcessibilidade(fabrica) },
        { id: "claro", nome: qsTr("Claro"), valores: semAcessibilidade(Object.assign({}, fabrica, { tema: "claro" })) }
    ]
    readonly property var todosModelos: modelosProntos.concat(modelos)
    property bool aplicando: false

    function modelo(id) {
        return todosModelos.find(m => m.id === id) ?? null;
    }

    function meuModelo(id) {
        return modelos.some(m => m.id === id);
    }

    function valoresAtuais() {
        const v = {};
        for (const c of Object.keys(fabrica))
            v[c] = root[c];
        return v;
    }

    // Aplica um modelo inteiro; o que ele não tiver (ou vier inválido) fica de fábrica.
    function aplicarModelo(id) {
        const m = modelo(id);
        if (!m)
            return;
        anterior = aparenciaAtual();
        // O que a pessoa mudou em cima do Escuro ou do Claro não se perde na troca.
        const base = modelosProntos.find(p => p.id === modeloAtual);
        if (base && id !== modeloAtual && Object.keys(base.valores).some(c => root[c] !== base.valores[c])) {
            const atual = valoresAtuais();
            if (!modelos.some(x => JSON.stringify(x.valores) === JSON.stringify(atual)))
                guardarModelo(qsTr("Antes da troca"), atual);
        }
        aplicando = true;
        modeloAtual = id;
        for (const c of Object.keys(fabrica)) {
            if (c in m.valores && valorValido(c, m.valores[c]))
                root[c] = m.valores[c];
            else if (!acessibilidade.includes(c))
                root[c] = fabrica[c];
        }
        aplicando = false;
        aplicarTema();
        aplicarAcessibilidade();
    }

    // Um modelo seu em uso guarda cada mudança na hora; os prontos (Escuro e Claro) nunca mudam.
    readonly property string retrato: JSON.stringify(valoresAtuais())
    onRetratoChanged: {
        if (pronto && !aplicando && meuModelo(modeloAtual))
            modelos = modelos.map(m => m.id === modeloAtual ? { id: m.id, nome: m.nome, valores: valoresAtuais() } : m);
    }

    function guardarModelo(nome, valores) {
        const id = "m" + Date.now() + Math.floor(Math.random() * 1000);
        modelos = modelos.concat([{ id: id, nome: nome, valores: valores }]);
        return id;
    }

    function criarModelo() {
        modeloAtual = guardarModelo(qsTr("Meu modelo %1").arg(modelos.length + 1), valoresAtuais());
        return modeloAtual;
    }

    function duplicarModelo(id) {
        const m = modelo(id);
        return m ? guardarModelo(qsTr("%1 (cópia)").arg(m.nome), Object.assign({}, m.valores)) : "";
    }

    function renomearModelo(id, nome) {
        const n = nome.trim().slice(0, 40);
        if (n)
            modelos = modelos.map(m => m.id === id ? { id: m.id, nome: n, valores: m.valores } : m);
    }

    function apagarModelo(id) {
        const atual = modeloAtual === id;
        modelos = modelos.filter(m => m.id !== id);
        if (atual)
            aplicarModelo("escuro");
    }

    // Arquivo de modelo (só dados): devolve o id ou "" se não for um modelo válido.
    function importarModelo(texto) {
        try {
            const d = JSON.parse(texto);
            if (d.cxos !== "modelo" || typeof d.nome !== "string" || typeof d.valores !== "object")
                return "";
            const nome = d.nome.trim().slice(0, 40) || qsTr("Importado");
            const valores = {};
            for (const c of Object.keys(fabrica))
                valores[c] = c in d.valores && valorValido(c, d.valores[c]) ? d.valores[c] : acessibilidade.includes(c) ? root[c] : fabrica[c];
            const igual = modelos.find(m => m.nome === nome && JSON.stringify(m.valores) === JSON.stringify(valores));
            return igual ? igual.id : guardarModelo(nome, valores);
        } catch (e) {
            return "";
        }
    }

    function mudar(chave, objeto) {
        root[chave] = Object.assign({}, root[chave], objeto);
    }

    function mudarEntrada(objeto) {
        mudar("entrada", objeto);
        aplicarHyprland();
    }

    // Ids gravados sem ".desktop"; comparar ignora maiúsculas (o mesmo app aparece das duas formas).
    function fixado(id) {
        return fixados.some(f => f.toLowerCase() === id.toLowerCase());
    }

    function fixar(id, sim) {
        const outros = fixados.filter(f => f.toLowerCase() !== id.toLowerCase());
        fixados = sim ? outros.concat([id]) : outros;
    }

    function aplicarLuz() {
        const liga = luzNoturna ? `exec hyprsunset --temperature ${temperaturaNoturna}` : "true";
        Quickshell.execDetached(["sh", "-c", `pkill -x hyprsunset; sleep 0.3; ${liga}`]);
    }

    function aplicarAcessibilidade() {
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "text-scaling-factor", `${textoEscala}`]);
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "cursor-size", `${cursorTamanho}`]);
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.a11y.interface", "high-contrast", `${altoContraste}`]);
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "font-name", `${fonte} 11`]);
        // Menos movimento também nos programas, que leem isto pelo portal (D-29).
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "enable-animations", `${movimentoAtivo === "normal"}`]);
        Quickshell.execDetached(["hyprctl", "setcursor", "Adwaita", `${cursorTamanho}`]);
    }

    function atalho(nome) {
        return atalhos[nome] ?? atalhosPadrao[nome];
    }

    // Texto Lua. As chaves e valores vêm só de listas fixas da própria interface.
    function lua(objeto) {
        if (typeof objeto === "object")
            return `{ ${Object.entries(objeto).map(([c, v]) => `[${JSON.stringify(c)}] = ${lua(v)}`).join(", ")} }`;
        return JSON.stringify(objeto);
    }

    function aplicarHyprland() {
        usuario.setText(["-- Gerado pelos Ajustes do Cx OS.", `cx_atalhos = ${lua(atalhos)}`, `cx_telas = ${lua(telas)}`, `cx_teclado = ${lua(teclado)}`, `cx_claro = ${!escuro}`, `cx_opaco = ${materialAtivo !== "vidro"}`, `cx_movimento = ${lua(movimentoAtivo)}`, `cx_entrada = ${lua(entrada)}`, `cx_cantos = ${lua(cantos)}`, `cx_sombras = ${sombras}`, `cx_cursor = ${cursorTamanho}`, `cx_fonte = ${lua(fonte)}`, `cx_opacidade = ${opacidadeJanelas}`, `cx_borda = ${borda}`, `cx_borda_cor = ${bordaDestaque ? lua((escuro && destaque === destaques[0][0] ? destaques[0][3] : destaque).slice(1)) : "nil"}`, `cx_titulo = ${tituloPixels}`, `cx_botoes = ${lua(botoesEsquerda ? "left" : "right")}`, `cx_titulo_centro = ${tituloCentro}`, `cx_icones = ${lua(temaIcones)}`, ""].join("\n"));
    }

    function aplicarTema() {
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", escuro ? "prefer-dark" : "default"]);
        gtk.setText(`[Settings]\ngtk-application-prefer-dark-theme=${escuro}\ngtk-decoration-layout=:\n`);
        const nome = destaques.find(d => d[0] === destaque)?.[1] ?? "blue";
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "accent-color", nome]);
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "icon-theme", temaIcones]);
        aplicarHyprland();
        // Os ícones da própria interface só mudam quando ela abre de novo.
        if (temaIcones !== (Quickshell.env("QS_ICON_THEME") || "Papirus"))
            Quickshell.execDetached(["sh", "-c", 'i=/etc/xdg/quickshell/cxos/cx.qml; sleep 0.5; qs -p "$i" kill; sleep 0.5; QS_ICON_THEME="$0" exec qs -p "$i" -n -d', temaIcones]);
    }

    function aplicarEnergia() {
        const ouvinte = (minutos, faz, desfaz) => minutos ? `listener {\n    timeout = ${minutos * 60}\n    on-timeout = ${faz}\n${desfaz ? `    on-resume = ${desfaz}\n` : ""}}\n` : "";
        const tela = acao => `hyprctl dispatch 'hl.dsp.dpms({ action = "${acao}" })'`;
        hypridle.setText(`general {\n    lock_cmd = ${comando} lock lock\n    before_sleep_cmd = loginctl lock-session\n    after_sleep_cmd = ${tela("on")}\n}\n` + ouvinte(bloquearMin, "loginctl lock-session", "") + ouvinte(telaMin, tela("off"), tela("on")) + ouvinte(suspenderMin, "systemctl suspend", ""));
    }

    Component.onCompleted: {
        preparar.running = true;
        desfocar();
    }

    // Tela de bloqueio: a foto escolhida é desfocada uma vez, aqui, e não em tempo real.
    readonly property string papelDesfocado: `${Quickshell.env("HOME")}/.local/state/cxos/desfocado.jpg`
    onPapelChanged: desfocar()

    function desfocar() {
        if (papel)
            Quickshell.execDetached(["sh", "-c", 'mkdir -p "${2%/*}" && ffmpeg -loglevel error -y -i "$1" -vf "scale=640:-2,gblur=sigma=10" -frames:v 1 "$2.tmp.jpg" && mv "$2.tmp.jpg" "$2"', "sh", papel, papelDesfocado]);
    }

    property bool pronto: false
    onEscuroChanged: if (pronto) aplicarTema()
    onMovimentoAtivoChanged: if (pronto) {
        aplicarHyprland();
        aplicarAcessibilidade();
    }
    onMaterialAtivoChanged: if (pronto) aplicarHyprland()
    onCantosChanged: if (pronto) aplicarHyprland()
    onSombrasChanged: if (pronto) aplicarHyprland()
    onFonteChanged: if (pronto) { aplicarAcessibilidade(); aplicarHyprland(); }
    onTextoEscalaChanged: if (pronto) aplicarAcessibilidade()
    onCursorTamanhoChanged: if (pronto) { aplicarAcessibilidade(); aplicarHyprland(); }
    onAltoContrasteChanged: if (pronto) aplicarAcessibilidade()
    onDestaqueChanged: if (pronto) aplicarTema()
    onTemaIconesChanged: if (pronto) aplicarTema()
    onOpacidadeJanelasChanged: if (pronto) aplicarHyprland()
    onBordaChanged: if (pronto) aplicarHyprland()
    onBordaDestaqueChanged: if (pronto) aplicarHyprland()
    onTituloPixelsChanged: if (pronto) aplicarHyprland() // não onTituloAlturaChanged: os pixels ainda seriam os de antes
    onBotoesEsquerdaChanged: if (pronto) aplicarHyprland()
    onTituloCentroChanged: if (pronto) aplicarHyprland()
    property bool manterAcordado: false // "Não suspender" das configurações rápidas; vale até sair

    // Bateria baixa: um aviso calmo em 15% e outro em 7%, uma vez por descarga.
    readonly property int nivelBateria: {
        const p = Math.round((UPower.displayDevice?.percentage ?? 1) * 100);
        // isLaptopBattery: sem ele, a carga ainda não lida (0) avisaria "Bateria em 0%".
        return !UPower.onBattery || !UPower.displayDevice?.isLaptopBattery || p > 15 ? 100 : p > 7 ? 15 : 7;
    }
    property int bateriaAvisada: 100
    onNivelBateriaChanged: {
        if (nivelBateria < bateriaAvisada)
            Quickshell.execDetached(["notify-send", "-a", "Cx OS", "-u", nivelBateria === 7 ? "critical" : "normal", qsTr("Bateria em %1%").arg(Math.round(UPower.displayDevice.percentage * 100)), nivelBateria === 7 ? qsTr("Salve o que está fazendo e ligue o carregador.") : qsTr("Quando puder, ligue o carregador.")]);
        bateriaAvisada = nivelBateria;
    }

    // O perfil de antes fica gravado: volta a ele na tomada, mesmo se a interface reiniciar no meio.
    function ajustarPerfil() {
        if (economiaBateria) {
            if (!dados.perfilAntes)
                dados.perfilAntes = PowerProfiles.profile === PowerProfile.Performance ? "performance" : PowerProfiles.profile === PowerProfile.PowerSaver ? "power-saver" : "balanced";
            Quickshell.execDetached(["powerprofilesctl", "set", "power-saver"]);
        } else if (dados.perfilAntes) {
            // quem escolheu Desempenho com a bateria baixa continua nele
            if (PowerProfiles.profile !== PowerProfile.Performance)
                Quickshell.execDetached(["powerprofilesctl", "set", dados.perfilAntes]);
            dados.perfilAntes = "";
        }
    }
    onEconomiaBateriaChanged: if (pronto) ajustarPerfil()

    onEconomiaChanged: {
        if (economia && pronto)
            Quickshell.execDetached(["notify-send", qsTr("Economia ligada"), qsTr("Pouca bateria ou memória: economia até melhorar, sem vidro e com menos animação.")]);
    }

    SystemClock {
        id: hora

        precision: SystemClock.Hours
    }

    // Só lê a memória uma vez por minuto; abaixo de 10% livre conta como pouca.
    FileView {
        id: meminfo

        path: "/proc/meminfo"
        printErrors: false
        onLoaded: {
            const t = text();
            const n = c => Number(t.match(new RegExp(c + ":\\s+(\\d+)"))?.[1] ?? 0);
            root.poucaMemoria = n("MemAvailable") < n("MemTotal") * 0.1;
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: meminfo.reload()
    }

    // N-09: de 5 em 5 minutos anota quanto processador cada programa usou (fica só no computador).
    Timer {
        interval: 300000
        repeat: true
        triggeredOnStart: true
        running: root.pronto && !root.aoVivo
        onTriggered: Quickshell.execDetached(["/usr/lib/cxos/consumo"])
    }

    Process {
        command: ["/usr/lib/cxos/congelar"]
        running: root.pronto && root.congelarMin > 0
    }

    Process {
        running: true
        command: ["/usr/lib/cxos/windows"]
        onExited: codigo => root.temWindows = codigo === 0
    }

    Process {
        id: preparar

        command: ["mkdir", "-p", `${root.config}/cxos`, `${root.config}/hypr`, `${root.config}/gtk-3.0`]
        onExited: {
            root.pronto = true;
            root.aplicarTema();
            root.aplicarEnergia();
            root.ajustarPerfil();
            if (root.luzNoturna)
                root.aplicarLuz();
        }
    }

    FileView {
        path: `${root.config}/cxos/ajustes.json`
        blockLoading: true
        // Gravar na hora e uma vez por leva: gravando em segundo plano, o Quickshell relê a versão anterior
        // no meio de uma sequência de mudanças e desfaz parte delas (visto na VM no "Voltar ao padrão").
        blockWrites: true
        printErrors: false
        onAdapterUpdated: Qt.callLater(writeAdapter)

        JsonAdapter {
            id: dados

            property string tema: "escuro"
            property string papel: ""
            property bool animarFundo: true
            property string corFundo: ""
            property string corTexto: ""
            property bool mostrarDiaHora: true
            property bool relogioDia: true
            property bool relogioData: true
            property bool relogioHora: true
            property bool relogioSegundos: false
            property string relogioEstilo: "tracado"
            property real relogioTamanho: 1
            property real relogioOpacidade: 1
            property bool relogioSombra: true
            property real relogioX: 0.5
            property real relogioY: 0.37
            property bool relogioTravado: false
            property string material: "solido"
            property string movimento: "normal"
            property string densidade: "normal"
            property string cantos: "padrao"
            property bool sombras: false
            property bool barraTopo: false
            property string teclado: "br"
            property int bloquearMin: 10
            property int telaMin: 15
            property var telas: ({})
            property var atalhos: ({})
            property string destaque: "#2b2d31"
            property bool altoContraste: false
            property int cursorTamanho: 24
            property real textoEscala: 1
            property bool luzNoturna: false
            property int temperaturaNoturna: 4000
            property int suspenderMin: 0
            property bool avisarAtualizacoes: false
            property real ultimaProcura: 0
            property int congelarMin: 0
            property int economiaNivel: 20
            property string perfilAntes: ""
            property bool naoPerturbe: false
            property var blocos: ["wifi", "bluetooth", "foco", "economia", "luz"]
            property bool historicoCopia: false
            property int avisoSegundos: 5
            property bool mostrarNotas: false
            property bool mostrarUso: false
            property real notasX: 0.84
            property real notasY: 0.08
            property real usoX: 0.015
            property real usoY: 0.08
            property string notas: ""
            property string bloqueioFundo: "area"
            property bool bloqueioData: true
            property bool bloqueioAvatar: true
            property string bloqueioRelogio: "normal"
            property string bloqueioMensagem: ""
            property string somConjunto: "nenhum"
            property bool somEntrada: true
            property bool somAvisos: true
            property bool somCaptura: true
            property bool somVolume: true
            property bool somErro: true
            property string simbolos: "contorno"
            property bool simbolosCheios: false
            property string temaIcones: "Papirus"
            property bool mostrarCalendario: false
            property bool mostrarMusica: false
            property bool mostrarFotos: false
            property int fotosMinutos: 5
            property real widgetsOpacidade: 1
            property real calendarioX: 0.84
            property real calendarioY: 0.45
            property real musicaX: 0.015
            property real musicaY: 0.36
            property real fotosX: 0.015
            property real fotosY: 0.58
            property bool barraCentro: true
            property bool mostrarPesquisa: true
            property bool mostrarData: true
            property bool segundos: false
            property bool relogio12h: false
            property bool ocultarBarra: false
            property var fixados: ["org.gnome.Nautilus", "firefox", "libreoffice-writer", "libreoffice-calc", "org.gnome.TextEditor", "org.gnome.Calculator", "cxos-ajustes"]
            property bool mostrarRecentes: true
            property var entrada: ({})
            property var inicio: []
            property string barraAltura: "normal"
            property string iconeTamanho: "normal"
            property string fonte: "Inter"
            property real opacidadeVidro: 0.85
            property real opacidadeJanelas: 1
            property int borda: 1
            property bool bordaDestaque: false
            property string tituloAltura: "normal"
            property bool botoesEsquerda: false
            property bool tituloCentro: false
            property string modeloAtual: "escuro"
            property var modelos: []
            property string capModo: "retangulo"
            property string capFormato: "png"
            property bool capSalvar: true
            property bool capCopiar: true
            property string capPasta: ""
            property int capAtraso: 0
            property int gravFps: 30
            property string gravQualidade: "media"
            property int gravAltura: 0
            property string gravCodec: "h264"
            property string gravFormato: "mp4"
            property bool gravSistema: true
            property bool gravMic: false
            property string gravPasta: ""
            property bool fundoLigado: false
            property int fundoSegundos: 60
            property string textoIdioma: "por+eng"
        }
    }

    FileView {
        id: usuario

        path: `${root.config}/hypr/cxos-usuario.lua`
        preload: false
        onSaved: Quickshell.execDetached(["hyprctl", "reload"])
    }

    FileView {
        id: gtk

        path: `${root.config}/gtk-3.0/settings.ini`
        preload: false
    }

    FileView {
        id: hypridle

        path: `${root.config}/hypr/hypridle.conf`
        preload: false
        onSaved: Quickshell.execDetached(["sh", "-c", "pkill -x hypridle; exec hypridle"])
    }
}
