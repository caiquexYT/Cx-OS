// Só na sessão ao vivo: reparar a inicialização de um Cx OS instalado (cxos-reparar, A-17/D-04).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

LazyLoader {
    id: reparo

    function abrir() {
        active = true;
    }

    FloatingWindow {
        id: janela

        property var sistemas: [] // [partição, disco, nome]
        property bool procurando: true
        property string andamento
        property string resultado // "OK" ou "ERRO", o começo da última linha do cxos-reparar
        readonly property bool reparando: conserto.running

        title: qsTr("Reparar inicialização")
        implicitWidth: 560
        implicitHeight: 420
        color: Tema.fundo
        onVisibleChanged: {
            if (!visible && !reparando)
                reparo.active = false;
        }

        Process {
            running: true
            command: ["sudo", "-n", "cxos-reparar", "listar"]
            stdout: StdioCollector {
                onStreamFinished: {
                    janela.sistemas = text.split("\n").filter(l => l).map(l => l.split("|"));
                    janela.procurando = false;
                }
            }
        }

        Process {
            id: conserto

            stdout: SplitParser {
                onRead: linha => {
                    janela.resultado = linha.match(/^(OK|ERRO) /)?.[1] ?? "";
                    janela.andamento = linha.replace(/^(OK|ERRO) /, "").replace(/^./, c => c.toUpperCase());
                }
            }
            stderr: SplitParser {
                onRead: linha => console.log("cxos-reparar:", linha)
            }
            onExited: codigo => {
                if (codigo !== 0 && janela.resultado !== "ERRO") {
                    janela.resultado = "ERRO";
                    janela.andamento = qsTr("Não foi possível reparar. Nada foi apagado.");
                }
            }
        }

        Paleta {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: {
                if (!janela.reparando)
                    reparo.active = false;
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 10

                Text {
                    Layout.fillWidth: true
                    text: qsTr("Use quando o computador não liga mais no Cx OS, por exemplo depois de uma atualização do Windows. Os arquivos e o Windows não são apagados.")
                    wrapMode: Text.Wrap
                    color: Tema.textoFraco
                    font: Tema.fonte
                }

                Text {
                    visible: janela.procurando || janela.sistemas.length === 0
                    text: janela.procurando ? qsTr("Procurando o Cx OS nos discos…") : qsTr("Nenhum Cx OS instalado foi encontrado neste computador.")
                    color: Tema.texto
                    font: Tema.fonte
                }

                Repeater {
                    model: janela.sistemas

                    RowLayout {
                        id: item

                        required property var modelData

                        Layout.fillWidth: true
                        spacing: 12

                        Text {
                            Layout.fillWidth: true
                            text: qsTr("%1 em %2 (disco %3)").arg(item.modelData[2]).arg(item.modelData[0]).arg(item.modelData[1])
                            color: Tema.texto
                            font: Tema.fonte
                        }

                        Acao {
                            highlighted: true
                            enabled: !janela.reparando
                            text: qsTr("Reparar")
                            onClicked: {
                                janela.resultado = "";
                                janela.andamento = qsTr("Abrindo o sistema…");
                                conserto.exec(["sudo", "-n", "cxos-reparar", "reparar", item.modelData[0]]);
                            }
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: janela.andamento
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    color: janela.resultado === "OK" ? Tema.sucesso : janela.resultado === "ERRO" ? Tema.perigo : Tema.texto
                    font: Tema.fonte
                }

                Item {
                    Layout.fillHeight: true
                }

                Acao {
                    Layout.alignment: Qt.AlignRight
                    enabled: !janela.reparando
                    text: qsTr("Fechar")
                    onClicked: reparo.active = false
                }
            }
        }
    }
}
