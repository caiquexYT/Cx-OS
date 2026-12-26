// Ao abrir um .exe ou .msi: explica o que pode falhar e oferece o Bottles (Wine), que não vem instalado.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

LazyLoader {
    id: programa

    property string arquivo

    function abrir(caminho) {
        arquivo = caminho;
        active = true;
    }

    FloatingWindow {
        id: janela

        property bool temBottles: false
        property string andamento

        title: qsTr("Programa do Windows")
        implicitWidth: 560
        implicitHeight: 420
        color: Tema.fundo
        onVisibleChanged: {
            if (!visible)
                programa.active = false;
        }

        Process {
            running: true
            command: ["flatpak", "info", "com.usebottles.bottles"]
            onExited: codigo => janela.temBottles = codigo === 0
        }

        Process {
            id: instalar

            command: ["sh", "-c", "flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo && flatpak install --user -y --noninteractive flathub com.usebottles.bottles"]
            onExited: codigo => {
                janela.temBottles = codigo === 0;
                if (codigo === 0)
                    Quickshell.execDetached(["cxos-bandeja-x11"]); // ícones dele na barra já nesta sessão
                janela.andamento = codigo === 0 ? qsTr("Pronto. Abra o Bottles, crie um ambiente e escolha o arquivo em \"Executar\".") : qsTr("Não deu para instalar. Verifique a internet.");
            }
        }

        Paleta {
            anchors.fill: parent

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
                    text: qsTr("Este programa foi feito para o Windows. O Cx OS pode tentar abri-lo com o Bottles, mas não há garantia:\n\n• Jogos com proteção contra trapaça no nível do sistema não funcionam.\n• O Microsoft Office e os programas da Adobe costumam falhar; há o LibreOffice e versões na web.\n• Drivers de aparelhos (impressora, leitora de cartão) feitos para Windows não funcionam.\n\nSó abra programas de quem você confia.")
                }

                Text {
                    Layout.fillWidth: true
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    text: janela.andamento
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
                        text: qsTr("Fechar")
                        onClicked: programa.active = false
                    }

                    Acao {
                        highlighted: true
                        enabled: !instalar.running
                        text: janela.temBottles ? qsTr("Abrir o Bottles") : instalar.running ? qsTr("Instalando…") : qsTr("Instalar o Bottles (grátis)")
                        onClicked: {
                            if (janela.temBottles) {
                                Quickshell.execDetached(["flatpak", "run", "com.usebottles.bottles"]);
                                programa.active = false;
                            } else {
                                janela.andamento = qsTr("Baixando do Flathub. Pode levar alguns minutos.");
                                instalar.running = true;
                            }
                        }
                    }
                }
            }
        }
    }
}
