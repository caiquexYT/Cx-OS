// Indicador que fica na tela enquanto grava, quando o notch não mostra a gravação (desligado, ou a área
// gravada está no alto): ponto vermelho, cronômetro e os controles.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.cx

LazyLoader {
    id: indicador

    required property var gravador

    active: gravador.estado !== "parado" && !NotchEventos.gravacao

    PanelWindow {
        // Embaixo quando a região gravada ocupa o alto da tela, para não entrar no vídeo.
        readonly property bool embaixo: indicador.gravador.regiao.width > 0 && indicador.gravador.regiao.y - (screen?.y ?? 0) < 64

        anchors {
            top: !embaixo
            bottom: embaixo
        }
        margins {
            top: 8
            bottom: 64
        }
        exclusiveZone: 0
        implicitWidth: linha.implicitWidth + 20
        implicitHeight: 44
        color: "transparent"
        WlrLayershell.namespace: "cxos-gravando"
        WlrLayershell.layer: WlrLayer.Overlay

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Tema.superficie
            border.color: Tema.linha

            ControlesGravacao {
                id: linha

                anchors.centerIn: parent
                gravador: indicador.gravador
            }
        }
    }
}
