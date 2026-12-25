pragma Singleton

// Escolhas da pessoa, em ~/.config/cxos/ajustes.json. Daqui saem os arquivos que o Hyprland
// (~/.config/hypr/cxos-usuario.lua) e o hypridle (~/.config/hypr/hypridle.conf) leem.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // No pendrive o usuário não tem senha, então a tela nunca trava (ficaria sem destravar).
    readonly property bool aoVivo: Quickshell.env("CXOS_AO_VIVO") === "1"
    readonly property string config: `${Quickshell.env("HOME")}/.config`
    readonly property string comando: `qs -p ${Quickshell.shellPath("cx.qml")} ipc call`

    property alias escuro: dados.escuro
    property alias papel: dados.papel
    property alias transparencia: dados.transparencia
    property alias reduzirMovimento: dados.reduzirMovimento
    property alias teclado: dados.teclado
    property alias bloquearMin: dados.bloquearMin
    property alias telaMin: dados.telaMin
    property alias telas: dados.telas
    property alias atalhos: dados.atalhos

    // Valores de fábrica dos atalhos que a pessoa pode trocar (hyprland.lua usa os mesmos).
    readonly property var atalhosPadrao: ({
            arquivos: "SUPER + E",
            bloquear: "SUPER + L",
            area: "SUPER + D",
            visaoGeral: "SUPER + Tab",
            ajustes: "SUPER + I"
        })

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
        usuario.setText(["-- Gerado pelos Ajustes do Cx OS.", `cx_atalhos = ${lua(atalhos)}`, `cx_telas = ${lua(telas)}`, `cx_teclado = ${lua(teclado)}`, `cx_claro = ${!escuro}`, `cx_opaco = ${!transparencia}`, `cx_sem_animacao = ${reduzirMovimento}`, ""].join("\n"));
    }

    function aplicarTema() {
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", escuro ? "prefer-dark" : "default"]);
        gtk.setText(`[Settings]\ngtk-application-prefer-dark-theme=${escuro}\ngtk-decoration-layout=:\n`);
        aplicarHyprland();
    }

    function aplicarEnergia() {
        const ouvinte = (minutos, faz, desfaz) => minutos ? `listener {\n    timeout = ${minutos * 60}\n    on-timeout = ${faz}\n${desfaz ? `    on-resume = ${desfaz}\n` : ""}}\n` : "";
        const tela = acao => `hyprctl dispatch 'hl.dsp.dpms({ action = "${acao}" })'`;
        hypridle.setText(`general {\n    lock_cmd = ${comando} lock lock\n    before_sleep_cmd = loginctl lock-session\n    after_sleep_cmd = ${tela("on")}\n}\n` + ouvinte(bloquearMin, "loginctl lock-session", "") + ouvinte(telaMin, tela("off"), tela("on")));
    }

    Component.onCompleted: preparar.running = true

    Process {
        id: preparar

        command: ["mkdir", "-p", `${root.config}/cxos`, `${root.config}/hypr`, `${root.config}/gtk-3.0`]
        onExited: root.aplicarEnergia()
    }

    FileView {
        path: `${root.config}/cxos/ajustes.json`
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: dados

            property bool escuro: false
            property string papel: ""
            property bool transparencia: true
            property bool reduzirMovimento: false
            property string teclado: "br"
            property int bloquearMin: 10
            property int telaMin: 15
            property var telas: ({})
            property var atalhos: ({})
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
