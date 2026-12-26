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
        property var removiveis: [] // [disco, tamanho, partições]: Cx OS ao lado do Windows (cxos-remover)

        title: qsTr("Reparar inicialização")
        implicitWidth: 560
        implicitHeight: 520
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
            id: buscaRemover

            running: true
            command: ["sudo", "-n", "cxos-remover", "listar"]
            stdout: StdioCollector {
                onStreamFinished: janela.removiveis = text.split("\n").filter(l => l).map(l => l.split("|"))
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
                    janela.andamento = qsTr("Não deu certo.");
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

                // D-08: tirar o Cx OS e ficar só com o Windows. Apagar pede o nome do disco digitado.
                Repeater {
                    model: janela.removiveis

                    ColumnLayout {
                        id: retirar

                        required property var modelData
                        readonly property string nome: modelData[0].split("/").pop()

                        Layout.fillWidth: true
                        Layout.topMargin: 12
                        spacing: 8

                        Text {
                            Layout.fillWidth: true
                            text: qsTr("Tirar o Cx OS e voltar só ao Windows: apaga a partição do Cx OS (%1) no disco %2, de %3, com os arquivos dele. Copie antes o que quiser guardar. Para confirmar, digite %2.").arg(retirar.modelData[2]).arg(retirar.nome).arg(retirar.modelData[1])
                            wrapMode: Text.Wrap
                            color: Tema.textoFraco
                            font: Tema.fonte
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            Campo {
                                id: confirmacao

                                Layout.fillWidth: true
                                placeholderText: qsTr("Nome do disco")
                                Accessible.name: qsTr("Nome do disco para confirmar")
                            }

                            Acao {
                                enabled: !janela.reparando && confirmacao.text === retirar.nome
                                text: qsTr("Remover o Cx OS")
                                onClicked: {
                                    janela.resultado = "";
                                    janela.andamento = qsTr("Removendo…");
                                    conserto.exec(["sudo", "-n", "cxos-remover", "remover", retirar.modelData[0]]);
                                    janela.removiveis = [];
                                }
                            }
                        }
                    }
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
