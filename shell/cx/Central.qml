// Central de notificações (Super+N ou clique no relógio): data, calendário do mês e as notificações
// por app, com "limpar tudo" e "não perturbe". Só existe enquanto está aberta.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.cx

LazyLoader {
    id: central

    function alternar() {
        active = !active;
    }

    PanelWindow {
        id: janela

        readonly property var hoje: new Date()
        property int ano: hoje.getFullYear()
        property int mes: hoje.getMonth()
        // Grupos por app, o da notificação mais nova primeiro.
        readonly property var grupos: {
            const g = [];
            for (const n of Avisos.todas.slice().reverse()) {
                let grupo = g.find(x => x.app === (n.appName || qsTr("Sistema")));
                if (!grupo)
                    g.push(grupo = { app: n.appName || qsTr("Sistema"), avisos: [] });
                grupo.avisos.push(n);
            }
            return g;
        }

        function mudarMes(passo) {
            const d = new Date(ano, mes + passo, 1);
            ano = d.getFullYear();
            mes = d.getMonth();
        }

        anchors {
            top: true
            bottom: true
            right: true
        }
        margins {
            top: 12
            bottom: 12
            right: 12
        }
        implicitWidth: 360
        color: "transparent"
        WlrLayershell.namespace: "cxos-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        HyprlandFocusGrab {
            windows: [janela]
            active: true
            onCleared: central.active = false
        }

        Rectangle {
            anchors.fill: parent
            radius: Tema.raioDialogo
            color: Tema.vidro
            border.color: Tema.linha
            focus: true
            Keys.onEscapePressed: central.active = false

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 8

                Text {
                    text: Qt.locale("pt_BR").toString(janela.hoje, "dddd, d 'de' MMMM")
                    color: Tema.texto
                    font.family: Tema.fonte.family
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: Qt.locale("pt_BR").toString(new Date(janela.ano, janela.mes, 1), "MMMM 'de' yyyy")
                        color: Tema.textoFraco
                        font: Tema.fonte
                    }

                    Botao {
                        simbolo: "chevron_left"
                        Accessible.name: qsTr("Mês anterior")
                        onClicado: janela.mudarMes(-1)
                    }

                    Botao {
                        simbolo: "chevron_right"
                        Accessible.name: qsTr("Próximo mês")
                        onClicado: janela.mudarMes(1)
                    }
                }

                Calendario {
                    Layout.fillWidth: true
                    ano: janela.ano
                    mes: janela.mes
                    hoje: janela.hoje
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: Tema.linha
                }

                Flickable {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    contentHeight: lista.implicitHeight
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {}

                    Column {
                        id: lista

                        width: parent.width
                        spacing: 8

                        Text {
                            visible: janela.grupos.length === 0
                            text: qsTr("Nenhuma notificação")
                            color: Tema.textoFraco
                            font: Tema.fonte
                        }

                        Repeater {
                            model: janela.grupos

                            Column {
                                id: grupo

                                required property var modelData

                                width: lista.width
                                spacing: 6

                                Text {
                                    text: grupo.modelData.app
                                    textFormat: Text.PlainText
                                    color: Tema.textoFraco
                                    font: Tema.fonte
                                }

                                Repeater {
                                    model: grupo.modelData.avisos

                                    Aviso {
                                        required property var modelData

                                        width: grupo.width
                                        aviso: modelData
                                        onFechar: aviso.dismiss()
                                    }
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Chave {
                        text: qsTr("Não perturbe")
                        checked: Preferencias.naoPerturbe
                        onToggled: Preferencias.naoPerturbe = checked
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Acao {
                        visible: janela.grupos.length > 0
                        text: qsTr("Limpar tudo")
                        onClicked: Avisos.limpar()
                    }
                }
            }
        }
    }
}
