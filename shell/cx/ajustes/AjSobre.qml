import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

Pagina {
    id: sobre

    property bool desenvolvedor: false
    readonly property string programaDev: "/usr/lib/cxos/desenvolvedor"

    titulo: qsTr("Sobre")

    Comando {
        id: verModo

        command: ["sh", "-c", "[ -e \"$HOME/.local/state/cxos/desenvolvedor\" ] && echo sim"]
        onPronto: sobre.desenvolvedor = texto === "sim"
    }

    Comando {
        id: mudarModo

        running: false
        onPronto: verModo.repetir()

        function fazer(acao) {
            command = [sobre.programaDev, acao];
            repetir();
        }
    }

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

    Linha {
        nome: qsTr("Modo desenvolvedor")
        detalhe: sobre.desenvolvedor ? qsTr("Ligado: vale a sua cópia em .config/cxos/interface, a partir da próxima entrada. Sem proteção.") : qsTr("Para mudar qualquer parte da interface, numa cópia sua. Sem proteção: uma atualização pode quebrar o que você trocar.")
        alerta: sobre.desenvolvedor

        Confirmar {
            visible: !sobre.desenvolvedor
            rotulo: qsTr("Ligar")
            pergunta: qsTr("Ligar sem proteção?")
            onConfirmado: mudarModo.fazer("ligar")
        }

        Acao {
            visible: sobre.desenvolvedor
            text: qsTr("Desligar")
            onClicked: mudarModo.fazer("desligar")
        }
    }
}
