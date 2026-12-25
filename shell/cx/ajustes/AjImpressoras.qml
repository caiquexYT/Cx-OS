import QtQuick
import Quickshell
import qs.cx

Pagina {
    id: pagina

    titulo: qsTr("Impressoras")

    Comando {
        id: estado

        command: ["systemctl", "is-enabled", "cups.socket"]
    }

    Acionar {
        id: mudar

        onFeito: estado.repetir()
    }

    Liga {
        nome: qsTr("Serviço de impressão")
        detalhe: mudar.resultado
        alerta: mudar.falhou
        ligado: estado.texto === "enabled"
        onMudou: v => mudar.rodar(["pkexec", "systemctl", v ? "enable" : "disable", "--now", "cups.socket"])
    }

    Linha {
        nome: qsTr("Adicionar e configurar impressoras")
        detalhe: qsTr("Impressoras USB e de rede.")

        Acao {
            text: qsTr("Abrir")
            onClicked: Quickshell.execDetached(["system-config-printer"])
        }
    }
}
