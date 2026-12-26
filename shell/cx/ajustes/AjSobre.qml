import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

Pagina {
    titulo: qsTr("Sobre")

    Marca {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 8
        Layout.bottomMargin: 8
        tamanho: 96
    }

    Process {
        id: relatorio

        command: ["cxos-relatorio"]
        stdout: StdioCollector {
            onStreamFinished: {
                const arquivo = text.trim();
                if (arquivo)
                    Quickshell.execDetached(["xdg-open", arquivo]);
            }
        }
    }

    Linha {
        nome: qsTr("Relatar um problema")
        detalhe: qsTr("Junta versão, computador e erros recentes num texto para você ler. Nada é enviado.")

        Acao {
            text: relatorio.running ? qsTr("Juntando…") : qsTr("Criar relatório")
            enabled: !relatorio.running
            onClicked: relatorio.running = true
        }
    }

    Linha {
        nome: qsTr("Cx OS")
        detalhe: qsTr("Em desenvolvimento. Software livre sob a licença GPL-3.0.")
    }

    Linha {
        nome: qsTr("Créditos")
        detalhe: qsTr("A interface é baseada no shell Caelestia, de caelestia-dots (GPL-3.0-only). O Cx OS usa Hyprland, Quickshell, Qt e os pacotes do Arch Linux, cada um com a sua licença.")
    }

    Linha {
        nome: qsTr("Código-fonte")
        detalhe: "github.com/caiquexYT/Cx-OS"
    }
}
