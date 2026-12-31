// As notificações no canto inferior direito, empilhadas, acima da barra.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.cx

LazyLoader {
    id: cantos

    // As urgentes aparecem no notch; aqui ficam as outras.
    readonly property var lista: Avisos.noCanto.filter(n => NotchEventos.urgentes.indexOf(n) < 0)

    active: lista.length > 0

    PanelWindow {
        anchors {
            bottom: !Preferencias.barraTopo
            top: Preferencias.barraTopo
            right: true
        }
        margins {
            bottom: 12
            top: 12
            right: 12
        }
        implicitWidth: 360
        implicitHeight: Math.max(1, coluna.implicitHeight)
        color: "transparent"
        WlrLayershell.namespace: "cxos-avisos"
        WlrLayershell.layer: WlrLayer.Overlay

        Column {
            id: coluna

            width: parent.width
            spacing: 8

            Repeater {
                model: cantos.lista

                Aviso {
                    id: aviso_

                    required property var modelData

                    width: coluna.width
                    aviso: modelData
                    onFechar: aviso.dismiss()

                    Timer {
                        running: true
                        interval: aviso_.aviso.expireTimeout > 0 ? aviso_.aviso.expireTimeout * 1000 : Preferencias.avisoSegundos * 1000
                        onTriggered: aviso_.aviso.transient ? aviso_.aviso.expire() : Avisos.ocultar(aviso_.aviso)
                    }
                }
            }
        }
    }
}
