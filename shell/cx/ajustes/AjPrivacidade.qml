import QtQuick
import Quickshell
import qs.cx

Pagina {
    titulo: qsTr("Privacidade e segurança")

    Comando {
        id: firewall

        command: ["systemctl", "is-active", "nftables"]
    }

    Acionar {
        id: acao

        onFeito: firewall.repetir()
    }

    Liga {
        nome: qsTr("Firewall")
        detalhe: acao.resultado || qsTr("Recusa conexões que o computador não pediu.")
        alerta: acao.falhou
        ligado: firewall.texto === "active"
        onMudou: v => acao.rodar(["pkexec", "systemctl", v ? "enable" : "disable", "--now", "nftables"])
    }

    Linha {
        nome: qsTr("Arquivos recentes")
        detalhe: qsTr("A lista que aparece no menu iniciar. Os arquivos continuam no lugar.")

        Confirmar {
            rotulo: qsTr("Limpar a lista")
            onConfirmado: Quickshell.execDetached(["rm", "-f", `${Quickshell.env("HOME")}/.local/share/recently-used.xbel`])
        }
    }

    Linha {
        nome: qsTr("Telemetria")
        detalhe: qsTr("O Cx OS não envia dados de uso. No Firefox, o envio já vem desligado.")
    }
}
