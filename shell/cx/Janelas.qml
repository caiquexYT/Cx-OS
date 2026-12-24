pragma Singleton

// Minimizar no Cx OS é mandar a janela para uma área especial, que ninguém vê (D6).
import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    readonly property string guardadas: "special:minimized"
    property var escondidas: []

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

    function mostrarAreaDeTrabalho() {
        const aqui = Hyprland.toplevels.values.filter(t => t.workspace === Hyprland.focusedWorkspace);
        if (aqui.length) {
            escondidas = aqui.map(t => t.address);
            aqui.forEach(minimizar);
        } else {
            Hyprland.toplevels.values.filter(t => escondidas.includes(t.address) && minimizada(t)).forEach(restaurar);
            escondidas = [];
        }
    }
}
