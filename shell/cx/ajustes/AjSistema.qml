import QtQuick
import Quickshell.Io
import qs.cx

Pagina {
    id: pagina

    property var info: []

    titulo: qsTr("Sistema")

    function recarregar() {
        consulta.running = false;
        consulta.running = true;
    }

    Process {
        id: consulta

        running: true
        command: ["cxos", "info"]
        stdout: StdioCollector {
            onStreamFinished: pagina.info = text.trim().split("\n").map(l => l.split("\t"))
        }
    }

    Acionar {
        id: acao

        onFeito: pagina.recarregar()
    }

    Linha {
        nome: qsTr("Renomear este computador")
        detalhe: acao.resultado || qsTr("Letras, números e hífen.")
        alerta: acao.falhou

        Campo {
            id: novo

            implicitWidth: 220
        }

        Acao {
            enabled: /^[A-Za-z0-9]([A-Za-z0-9-]{0,62})$/.test(novo.text)
            text: qsTr("Salvar")
            onClicked: acao.rodar(["hostnamectl", "set-hostname", novo.text])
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
