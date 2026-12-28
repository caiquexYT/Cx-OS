// Porta-retrato: fotos da pasta Imagens, trocando a cada tantos minutos. Clique passa para a próxima.
import QtQuick
import Quickshell.Io
import qs.cx

Widget {
    id: cartao

    property var fotos: []
    property int atual: 0

    function proxima() {
        atual = fotos.length ? (atual + 1) % fotos.length : 0;
        if (atual === 0)
            procurar.running = true; // uma volta completa: fotos novas entram
    }

    titulo: qsTr("Porta-retrato")
    posX: Preferencias.fotosX
    posY: Preferencias.fotosY
    onSolto: (x, y) => {
        Preferencias.fotosX = x;
        Preferencias.fotosY = y;
    }

    // No máximo 200, sem as capturas de tela do próprio Cx OS.
    Process {
        id: procurar

        running: true
        command: ["sh", "-c", "find \"$(xdg-user-dir PICTURES)\" -maxdepth 3 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) -not -path '*/Cx OS/*' 2>/dev/null | sort | head -200"]
        stdout: StdioCollector {
            onStreamFinished: {
                cartao.fotos = text.split("\n").filter(f => f);
                if (cartao.atual >= cartao.fotos.length)
                    cartao.atual = 0;
            }
        }
    }

    Item {
        width: parent.width
        height: 150

        Image {
            anchors.fill: parent
            visible: cartao.fotos.length > 0
            source: cartao.fotos.length ? "file://" + encodeURI(cartao.fotos[cartao.atual]).replace(/#/g, "%23") : ""
            sourceSize.width: 464
            fillMode: Image.PreserveAspectCrop
            clip: true
            asynchronous: true
            autoTransform: true
        }

        Text {
            anchors.centerIn: parent
            width: parent.width
            visible: cartao.fotos.length === 0
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: qsTr("Coloque fotos na pasta Imagens.")
            color: Tema.textoFraco
            font: Tema.fonte
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: cartao.proxima()
        }
    }

    Timer {
        interval: Preferencias.fotosMinutos * 60000
        running: cartao.fotos.length > 1
        repeat: true
        onTriggered: cartao.proxima()
    }
}
