// Primeira vez no computador: teclado e idioma, rede, aparência, atualizações e privacidade.
// Pode ser pulada e aparece uma vez só.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx
import qs.cx.ajustes

Scope {
    id: root

    readonly property string marca: `${Preferencias.config}/cxos/boas-vindas`
    property int passo: 0

    function abrir() {
        passo = 0;
        janela.active = true;
    }

    function concluir() {
        janela.active = false;
        Quickshell.execDetached(["sh", "-c", "mkdir -p \"${0%/*}\" && touch \"$0\"", marca]);
    }

    // Na sessão ao vivo (pendrive): instalar ou só experimentar.
    LazyLoader {
        id: aoVivo

        active: Preferencias.aoVivo

        FloatingWindow {
            title: qsTr("Cx OS")
            implicitWidth: 480
            implicitHeight: 220
            color: Tema.fundo

            Paleta {
                anchors.fill: parent

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 12

                    Text {
                        text: qsTr("Bem-vindo ao Cx OS")
                        color: Tema.texto
                        font.family: Tema.fonte.family
                        font.pixelSize: 24
                    }

                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Você está usando o Cx OS direto do pendrive. Nada no computador foi alterado.")
                        wrapMode: Text.Wrap
                        color: Tema.textoFraco
                        font: Tema.fonte
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignRight
                        spacing: 8

                        Button {
                            text: qsTr("Só experimentar")
                            onClicked: aoVivo.active = false
                        }

                        Button {
                            highlighted: true
                            text: qsTr("Instalar o Cx OS")
                            onClicked: {
                                Quickshell.execDetached(["sudo", "-E", "calamares"]);
                                aoVivo.active = false;
                            }
                        }
                    }
                }
            }
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "[ -e \"$0\" ] || [ -d /run/archiso ]", root.marca]
        onExited: codigo => {
            if (codigo !== 0)
                root.abrir();
        }
    }

    LazyLoader {
        id: janela

        FloatingWindow {
            id: tela

            readonly property var passos: [teclado, rede, aparencia, atualizacoes, privacidade]

            title: qsTr("Boas-vindas")
            implicitWidth: 760
            implicitHeight: 600
            color: Tema.fundo

            Component {
                id: teclado

                Pagina {
                    titulo: qsTr("Bem-vindo ao Cx OS")

                    Linha {
                        nome: qsTr("Teclado")

                        ComboBox {
                            readonly property var layouts: ["br", "us", "latam", "pt"]

                            implicitWidth: 240
                            model: [qsTr("Português (Brasil, ABNT2)"), qsTr("Inglês (EUA)"), qsTr("Espanhol (América Latina)"), qsTr("Português (Portugal)")]
                            currentIndex: layouts.indexOf(Preferencias.teclado)
                            onActivated: i => {
                                Preferencias.teclado = layouts[i];
                                Preferencias.aplicarHyprland();
                            }
                        }
                    }

                    Linha {
                        nome: qsTr("Idioma dos aplicativos")
                        detalhe: qsTr("Vale depois de sair e entrar de novo. Os menus do Cx OS continuam em português.")

                        ComboBox {
                            readonly property var idiomas: ["pt_BR.UTF-8", "en_US.UTF-8"]

                            implicitWidth: 240
                            model: [qsTr("Português (Brasil)"), qsTr("English (US)")]
                            currentIndex: idiomas.indexOf(Quickshell.env("LANG") || "pt_BR.UTF-8")
                            onActivated: i => Quickshell.execDetached(["sh", "-c", "printf 'LANG=%s\\n' \"$0\" > \"$1\"", idiomas[i], `${Preferencias.config}/locale.conf`])
                        }
                    }

                    Text {
                        Layout.topMargin: 16
                        Layout.fillWidth: true
                        text: qsTr("Os próximos passos podem ser pulados e tudo fica em Ajustes.")
                        wrapMode: Text.Wrap
                        color: Tema.textoFraco
                        font: Tema.fonte
                    }
                }
            }

            Component { id: rede; AjRede {} }
            Component { id: aparencia; AjAparencia {} }
            Component { id: atualizacoes; AjAtualizacoes {} }

            Component {
                id: privacidade

                Pagina {
                    titulo: qsTr("Privacidade")

                    Linha {
                        nome: qsTr("Cx OS")
                        detalhe: qsTr("O Cx OS não coleta nem envia dados.")
                    }

                    Linha {
                        nome: qsTr("Firefox")
                        detalhe: qsTr("Vem sem telemetria e sem conteúdo patrocinado. Os termos e o aviso de privacidade da Mozilla continuam valendo.")
                    }

                    Linha {
                        nome: qsTr("Atualizações")
                        detalhe: qsTr("Procurar atualizações baixa listas dos servidores do Arch Linux, que veem o seu endereço IP.")
                    }
                }
            }

            Paleta {
                anchors.fill: parent

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    Loader {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        sourceComponent: tela.passos[root.passo]
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: Tema.linha
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.margins: 12
                        spacing: 8

                        Button {
                            text: qsTr("Pular")
                            flat: true
                            onClicked: root.concluir()
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: qsTr("%1 de %2").arg(root.passo + 1).arg(5)
                            color: Tema.textoFraco
                            font: Tema.fonte
                        }

                        Button {
                            enabled: root.passo > 0
                            text: qsTr("Voltar")
                            onClicked: root.passo--
                        }

                        Button {
                            highlighted: true
                            text: root.passo === 4 ? qsTr("Concluir") : qsTr("Próximo")
                            onClicked: root.passo === 4 ? root.concluir() : root.passo++
                        }
                    }
                }
            }
        }
    }
}
