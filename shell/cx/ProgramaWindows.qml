// Ao abrir um .exe ou .msi: explica o que pode falhar e, se a pessoa quiser, abre no Bottles (Wine), que
// não vem instalado.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

LazyLoader {
    id: programa

    property string arquivo

    function abrir(caminho) {
        // um de cada vez: fechar a janela agora interromperia o que está sendo baixado
        if (active && item.ocupado) {
            item.aviso = caminho !== arquivo;
            return;
        }
        arquivo = caminho;
        active = true;
        item.limpar(); // a janela pode ter ficado aberta com o resultado do programa anterior
    }

    FloatingWindow {
        id: janela

        property string andamento
        property bool aviso
        readonly property bool ocupado: abrir.running

        function limpar() {
            fechar.stop();
            andamento = "";
            aviso = false;
        }

        title: qsTr("Programa do Windows")
        implicitWidth: 560
        implicitHeight: 420
        color: Tema.fundo
        onVisibleChanged: {
            if (!visible)
                programa.active = false;
        }

        Process {
            id: abrir

            command: ["/usr/lib/cxos/programa-windows", programa.arquivo]
            stdout: SplitParser {
                onRead: etapa => janela.andamento = etapa === "instalando" ? qsTr("Baixando o Bottles. Só na primeira vez, pode levar alguns minutos.")
                    : etapa === "preparando" ? qsTr("Preparando o ambiente. Só na primeira vez, pode levar alguns minutos.") : qsTr("Abrindo…")
            }
            onExited: codigo => {
                if (codigo === 0)
                    fechar.start();
                else
                    janela.andamento = qsTr("Não deu certo. Verifique a internet e tente de novo.");
            }
        }

        Timer {
            id: fechar

            interval: 4000
            onTriggered: programa.active = false
        }

        Paleta {
            anchors.fill: parent
            focus: true // sem isto o foco não começa em "Fechar"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 12

                Text {
                    Layout.fillWidth: true
                    text: programa.arquivo.split("/").pop() || qsTr("Programa do Windows")
                    textFormat: Text.PlainText
                    elide: Text.ElideMiddle
                    color: Tema.texto
                    font.family: Tema.fonte.family
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    color: Tema.textoFraco
                    font: Tema.fonte
                    text: qsTr("Este programa foi feito para o Windows. O Cx OS pode tentar abri-lo com o Bottles (gratuito), mas não há garantia:\n\n• Jogos com proteção contra trapaça no nível do sistema não funcionam.\n• O Microsoft Office e os programas da Adobe costumam falhar; há o LibreOffice e versões na web.\n• Drivers de aparelhos (impressora, leitora de cartão) feitos para Windows não funcionam.\n\nSó abra programas de quem você confia.")
                }

                Text {
                    Layout.fillWidth: true
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    text: janela.aviso ? janela.andamento + "\n" + qsTr("Para abrir outro programa, espere este terminar.") : janela.andamento
                    color: Tema.texto
                    font: Tema.fonte
                }

                Item {
                    Layout.fillHeight: true
                }

                RowLayout {
                    Layout.alignment: Qt.AlignRight
                    spacing: 8

                    Acao {
                        focus: true // abrir um programa desconhecido nunca acontece com uma tecla distraída
                        text: qsTr("Fechar")
                        onClicked: programa.active = false
                    }

                    Acao {
                        highlighted: true
                        enabled: !abrir.running && !fechar.running
                        text: enabled ? qsTr("Abrir") : qsTr("Aguarde…")
                        onClicked: {
                            janela.andamento = qsTr("Abrindo…");
                            abrir.running = true;
                        }
                    }
                }
            }
        }
    }
}
