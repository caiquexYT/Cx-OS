// Dia da semana grande, data e hora, no meio da área de trabalho.
import QtQuick
import Quickshell
import qs.cx

Column {
    id: relogio

    property real referencia: 1080 // altura da tela

    readonly property var dias: ["DOMINGO", "SEGUNDA", "TERÇA", "QUARTA", "QUINTA", "SEXTA", "SÁBADO"]
    readonly property var meses: ["JAN", "FEV", "MAR", "ABR", "MAI", "JUN", "JUL", "AGO", "SET", "OUT", "NOV", "DEZ"]

    spacing: referencia * 0.022

    SystemClock {
        id: agora

        precision: SystemClock.Minutes
    }

    Letreiro {
        anchors.horizontalCenter: parent.horizontalCenter
        palavra: relogio.dias[agora.date.getDay()]
        altura: relogio.referencia * 0.062
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: relogio.referencia * 0.006

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: `${agora.date.getDate()} ${relogio.meses[agora.date.getMonth()]} ${agora.date.getFullYear()}`
            color: "#35363a"
            font.family: "Inter"
            font.pixelSize: relogio.referencia * 0.022
            font.letterSpacing: relogio.referencia * 0.004
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: `- ${Qt.formatTime(agora.date, Preferencias.relogio12h ? "h:mm AP" : "HH:mm")} -`
            color: "#35363a"
            font.family: "Inter"
            font.pixelSize: relogio.referencia * 0.022
            font.letterSpacing: relogio.referencia * 0.004
        }
    }
}
