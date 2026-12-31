import QtQuick
import Quickshell
import qs.cx

Pagina {
    id: pagina

    readonly property var filtrados: fusos.texto.split("\n").filter(f => f.toLowerCase().includes(busca.text.toLowerCase().replace(/ /g, "_"))).slice(0, 80)

    titulo: qsTr("Data e hora")

    SystemClock {
        id: agora

        precision: SystemClock.Minutes
    }

    Comando {
        id: fuso

        command: ["timedatectl", "show", "-p", "Timezone", "--value"]
    }

    Comando {
        id: ntp

        command: ["timedatectl", "show", "-p", "NTP", "--value"]
    }

    Comando {
        id: fusos

        command: ["timedatectl", "list-timezones"]
    }

    Acionar {
        id: acao

        onFeito: {
            fuso.repetir();
            ntp.repetir();
        }
    }

    Linha {
        nome: Qt.formatDateTime(agora.date, Qt.locale().dateFormat(Locale.ShortFormat).replace(/y+/, "yyyy") + "  HH:mm")
        detalhe: acao.resultado || fuso.texto
        alerta: acao.falhou
    }

    Liga {
        nome: qsTr("Acertar a hora automaticamente")
        detalhe: qsTr("Pela internet.")
        ligado: ntp.texto === "yes"
        onMudou: v => acao.rodar(["timedatectl", "set-ntp", v ? "true" : "false"])
    }

    Liga {
        nome: qsTr("Relógio de 12 horas")
        ligado: Preferencias.relogio12h
        onMudou: v => Preferencias.relogio12h = v
    }

    Linha {
        nome: qsTr("Fuso horário")
        detalhe: qsTr("Procure pela cidade, por exemplo Manaus.")

        Campo {
            id: busca

            implicitWidth: 140
            placeholderText: qsTr("Cidade")
        }

        Escolha {
            implicitWidth: 240
            model: pagina.filtrados
            atual: pagina.filtrados.indexOf(fuso.texto)
            onActivated: i => acao.rodar(["timedatectl", "set-timezone", pagina.filtrados[i]])
        }
    }
}
