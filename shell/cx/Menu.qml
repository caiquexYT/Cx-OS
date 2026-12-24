// Menu de apps com busca e os botões de sair, reiniciar e desligar. Só existe enquanto está aberto.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.cx

LazyLoader {
    id: menu

    required property var bloqueio

    function alternar() {
        active = !active;
    }

    function fechar() {
        active = false;
    }

    PanelWindow {
        id: janela

        // Ferramentas que vêm junto de outros pacotes e só confundem quem usa.
        readonly property var ocultos: ["qv4l2", "qvidcap", "xfce4-about", "thunar-bulk-rename", "footclient", "foot-server"]
        readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay && !ocultos.includes(a.id) && `${a.name} ${a.genericName} ${a.comment}`.toLowerCase().includes(busca.text.toLowerCase())).sort((a, b) => a.name.localeCompare(b.name))

        function abrir(app) {
            if (!app)
                return;
            app.execute();
            menu.fechar();
        }

        anchors {
            left: true
            bottom: true
        }
        margins {
            left: 8
            bottom: 8
        }
        implicitWidth: 480
        implicitHeight: 560
        color: Tema.fundo
        WlrLayershell.namespace: "cxos-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        HyprlandFocusGrab {
            windows: [janela]
            active: true
            onCleared: menu.fechar()
        }

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.color: Tema.linha
            border.width: 1
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            TextInput {
                id: busca

                Layout.fillWidth: true
                focus: true
                color: Tema.texto
                font.family: Tema.fonte.family
                font.pixelSize: 16
                onTextChanged: lista.currentIndex = 0
                onAccepted: janela.abrir(janela.apps[lista.currentIndex])
                Keys.onEscapePressed: menu.fechar()
                Keys.onDownPressed: lista.incrementCurrentIndex()
                Keys.onUpPressed: lista.decrementCurrentIndex()
                Component.onCompleted: forceActiveFocus()

                Text {
                    visible: busca.text === ""
                    text: qsTr("Procurar apps")
                    color: Tema.textoFraco
                    font: busca.font
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Tema.linha
            }

            ListView {
                id: lista

                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: janela.apps
                keyNavigationWraps: true

                delegate: Rectangle {
                    id: linha

                    required property var modelData
                    required property int index

                    width: ListView.view.width
                    height: 40
                    radius: Tema.raio
                    color: ListView.isCurrentItem || toque.containsMouse ? Tema.fundoAlto : "transparent"

                    IconImage {
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 24
                        source: Quickshell.iconPath(linha.modelData.icon, "application-x-executable")
                    }

                    Text {
                        x: 44
                        anchors.verticalCenter: parent.verticalCenter
                        text: linha.modelData.name
                        color: Tema.texto
                        font: Tema.fonte
                    }

                    MouseArea {
                        id: toque

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: janela.abrir(linha.modelData)
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Tema.linha
            }

            RowLayout {
                Layout.alignment: Qt.AlignRight
                spacing: 4

                Botao {
                    simbolo: "lock"
                    rotulo: qsTr("Bloquear")
                    onClicado: {
                        menu.fechar();
                        menu.bloqueio.bloquear();
                    }
                }

                Botao {
                    simbolo: "logout"
                    rotulo: qsTr("Sair")
                    onClicado: Hyprland.dispatch("hl.dsp.exit()")
                }

                Botao {
                    simbolo: "restart_alt"
                    rotulo: qsTr("Reiniciar")
                    onClicado: Quickshell.execDetached(["systemctl", "reboot"])
                }

                Botao {
                    simbolo: "power_settings_new"
                    rotulo: qsTr("Desligar")
                    onClicado: Quickshell.execDetached(["systemctl", "poweroff"])
                }
            }
        }
    }
}
