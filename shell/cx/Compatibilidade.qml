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
        property string nivel: ""
        property string motivo: ""
        readonly property bool naoSuportado: nivel === "4"
        readonly property bool exigeLeitura: naoSuportado || linhas.some(l => l[0] === "confirmar")
        readonly property bool podeContinuar: linhas.length > 0 && (!exigeLeitura || li.checked)
        readonly property string veredito: ({ "1": qsTr("Testado pelo projeto"), "2": qsTr("Deve funcionar"), "3": qsTr("Funciona com ressalvas"), "4": qsTr("Computador não suportado") })[nivel] ?? qsTr("Verificando…")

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
                onStreamFinished: {
                    const todas = text.split("\n").filter(l => l).map(l => l.split("|"));
                    const n = todas.find(l => l[0] === "nivel") ?? ["", "", ""];
                    janela.nivel = n[1];
                    janela.motivo = n[2];
                    janela.linhas = todas.filter(l => l[0] !== "nivel");
                }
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
                    color: janela.naoSuportado ? Tema.perigo : Tema.texto
                    font.family: Tema.fonte.family
                    font.pixelSize: 22
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.bottomMargin: 8
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    text: (janela.nivel ? qsTr("Nível %1 de 4. %2").arg(janela.nivel).arg(janela.motivo) + " " : "") + qsTr("Nada no disco foi alterado.")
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
                            font.family: Tema.simbolos
                            font.variableAxes: Tema.eixosSimbolos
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

                // N-12: a criptografia vem marcada no instalador; aqui se explica o que desmarcar muda.
                Text {
                    Layout.fillWidth: true
                    Layout.topMargin: 8
                    wrapMode: Text.Wrap
                    text: qsTr("No instalador, a criptografia do disco vem marcada: sem a senha, ninguém lê seus arquivos, mesmo tirando o disco do computador. Se desmarcar, ele liga sem pedir a senha do disco.")
                    color: Tema.textoFraco
                    font: Tema.fonte
                }

                Item {
                    Layout.fillHeight: true
                }

                Chave {
                    id: li

                    visible: janela.exigeLeitura
                    text: janela.naoSuportado ? qsTr("Sei que não é suportado e quero continuar") : qsTr("Li os avisos do Windows e quero continuar")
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
