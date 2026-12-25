// Dia da semana grande, data e hora, no meio da área de trabalho.
import QtQuick
import QtQuick.Effects
import Quickshell
import qs.cx

Column {
    id: relogio

    property real referencia: 1080 // altura da tela
    property bool sobreFoto: false
    // Cor escolhida nos Ajustes; senão branca sobre foto e, sobre as ondas, conforme o tema.
    readonly property color cor: Preferencias.corTexto || (sobreFoto ? "#ffffff" : Qt.tint(Preferencias.escuro ? "#ffffff" : "#1d1e21", Qt.alpha(Preferencias.corFundo || Preferencias.destaque, Preferencias.escuro ? 0.18 : 0.35)))
    readonly property bool clara: cor.hslLightness > 0.55

    readonly property var dias: ["DOMINGO", "SEGUNDA", "TERÇA", "QUARTA", "QUINTA", "SEXTA", "SÁBADO"]
    readonly property var meses: ["JAN", "FEV", "MAR", "ABR", "MAI", "JUN", "JUL", "AGO", "SET", "OUT", "NOV", "DEZ"]

    spacing: referencia * 0.022
    // Sombra leve para ler sobre foto ou fundo escuro (clara, se o texto for escuro sobre foto).
    layer.enabled: sobreFoto || clara || Preferencias.escuro
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: relogio.clara ? "#000000" : "#ffffff"
        shadowOpacity: 0.7
        shadowVerticalOffset: 2
    }

    SystemClock {
        id: agora

        precision: SystemClock.Minutes
    }

    Letreiro {
        anchors.horizontalCenter: parent.horizontalCenter
        palavra: relogio.dias[agora.date.getDay()]
        altura: relogio.referencia * 0.062
        cor: relogio.cor
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: relogio.referencia * 0.006

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: `${agora.date.getDate()} ${relogio.meses[agora.date.getMonth()]} ${agora.date.getFullYear()}`
            color: relogio.cor
            font.family: "Inter"
            font.pixelSize: relogio.referencia * 0.022
            font.letterSpacing: relogio.referencia * 0.004
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: `- ${Qt.formatTime(agora.date, Preferencias.relogio12h ? "h:mm AP" : "HH:mm")} -`
            color: relogio.cor
            font.family: "Inter"
            font.pixelSize: relogio.referencia * 0.022
            font.letterSpacing: relogio.referencia * 0.004
        }
    }
}
