// Escolha do papel de parede: as ondas, os dois desenhos do Cx OS e as fotos da pasta Imagens.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx
import qs.cx.fundo

ColumnLayout {
    id: fundos

    property var fotos: []
    signal escolhido(string caminho)

    spacing: 8

    Process {
        id: escolher

        command: ["zenity", "--file-selection", "--file-filter=Imagens | *.jpg *.jpeg *.png *.webp"]
        stdout: StdioCollector {
            onStreamFinished: {
                const caminho = text.trim();
                if (caminho)
                    fundos.escolhido(caminho);
            }
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "find \"$(xdg-user-dir PICTURES 2>/dev/null || echo \"$HOME/Imagens\")\" /usr/share/backgrounds -maxdepth 2 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) ! -path '*/Capturas*'  2>/dev/null | head -40"]
        stdout: StdioCollector {
            onStreamFinished: fundos.fotos = text.trim().split("\n").filter(l => l)
        }
    }

    Flow {
        Layout.fillWidth: true
        spacing: 8

        Repeater {
            model: [""].concat(["wallpaper", "orbita", "dunas", "horizonte", "pontos", "amanhecer"].map(n => Quickshell.shellPath(`assets/${n}.webp`)), fundos.fotos)

            Rectangle {
                id: foto

                required property string modelData

                width: 144
                height: 86
                color: Tema.fundoAlto
                border.width: Preferencias.papel === modelData || activeFocus ? 2 : 1
                border.color: activeFocus ? Tema.foco : Preferencias.papel === modelData ? Tema.destaque : Tema.linha
                activeFocusOnTab: true
                Keys.onSpacePressed: fundos.escolhido(modelData)
                Keys.onReturnPressed: fundos.escolhido(modelData)
                Accessible.role: Accessible.Button
                Accessible.name: modelData ? modelData.split("/").pop() : qsTr("Ondas")

                Image {
                    anchors.fill: parent
                    anchors.margins: 2
                    asynchronous: true
                    sourceSize.width: 288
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
                    onClicked: fundos.escolhido(foto.modelData)
                }
            }
        }

        // Uma imagem de qualquer pasta.
        Acao {
            height: 86
            text: qsTr("Outra imagem…")
            onClicked: escolher.running = true
        }
    }

    Text {
        visible: fundos.fotos.length === 0
        text: qsTr("Fotos na pasta Imagens aparecem aqui.")
        color: Tema.textoFraco
        font: Tema.fonte
    }
}
