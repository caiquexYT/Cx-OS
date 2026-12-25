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
        Object.assign(dados, { mostrarDiaHora: true, relogioDia: true, relogioData: true, relogioHora: true, relogioSegundos: false, relogio12h: false, relogioEstilo: "tracado", relogioTamanho: 1, relogioOpacidade: 1, relogioSombra: true, relogioX: 0.5, relogioY: 0.37, relogioTravado: false, corTexto: "" });
    }
    property alias material: dados.material // "solido", "tingido" ou "vidro"
    property alias movimento: dados.movimento // "normal", "reduzido" ou "nenhum"
    property alias densidade: dados.densidade // "compacta", "normal" ou "confortavel"
    property alias cantos: dados.cantos // "quadrado", "padrao" ou "arredondado"
    property alias sombras: dados.sombras
    property alias barraTopo: dados.barraTopo
    // Economia automática: bateria abaixo de 20% ou pouca memória livre desligam o vidro e encurtam o movimento.
    property bool poucaMemoria: false
    readonly property bool economia: poucaMemoria || (UPower.onBattery && (UPower.displayDevice?.percentage ?? 1) < 0.2)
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

    // Valores de fábrica dos atalhos que a pessoa pode trocar (hyprland.lua usa os mesmos).
    readonly property var atalhosPadrao: ({
            arquivos: "SUPER + E",
            bloquear: "SUPER + L",
            area: "SUPER + D",
            visaoGeral: "SUPER + Tab",
            ajustes: "SUPER + I"
        })

    // Cor de destaque: valor usado pela interface e o nome que os apps (libadwaita) entendem (design/tokens.json).
    readonly property var destaques: Tokens.destaques

    // Temas: os valores de fábrica da aparência e da barra. Só estas chaves entram em presets,
    // "desfazer" e arquivos de tema (que são só dados: nada é executado).
    readonly property var aparenciaPadrao: ({ tema: "escuro", destaque: "#2b2d31", material: "solido", movimento: "normal", densidade: "normal", cantos: "padrao", sombras: true, altoContraste: false, textoEscala: 1, barraCentro: true, barraTopo: false, mostrarPesquisa: true, papel: "" })
    // Os presets não trocam o papel de parede nem a barra.
    readonly property var presets: ({
            "padrao": { tema: "escuro", destaque: "#2b2d31", material: "solido", movimento: "normal", densidade: "normal", cantos: "padrao", sombras: true, altoContraste: false, textoEscala: 1 },
            "leve": { material: "solido", movimento: "nenhum", densidade: "compacta", cantos: "quadrado", sombras: false },
            "acessivel": { material: "solido", movimento: "nenhum", altoContraste: true, textoEscala: 1.25 }
        })
    property var anterior: null // estado antes da última mudança, para desfazer

    function valorValido(chave, v) {
        const listas = { tema: ["auto", "claro", "escuro"], material: ["solido", "tingido", "vidro"], movimento: ["normal", "reduzido", "nenhum"], densidade: ["compacta", "normal", "confortavel"], cantos: ["quadrado", "padrao", "arredondado"], destaque: destaques.map(d => d[0]) };
        if (typeof v !== typeof aparenciaPadrao[chave])
            return false;
        if (chave === "textoEscala")
            return v >= 1 && v <= 2;
        return !(chave in listas) || listas[chave].includes(v);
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

    function desfazer() {
        if (anterior)
            aplicarAparencia(anterior);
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
        usuario.setText(["-- Gerado pelos Ajustes do Cx OS.", `cx_atalhos = ${lua(atalhos)}`, `cx_telas = ${lua(telas)}`, `cx_teclado = ${lua(teclado)}`, `cx_claro = ${!escuro}`, `cx_opaco = ${materialAtivo !== "vidro"}`, `cx_movimento = ${lua(movimentoAtivo)}`, `cx_entrada = ${lua(entrada)}`, `cx_cantos = ${lua(cantos)}`, `cx_sombras = ${sombras}`, `cx_cursor = ${cursorTamanho}`, ""].join("\n"));
    }

    function aplicarTema() {
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", escuro ? "prefer-dark" : "default"]);
        gtk.setText(`[Settings]\ngtk-application-prefer-dark-theme=${escuro}\ngtk-decoration-layout=:\n`);
        const nome = destaques.find(d => d[0] === destaque)?.[1] ?? "blue";
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "accent-color", nome]);
        aplicarHyprland();
    }

    function aplicarEnergia() {
        const ouvinte = (minutos, faz, desfaz) => minutos ? `listener {\n    timeout = ${minutos * 60}\n    on-timeout = ${faz}\n${desfaz ? `    on-resume = ${desfaz}\n` : ""}}\n` : "";
        const tela = acao => `hyprctl dispatch 'hl.dsp.dpms({ action = "${acao}" })'`;
        hypridle.setText(`general {\n    lock_cmd = ${comando} lock lock\n    before_sleep_cmd = loginctl lock-session\n    after_sleep_cmd = ${tela("on")}\n}\n` + ouvinte(bloquearMin, "loginctl lock-session", "") + ouvinte(telaMin, tela("off"), tela("on")) + ouvinte(suspenderMin, "systemctl suspend", ""));
    }

    Component.onCompleted: preparar.running = true

    property bool pronto: false
    onEscuroChanged: if (pronto) aplicarTema()
    onMovimentoAtivoChanged: if (pronto) aplicarHyprland()
    onMaterialAtivoChanged: if (pronto) aplicarHyprland()
    onCantosChanged: if (pronto) aplicarHyprland()
    onSombrasChanged: if (pronto) aplicarHyprland()
    onEconomiaChanged: {
        if (economia && pronto)
            Quickshell.execDetached(["notify-send", qsTr("Economia ligada"), qsTr("Pouca bateria ou memória: vidro e animações reduzidos até melhorar.")]);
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

    Process {
        id: preparar

        command: ["mkdir", "-p", `${root.config}/cxos`, `${root.config}/hypr`, `${root.config}/gtk-3.0`]
        onExited: {
            root.pronto = true;
            root.aplicarTema();
            root.aplicarEnergia();
            if (root.luzNoturna)
                root.aplicarLuz();
        }
    }

    FileView {
        path: `${root.config}/cxos/ajustes.json`
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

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
            property bool sombras: true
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
            property bool naoPerturbe: false
            property var blocos: ["wifi", "bluetooth", "foco", "economia", "luz"]
            property bool historicoCopia: false
            property int avisoSegundos: 5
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
