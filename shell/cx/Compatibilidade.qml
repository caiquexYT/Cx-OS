// Antes de o instalador abrir: o que vai funcionar neste computador (cxos-compatibilidade).
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

LazyLoader {
    id: relatorio

    function abrir() {
        active = true;
    }

    FloatingWindow {
        id: janela

        property var linhas: []
        readonly property bool exigeLeitura: linhas.some(l => l[0] === "confirmar")
        readonly property bool podeContinuar: linhas.length > 0 && (!exigeLeitura || li.checked)
        readonly property string veredito: linhas.length === 0 ? qsTr("Verificando…") : linhas.some(l => l[0] === "nao") ? qsTr("Não recomendado") : linhas.some(l => l[0] !== "ok") ? qsTr("Compatível com ajustes") : qsTr("Compatível")

        function continuar() {
            if (!podeContinuar)
                return;
            Quickshell.execDetached(["cxos-instalar", "--agora"]);
            relatorio.active = false;
        }

        title: qsTr("Este computador")
        implicitWidth: 640
        implicitHeight: 620
        color: Tema.fundo
        onVisibleChanged: {
            if (!visible)
                relatorio.active = false;
        }

        Process {
            running: true
            command: ["cxos-compatibilidade"]
            stdout: StdioCollector {
                onStreamFinished: janela.linhas = text.split("\n").filter(l => l).map(l => l.split("|"))
            }
        }

        Paleta {
            anchors.fill: parent
            focus: true
            Keys.onReturnPressed: janela.continuar()
            Keys.onEscapePressed: relatorio.active = false

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 8

                Text {
                    text: janela.veredito
                    color: Tema.texto
                    font.family: Tema.fonte.family
                    font.pixelSize: 22
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.bottomMargin: 8
                    text: qsTr("Nada no disco foi alterado.")
                    color: Tema.textoFraco
                    font: Tema.fonte
                }

                Repeater {
                    model: janela.linhas

                    RowLayout {
                        id: item

                        required property var modelData

                        Layout.fillWidth: true
                        spacing: 12

                        Text {
                            Layout.alignment: Qt.AlignTop
                            text: item.modelData[0] === "ok" ? "check_circle" : item.modelData[0] === "nao" ? "cancel" : "warning"
                            color: item.modelData[0] === "ok" ? Tema.sucesso : item.modelData[0] === "nao" ? Tema.perigo : Tema.aviso
                            font.family: "Material Symbols Outlined"
                            font.pixelSize: 20
                            Accessible.name: item.modelData[0] === "ok" ? qsTr("Funciona") : item.modelData[0] === "nao" ? qsTr("Não funciona") : qsTr("Atenção")
                        }

                        Text {
                            Layout.preferredWidth: 110
                            Layout.alignment: Qt.AlignTop
                            text: item.modelData[1]
                            color: Tema.texto
                            font: Tema.fonte
                        }

                        Text {
                            Layout.fillWidth: true
                            text: item.modelData[2] ?? ""
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            color: Tema.textoFraco
                            font: Tema.fonte
                        }
                    }
                }

                Item {
                    Layout.fillHeight: true
                }

                Chave {
                    id: li

                    visible: janela.exigeLeitura
                    text: qsTr("Li os avisos do Windows e quero continuar")
                }

                RowLayout {
                    Layout.alignment: Qt.AlignRight
                    spacing: 8

                    Acao {
                        text: qsTr("Fechar")
                        onClicked: relatorio.active = false
                    }

                    Acao {
                        highlighted: true
                        enabled: janela.podeContinuar
                        text: qsTr("Continuar para o instalador")
                        onClicked: janela.continuar()
                    }
                }
            }
        }
    }
}
