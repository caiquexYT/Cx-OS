// Painel do botão direito no dia e hora, ao lado dele. Fecha ao clicar fora ou com Esc.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.cx

LazyLoader {
    id: menu

    property var tela
    property real esquerda
    property real direita
    property real topo

    function abrir(ondeTela, x1, x2, y) {
        tela = ondeTela;
        esquerda = x1;
        direita = x2;
        topo = y;
        active = true;
    }

    PanelWindow {
        id: janela

        screen: menu.tela
        anchors {
            top: true
            left: true
        }
        implicitWidth: 380
        implicitHeight: Math.min(conteudo.implicitHeight + 32, (screen?.height ?? 800) - 96)
        // À direita do relógio; sem espaço, à esquerda.
        margins {
            left: Math.max(8, menu.direita + 16 + implicitWidth < (screen?.width ?? 1280) ? menu.direita + 16 : menu.esquerda - 16 - implicitWidth)
            top: Math.max(8, Math.min((screen?.height ?? 800) - implicitHeight - 64, menu.topo - 40))
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "cxos-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        HyprlandFocusGrab {
            windows: [janela]
            active: true
            onCleared: menu.active = false
        }

        Rectangle {
            anchors.fill: parent
            radius: Tema.raioDialogo
            color: Tema.vidro
            border.color: Tema.linha
        }

        Paleta {
            anchors.fill: parent
            anchors.margins: 16
            background: null
            focus: true
            Keys.onEscapePressed: menu.active = false

            Flickable {
                anchors.fill: parent
                contentHeight: conteudo.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                OpcoesRelogio {
                    id: conteudo

                    width: parent.width
                    onOcultado: menu.active = false
                }
            }
        }
    }
}
