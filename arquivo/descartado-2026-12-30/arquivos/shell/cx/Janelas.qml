pragma Singleton

// Minimizar no Cx OS é mandar a janela para uma área especial, que ninguém vê (D6).
import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    readonly property string guardadas: "special:minimized"
    property var escondidas: []
    // Endereços das janelas, da usada por último para trás (a ordem do Alt+Tab).
    property var ordem: []

    // Janelas que ninguém abriu (teclado do Wine, hospedeira da bandeja): não entram em lista nenhuma.
    function abertas() {
        return Hyprland.toplevels.values.filter(t => t.title !== "Default IME" && t.title !== "cxos-bandeja");
    }

    function recentes() {
        const posicao = t => {
            const i = ordem.indexOf(t.address);
            return i < 0 ? ordem.length : i;
        };
        return abertas().sort((a, b) => posicao(a) - posicao(b));
    }

    Connections {
        target: Hyprland

        function onActiveToplevelChanged() {
            const t = Hyprland.activeToplevel;
            if (t)
                root.ordem = [t.address, ...root.ordem.filter(a => a !== t.address)];
        }
    }

    // M-18: o programa que está abrindo, mostrado na barra até a janela aparecer (ou 15 s).
    property string abrindo: ""

    function abrirApp(app) {
        if (!app)
            return;
        // Contas e arquivos do menu não têm id: não há janela nova a esperar.
        if (app.id) {
            abrindo = app.name;
            fimAbrindo.restart();
        }
        // Com a pausa ligada (N-04), cada programa abre no próprio grupo: a memória é contada nele e pode ir ao zram.
        if (Preferencias.congelarMin > 0) {
            const comando = ["systemd-run", "--user", "--scope", "--quiet", "--collect", "--"];
            for (let i = 0; i < app.command.length; i++)
                comando.push(app.command[i]);
            Quickshell.execDetached({
                command: comando,
                workingDirectory: app.workingDirectory
            });
        } else {
            app.execute();
        }
    }

    Timer {
        id: fimAbrindo

        interval: 15000
        onTriggered: root.abrindo = ""
    }

    Connections {
        target: Hyprland

        function onRawEvent(evento) {
            if (evento.name === "openwindow")
                root.abrindo = "";
        }
    }

    function alvo(t) {
        return `"address:0x${t.address}"`;
    }

    function minimizada(t) {
        return t.workspace?.name === guardadas;
    }

    function focar(t) {
        Hyprland.dispatch(`hl.dsp.focus({ window = ${alvo(t)} })`);
        Hyprland.dispatch(`hl.dsp.window.alter_zorder({ mode = "top", window = ${alvo(t)} })`);
    }

    // Programa pausado (N-04) não atende o pedido de fechar: devolve todos antes.
    function acordar() {
        if (Preferencias.congelarMin > 0)
            Quickshell.execDetached(["pkill", "-USR1", "-f", "/usr/lib/cxos/congelar"]);
    }

    function minimizar(t) {
        Hyprland.dispatch(`hl.dsp.window.move({ window = ${alvo(t)}, workspace = "${guardadas}", follow = false })`);
    }

    function restaurar(t) {
        Hyprland.dispatch(`hl.dsp.window.move({ window = ${alvo(t)}, workspace = "${Hyprland.focusedWorkspace.id}", follow = false })`);
        focar(t);
    }

    function clicar(t) {
        if (minimizada(t))
            restaurar(t);
        else if (t.activated)
            minimizar(t);
        else
            focar(t);
    }

    // Um ícone por app: os fixados primeiro e, depois, os outros que estiverem abertos.
    readonly property var grupos: {
        const tem = DesktopEntries.applications.values.length; // a lista de apps chega depois da barra
        const lista = [];
        for (const id of Preferencias.fixados) {
            const app = tem ? DesktopEntries.heuristicLookup(id) : null;
            if (app)
                lista.push({ chave: app.id, app: app, janelas: [] });
        }
        for (const t of abertas()) {
            if (!(minimizada(t) || t.workspace === Hyprland.focusedWorkspace))
                continue;
            let classe = t.wayland?.appId ?? "";
            if (classe === "org.quickshell")
                classe = "cxos-ajustes"; // as janelas do próprio Cx OS
            const app = tem ? DesktopEntries.heuristicLookup(classe) : null;
            const chave = app?.id ?? classe;
            let grupo = lista.find(g => g.chave === chave);
            if (!grupo)
                lista.push(grupo = { chave: chave, app: app, janelas: [] });
            grupo.janelas.push(t);
        }
        return lista;
    }

    function clicarGrupo(grupo) {
        if (grupo.janelas.length === 0) {
            abrirApp(grupo.app);
        } else if (grupo.janelas.length === 1) {
            clicar(grupo.janelas[0]);
        } else {
            const proxima = grupo.janelas[(grupo.janelas.findIndex(t => t.activated) + 1) % grupo.janelas.length];
            if (minimizada(proxima))
                restaurar(proxima);
            else
                focar(proxima);
        }
    }

    // Super+1 a 0: o app naquela posição da barra (novo = abre outra janela dele).
    function abrirPosicao(n, novo) {
        const grupo = grupos[n];
        if (!grupo)
            return;
        if (novo)
            abrirApp(grupo.app);
        else
            clicarGrupo(grupo);
    }

    // Super+T e Super+B: a barra do monitor em uso recebe o teclado.
    signal focarBarra(bool bandeja)

    function mostrarAreaDeTrabalho() {
        const aqui = abertas().filter(t => t.workspace === Hyprland.focusedWorkspace);
        if (aqui.length) {
            escondidas = aqui.map(t => t.address);
            aqui.forEach(minimizar);
        } else {
            Hyprland.toplevels.values.filter(t => escondidas.includes(t.address) && minimizada(t)).forEach(restaurar);
            escondidas = [];
        }
    }
}
