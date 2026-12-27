// Histórico da área de transferência (Super+V). Desligado até a pessoa ligar; fica só neste
// computador, guarda os últimos 30 itens e apaga tudo ao desligar.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.cx

LazyLoader {
    id: copiados

    function alternar() {
        active = !active;
    }

    PanelWindow {
        id: janela

        property var itens: []

        anchors {
            bottom: !Preferencias.barraTopo
            top: Preferencias.barraTopo
        }
        margins {
            bottom: 12
            top: 12
        }
        implicitWidth: 420
        implicitHeight: 440
        color: "transparent"
        WlrLayershell.namespace: "cxos-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        HyprlandFocusGrab {
            windows: [janela]
            active: true
            onCleared: copiados.active = false
        }

        Process {
            id: listar

            running: Preferencias.historicoCopia
            command: ["cliphist", "list"]
            stdout: StdioCollector {
                onStreamFinished: janela.itens = text.split("\n").filter(l => l !== "")
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: Tema.raioDialogo
            color: Tema.vidro
            border.color: Tema.linha
            focus: true
            Keys.onEscapePressed: copiados.active = false

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 8

                Text {
                    text: qsTr("Área de transferência")
                    color: Tema.texto
                    font.family: Tema.fonte.family
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.fillWidth: true
                    visible: !Preferencias.historicoCopia
                    wrapMode: Text.Wrap
                    text: qsTr("O histórico guarda o que você copia, só neste computador. Senhas copiadas também ficam nele.")
                    color: Tema.textoFraco
                    font: Tema.fonte
                }

                Acao {
                    visible: !Preferencias.historicoCopia
                    highlighted: true
                    text: qsTr("Ligar histórico")
                    onClicked: Preferencias.historicoCopia = true
                }

                Text {
                    visible: Preferencias.historicoCopia && janela.itens.length === 0
                    text: qsTr("Nada copiado ainda")
                    color: Tema.textoFraco
                    font: Tema.fonte
                }

                ListView {
                    id: lista

                    function copiar(linha) {
                        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$0\" | cliphist decode | wl-copy", linha]);
                        copiados.active = false;
                    }

                    // Pelo teclado: a lista já abre com o foco; setas escolhem e Enter copia.
                    activeFocusOnTab: true
                    onCountChanged: if (count > 0) forceActiveFocus()
                    Keys.onReturnPressed: if (currentItem) copiar(currentItem.modelData)
                    Keys.onEnterPressed: if (currentItem) copiar(currentItem.modelData)
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: Preferencias.historicoCopia
                    clip: true
                    spacing: 4
                    model: janela.itens
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {}

                    delegate: Rectangle {
                        id: item

                        required property string modelData

                        width: ListView.view.width
                        height: 40
                        radius: Tema.raio
                        color: toque.containsMouse ? Tema.fundoAlto : Tema.cartao
                        border.width: ListView.isCurrentItem && lista.activeFocus ? 2 : 0
                        border.color: Tema.foco
                        Accessible.role: Accessible.Button
                        Accessible.name: texto.text

                        Text {
                            id: texto

                            x: 12
                            width: parent.width - 24
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: item.modelData.slice(item.modelData.indexOf("\t") + 1)
                            textFormat: Text.PlainText
                            color: Tema.texto
                            font: Tema.fonte
                        }

                        MouseArea {
                            id: toque

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: lista.copiar(item.modelData)
                        }
                    }
                }

                RowLayout {
                    visible: Preferencias.historicoCopia

                    Item {
                        Layout.fillWidth: true
                    }

                    Acao {
                        text: qsTr("Limpar")
                        onClicked: {
                            Quickshell.execDetached(["cliphist", "wipe"]);
                            janela.itens = [];
                        }
                    }

                    Acao {
                        text: qsTr("Desligar")
                        onClicked: {
                            Preferencias.historicoCopia = false;
                            Quickshell.execDetached(["cliphist", "wipe"]);
                            janela.itens = [];
                        }
                    }
                }
            }
        }
    }
}
