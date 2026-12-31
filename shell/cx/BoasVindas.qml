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

    Reparar { id: reparar }

    // Na sessão ao vivo (pendrive): uma faixa no topo, sem tapar a área de trabalho.
    LazyLoader {
        active: Preferencias.aoVivo

        PanelWindow {
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: 48
            color: Tema.cartao

            Paleta {
                anchors.fill: parent
                background: null

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Você está usando o Cx OS sem instalar. Nada neste computador foi alterado.")
                        elide: Text.ElideRight
                        color: Tema.texto
                        font: Tema.fonte
                    }

                    Acao {
                        text: qsTr("Reparar inicialização")
                        onClicked: reparar.abrir()
                    }

                    Acao {
                        highlighted: true
                        text: qsTr("Instalar")
                        onClicked: Quickshell.execDetached(["cxos-instalar"])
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

            // Uma pergunta por tela.
            readonly property var passos: [teclado, idioma, rede, aparencia, atualizacoes, normal, privacidade]

            title: qsTr("Boas-vindas")
            onVisibleChanged: if (!visible) root.concluir() // fechada no X também: aparece uma vez só
            implicitWidth: 760
            implicitHeight: 600
            color: Tema.fundo

            Component {
                id: teclado

                Pagina {
                    titulo: qsTr("Bem-vindo ao Cx OS")

                    Marca {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.bottomMargin: 16
                        tamanho: 96
                    }

                    Linha {
                        nome: qsTr("Teclado")

                        Escolha {
                            readonly property var layouts: ["br", "us", "latam", "pt"]

                            implicitWidth: 240
                            model: [qsTr("Português (Brasil, ABNT2)"), qsTr("Inglês (EUA)"), qsTr("Espanhol (América Latina)"), qsTr("Português (Portugal)")]
                            atual: layouts.indexOf(Preferencias.teclado)
                            onActivated: i => {
                                Preferencias.teclado = layouts[i];
                                Preferencias.aplicarHyprland();
                            }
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

            Component {
                id: idioma

                Pagina {
                    titulo: qsTr("Em que idioma abrir os aplicativos?")

                    Linha {
                        nome: qsTr("Idioma dos aplicativos")
                        detalhe: qsTr("Vale depois de sair e entrar de novo. Os menus do Cx OS acompanham o idioma.")

                        Escolha {
                            readonly property var idiomas: ["pt_BR.UTF-8", "en_US.UTF-8", "es_ES.UTF-8"]

                            implicitWidth: 240
                            model: [qsTr("Português (Brasil)"), qsTr("English (US)")]
                            atual: idiomas.indexOf(Quickshell.env("LANG") || "pt_BR.UTF-8")
                            onActivated: i => Quickshell.execDetached(["sh", "-c", "printf 'LANG=%s\\n' \"$0\" > \"$1\"", idiomas[i], `${Preferencias.config}/locale.conf`])
                        }
                    }
                }
            }

            Component { id: rede; AjRede {} }
            Component {
                id: aparencia

                Pagina {
                    titulo: qsTr("Claro ou escuro?")

                    Linha {
                        nome: qsTr("Tema")
                        detalhe: qsTr("Automático fica escuro à noite. Cor, papel de parede e o resto ficam em Ajustes.")

                        Escolha {
                            readonly property var temas: ["auto", "claro", "escuro"]

                            implicitWidth: 240
                            model: [qsTr("Automático"), qsTr("Claro"), qsTr("Escuro")]
                            atual: temas.indexOf(Preferencias.tema)
                            onActivated: i => Preferencias.tema = temas[i]
                        }
                    }
                }
            }
            Component { id: atualizacoes; AjAtualizacoes {} }

            Component {
                id: normal

                Pagina {
                    titulo: qsTr("O que é normal")

                    Linha {
                        nome: qsTr("A primeira vez demora mais")
                        detalhe: qsTr("Ao abrir a Loja ou um programa pela primeira vez, o computador ainda está preparando coisas.")
                    }

                    Linha {
                        nome: qsTr("A tela pode piscar")
                        detalhe: qsTr("Ao ligar um monitor ou mudar o tamanho das coisas, a tela pode ficar preta por um instante.")
                    }

                    Linha {
                        nome: qsTr("Nada se atualiza sozinho")
                        detalhe: qsTr("As atualizações esperam você em Ajustes > Atualizações. Salve o que estiver fazendo antes.")
                    }

                    Linha {
                        nome: qsTr("Dá para voltar atrás")
                        detalhe: qsTr("Se algo ficar ruim depois de atualizar, volte em Ajustes > Atualizações ou pelo menu que aparece ao ligar.")
                    }
                }
            }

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
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: Math.min(760, tela.width)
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

                        Acao {
                            text: qsTr("Pular")
                            flat: true
                            onClicked: root.concluir()
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: qsTr("%1 de %2").arg(root.passo + 1).arg(tela.passos.length)
                            color: Tema.textoFraco
                            font: Tema.fonte
                        }

                        Acao {
                            enabled: root.passo > 0
                            text: qsTr("Voltar")
                            onClicked: root.passo--
                        }

                        Acao {
                            highlighted: true
                            readonly property bool ultimo: root.passo === tela.passos.length - 1

                            text: ultimo ? qsTr("Concluir") : qsTr("Próximo")
                            onClicked: ultimo ? root.concluir() : root.passo++
                        }
                    }
                }
            }
        }
    }
}
