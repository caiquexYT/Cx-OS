import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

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
        nome: qsTr("Tema")
        detalhe: qsTr("Automático: claro de dia e escuro das 18h às 6h.")

        Escolha {
            readonly property var valores: ["auto", "claro", "escuro"]

            implicitWidth: 180
            model: [qsTr("Automático"), qsTr("Claro"), qsTr("Escuro")]
            atual: valores.indexOf(Preferencias.tema)
            onActivated: i => Preferencias.tema = valores[i]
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
        nome: qsTr("Material da barra e do menu")
        detalhe: Preferencias.material === "vidro" ? qsTr("Desfoca o fundo. Custo alto de placa de vídeo e memória; desliga sozinho com pouca bateria ou memória.") : Preferencias.material === "tingido" ? qsTr("Cor sólida com um toque do papel de parede. Sem custo.") : qsTr("Cor sólida. Sem custo.")

        Escolha {
            readonly property var valores: ["solido", "tingido", "vidro"]

            implicitWidth: 180
            model: [qsTr("Sólido"), qsTr("Tingido"), qsTr("Vidro")]
            atual: valores.indexOf(Preferencias.material)
            onActivated: i => Preferencias.material = valores[i]
        }
    }

    Linha {
        nome: qsTr("Movimento")
        detalhe: qsTr("Reduzido: só esmaecer, sem deslizar nem crescer. Custo baixo.")

        Escolha {
            readonly property var valores: ["normal", "reduzido", "nenhum"]

            implicitWidth: 180
            model: [qsTr("Normal"), qsTr("Reduzido"), qsTr("Nenhum")]
            atual: valores.indexOf(Preferencias.movimento)
            onActivated: i => Preferencias.movimento = valores[i]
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
            model: [""].concat(pagina.fotos)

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
                    source: foto.modelData ? "file://" + foto.modelData : Quickshell.shellPath("assets/wallpaper.webp")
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
}
