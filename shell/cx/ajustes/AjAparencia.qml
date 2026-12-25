import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx
import qs.cx.fundo

Pagina {
    id: pagina

    property var fotos: []

    titulo: qsTr("Aparência")

    Process {
        running: true
        command: ["sh", "-c", "find \"$HOME/Imagens\" \"$HOME/Pictures\" /usr/share/backgrounds -maxdepth 2 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) 2>/dev/null | head -60"]
        stdout: StdioCollector {
            onStreamFinished: pagina.fotos = text.trim().split("\n").filter(l => l)
        }
    }

    Linha {
        nome: qsTr("Tema escuro")

        Chave {
            checked: Preferencias.escuro
            onToggled: {
                Preferencias.escuro = checked;
                Preferencias.aplicarTema();
            }
        }
    }

    Linha {
        nome: qsTr("Cor de destaque")

        Repeater {
            model: Preferencias.destaques

            Rectangle {
                id: cor

                required property var modelData

                implicitWidth: 24
                implicitHeight: 24
                radius: 12
                color: modelData[0]
                border.width: Preferencias.destaque === modelData[0] ? 3 : 0
                border.color: Tema.texto

                Accessible.name: modelData[2]
                Accessible.role: Accessible.Button

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        Preferencias.destaque = cor.modelData[0];
                        Preferencias.aplicarTema();
                    }
                }
            }
        }
    }

    Linha {
        nome: qsTr("Transparência")
        detalhe: qsTr("Fundo desfocado na barra e no menu. Desligue em computadores mais fracos.")

        Chave {
            checked: Preferencias.transparencia
            onToggled: {
                Preferencias.transparencia = checked;
                Preferencias.aplicarHyprland();
            }
        }
    }

    Linha {
        nome: qsTr("Reduzir movimento")
        detalhe: qsTr("Sem animações nas janelas e na interface.")

        Chave {
            checked: Preferencias.reduzirMovimento
            onToggled: {
                Preferencias.reduzirMovimento = checked;
                Preferencias.aplicarHyprland();
            }
        }
    }

    Linha {
        nome: qsTr("Animar o fundo")
        detalhe: qsTr("As ondas se mexem devagar com a área de trabalho livre. Param na bateria e sem placa de vídeo.")

        Chave {
            checked: Preferencias.animarFundo
            onToggled: Preferencias.animarFundo = checked
        }
    }

    Linha {
        nome: qsTr("Dia e hora na área de trabalho")
        detalhe: qsTr("Grandes, no meio, sobre qualquer papel de parede.")

        Chave {
            checked: Preferencias.mostrarDiaHora
            onToggled: Preferencias.mostrarDiaHora = checked
        }
    }

    Text {
        Layout.topMargin: 16
        Layout.bottomMargin: 8
        text: qsTr("Papel de parede")
        color: Tema.texto
        font: Tema.fonte
    }

    Flow {
        Layout.fillWidth: true
        spacing: 8

        Repeater {
            model: ["", Quickshell.shellPath("assets/wallpaper.webp")].concat(pagina.fotos)

            Rectangle {
                id: foto

                required property string modelData

                width: 168
                height: 100
                color: Tema.fundoAlto
                border.width: Preferencias.papel === modelData ? 2 : 1
                border.color: Preferencias.papel === modelData ? Tema.destaque : Tema.linha

                Image {
                    anchors.fill: parent
                    anchors.margins: 2
                    asynchronous: true
                    sourceSize.width: 336
                    fillMode: Image.PreserveAspectCrop
                    source: foto.modelData ? "file://" + foto.modelData : ""
                }

                // As ondas nas cores atuais.
                OndasDesenho {
                    anchors.fill: parent
                    anchors.margins: 2
                    visible: foto.modelData === ""
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Preferencias.papel = foto.modelData
                }
            }
        }
    }

    Text {
        Layout.topMargin: 8
        visible: pagina.fotos.length === 0
        text: qsTr("Fotos na pasta Imagens aparecem aqui.")
        color: Tema.textoFraco
        font: Tema.fonte
    }

    // Cores das ondas e do dia e hora. "Automática" segue o tema escuro e a cor de destaque.
    Linha {
        nome: qsTr("Cor do fundo")
        detalhe: qsTr("Vale para o fundo de ondas. Automática segue o tema e a cor de destaque.")

        EscolhaDeCor {
            valor: Preferencias.corFundo
            opcoes: [["#808080", qsTr("Cinza")]].concat(Preferencias.destaques.slice(0, 5).map(d => [d[0], d[2]]))
            onEscolhido: cor => Preferencias.corFundo = cor
        }
    }

    Linha {
        nome: qsTr("Cor do dia e da hora")
        detalhe: qsTr("Com sombra leve para ler sobre fotos.")

        EscolhaDeCor {
            valor: Preferencias.corTexto
            opcoes: [["#ffffff", qsTr("Branco")], ["#111216", qsTr("Preto")]].concat(Preferencias.destaques.slice(0, 5).map(d => [d[0], d[2]]))
            onEscolhido: cor => Preferencias.corTexto = cor
        }
    }
}
