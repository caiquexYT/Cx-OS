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
        readonly property int primeiro: new Date(ano, mes, 1).getDay()
        readonly property int dias: new Date(ano, mes + 1, 0).getDate()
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

                GridLayout {
                    Layout.fillWidth: true
                    columns: 7
                    columnSpacing: 0
                    rowSpacing: 0

                    Repeater {
                        model: ["D", "S", "T", "Q", "Q", "S", "S"]

                        Text {
                            required property string modelData

                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            color: Tema.textoFraco
                            font: Tema.fonte
                        }
                    }

                    Repeater {
                        model: janela.primeiro + janela.dias

                        Item {
                            id: celula

                            required property int index
                            readonly property int dia: index - janela.primeiro + 1
                            readonly property bool ehHoje: dia === janela.hoje.getDate() && janela.mes === janela.hoje.getMonth() && janela.ano === janela.hoje.getFullYear()

                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            implicitHeight: 28

                            Rectangle {
                                anchors.centerIn: parent
                                visible: celula.ehHoje
                                width: 26
                                height: 26
                                radius: 13
                                color: Tema.destaque
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: celula.dia > 0
                                text: celula.dia
                                color: celula.ehHoje ? Tema.destaqueContraste : Tema.texto
                                font: Tema.fonte
                            }
                        }
                    }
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
