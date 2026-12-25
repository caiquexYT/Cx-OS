// Notificações: aparecem no canto superior direito e somem sozinhas; um clique dispensa.
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs.cx

Scope {
    NotificationServer {
        id: servidor

        keepOnReload: false
        bodySupported: true
        imageSupported: true
        // Não incomodar: o aviso chega, mas não aparece.
        onNotification: aviso => aviso.tracked = !Preferencias.naoPerturbe
    }

    LazyLoader {
        active: servidor.trackedNotifications.values.length > 0

        PanelWindow {
            anchors {
                top: true
                right: true
            }
            margins {
                top: 8
                right: 8
            }
            implicitWidth: 360
            implicitHeight: Math.max(1, coluna.implicitHeight)
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "cxos-avisos"
            WlrLayershell.layer: WlrLayer.Overlay

            Column {
                id: coluna

                width: parent.width
                spacing: 8

                Repeater {
                    model: servidor.trackedNotifications

                    Rectangle {
                        id: cartao

                        required property var modelData

                        width: coluna.width
                        implicitHeight: texto.implicitHeight + 24
                        radius: Tema.raio
                        color: Tema.fundo
                        border.color: Tema.linha

                        Column {
                            id: texto

                            x: 12
                            y: 12
                            width: parent.width - 24
                            spacing: 4

                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: cartao.modelData.summary
                                textFormat: Text.PlainText
                                color: Tema.texto
                                font.family: Tema.fonte.family
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                            }

                            Text {
                                width: parent.width
                                wrapMode: Text.Wrap
                                maximumLineCount: 4
                                elide: Text.ElideRight
                                visible: text !== ""
                                text: cartao.modelData.body
                                textFormat: Text.PlainText
                                color: Tema.textoFraco
                                font: Tema.fonte
                            }
                        }

                        Timer {
                            running: true
                            interval: cartao.modelData.expireTimeout > 0 ? cartao.modelData.expireTimeout * 1000 : Preferencias.avisoSegundos * 1000
                            onTriggered: cartao.modelData.expire()
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: cartao.modelData.dismiss()
                        }
                    }
                }
            }
        }
    }
}
