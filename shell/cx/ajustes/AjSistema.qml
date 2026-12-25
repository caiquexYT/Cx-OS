import QtQuick
import Quickshell.Io
import qs.cx

Pagina {
    id: pagina

    property var info: []

    titulo: qsTr("Sistema")

    Process {
        running: true
        command: ["cxos", "info"]
        stdout: StdioCollector {
            onStreamFinished: pagina.info = text.trim().split("\n").map(l => l.split("\t"))
        }
    }

    Repeater {
        model: pagina.info

        Linha {
            required property var modelData

            nome: modelData[0]
            detalhe: modelData[1] ?? ""
        }
    }
}
