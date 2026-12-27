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

    Comando {
        id: nvidia

        command: ["/usr/lib/cxos/nvidia", "estado"]
    }

    Connections {
        target: Atualizador

        function onResultadoChanged() {
            nvidia.repetir();
        }
    }

    Linha {
        visible: nvidia.texto !== "" && nvidia.texto !== "nao"
        nome: qsTr("Driver da NVIDIA")
        readonly property bool desta: Atualizador.oQue === "nvidia"

        detalhe: desta && Atualizador.emAndamento ? qsTr("Baixando e instalando… pode demorar.") : desta && Atualizador.resultado !== "" ? (Atualizador.terminou ? qsTr("Instalado. Reinicie o computador.") : qsTr("Não instalou. Confira a internet e tente de novo.")) : nvidia.texto === "disponivel" ? qsTr("Melhora o desempenho e a suspensão. Antes o Cx OS guarda uma cópia: se a tela não aparecer, volte pelo menu de inicialização.") : nvidia.texto === "instalado" ? qsTr("Instalado.") : qsTr("Placa antiga para o driver atual: o Cx OS segue com o driver livre.")
        alerta: desta && Atualizador.resultado !== "" && !Atualizador.terminou

        Acao {
            visible: nvidia.texto === "disponivel"
            enabled: !Atualizador.emAndamento
            text: qsTr("Instalar")
            onClicked: Atualizador.instalar(["pkexec", "/usr/lib/cxos/nvidia", "instalar"], "nvidia")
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
