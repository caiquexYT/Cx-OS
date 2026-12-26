// Menu do Super+X, do Ctrl+Alt+Del e do Alt+F4 sem janela: ferramentas e saída, como no Windows.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.cx

LazyLoader {
    id: rapido

    required property var bloqueio
    required property var ajustes

    readonly property var opcoes: [
        { nome: qsTr("Ajustes"), simbolo: "settings", fazer: () => ajustes.abrir() },
        { nome: qsTr("Arquivos"), simbolo: "folder", fazer: () => Quickshell.execDetached(["nautilus", "--new-window"]) },
        { nome: qsTr("Gerenciador de tarefas"), simbolo: "monitoring", fazer: () => Quickshell.execDetached(["gnome-system-monitor"]) },
        { nome: qsTr("Terminal"), simbolo: "terminal", fazer: () => Quickshell.execDetached(["foot"]) },
        { nome: qsTr("Bloquear"), simbolo: "lock", fazer: () => bloqueio.bloquear() },
        { nome: qsTr("Sair da conta"), simbolo: "logout", fazer: () => Hyprland.dispatch("hl.dsp.exit()") },
        { nome: qsTr("Reiniciar"), simbolo: "restart_alt", fazer: () => Quickshell.execDetached(["systemctl", "reboot"]) },
        { nome: qsTr("Desligar"), simbolo: "power_settings_new", fazer: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
    ].concat(Preferencias.temWindows ? [{ nome: qsTr("Reiniciar no Windows"), simbolo: "desktop_windows", fazer: () => Preferencias.reiniciarNoWindows() }] : [])

    function alternar() {
        active = !active;
    }

    PanelWindow {
        id: janela

        anchors {
            left: true
            bottom: !Preferencias.barraTopo
            top: Preferencias.barraTopo
        }
        margins {
            left: 8
            bottom: 8
            top: 8
        }
        implicitWidth: 260
        implicitHeight: lista.implicitHeight + 16
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "cxos-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        HyprlandFocusGrab {
            windows: [janela]
            active: true
            onCleared: rapido.active = false
        }

        Rectangle {
            anchors.fill: parent
            radius: Tema.raioDialogo
            color: Tema.vidro
            border.color: Tema.linha
        }

        Column {
            id: lista

            x: 8
            y: 8
            width: parent.width - 16
            focus: true
            Keys.onEscapePressed: rapido.active = false

            Repeater {
                model: rapido.opcoes

                Botao {
                    required property var modelData
                    required property int index

                    width: lista.width
                    esquerda: true
                    simbolo: modelData.simbolo
                    rotulo: modelData.nome
                    focus: index === 0
                    KeyNavigation.down: parent.children[index + 1] ?? null
                    KeyNavigation.up: parent.children[index - 1] ?? null
                    onClicado: {
                        rapido.active = false;
                        modelData.fazer();
                    }
                }
            }
        }
    }
}
