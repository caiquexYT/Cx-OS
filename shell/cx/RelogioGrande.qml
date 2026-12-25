// Dia da semana grande, data e hora, na área de trabalho. Tudo se ajusta pelo botão direito nele ou
// em Ajustes > Aparência (OpcoesRelogio).
import QtQuick
import QtQuick.Effects
import Quickshell
import qs.cx

Column {
    id: relogio

    property real referencia: 1080 // altura da tela
    property bool sobreFoto: false
    readonly property real escala: referencia * Preferencias.relogioTamanho
    readonly property string estilo: Preferencias.relogioEstilo
    readonly property string letra: estilo === "mono" ? "Noto Sans Mono" : Preferencias.fonte
    // Cor escolhida; senão branca sobre foto e, sobre as ondas, conforme o tema.
    readonly property color cor: Preferencias.corTexto || (sobreFoto ? "#ffffff" : Qt.tint(Preferencias.escuro ? "#ffffff" : "#1d1e21", Qt.alpha(Preferencias.corFundo || Preferencias.destaque, Preferencias.escuro ? 0.18 : 0.35)))
    readonly property bool clara: cor.hslLightness > 0.55

    readonly property var dias: ["DOMINGO", "SEGUNDA", "TERÇA", "QUARTA", "QUINTA", "SEXTA", "SÁBADO"]
    readonly property var meses: ["JAN", "FEV", "MAR", "ABR", "MAI", "JUN", "JUL", "AGO", "SET", "OUT", "NOV", "DEZ"]

    opacity: Preferencias.relogioOpacidade
    spacing: escala * 0.022
    // Sombra escura atrás de letra clara e clara atrás de letra escura, para destacar em qualquer fundo.
    layer.enabled: Preferencias.relogioSombra && GraphicsInfo.api !== GraphicsInfo.Software
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: relogio.clara ? "#000000" : "#ffffff"
        shadowOpacity: relogio.clara ? 0.8 : 1
        shadowVerticalOffset: 4
        shadowBlur: 0.7
    }

    SystemClock {
        id: agora

        precision: Preferencias.relogioSegundos ? SystemClock.Seconds : SystemClock.Minutes
    }

    Letreiro {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Preferencias.relogioDia && relogio.estilo === "tracado"
        palavra: relogio.dias[agora.date.getDay()]
        altura: relogio.escala * 0.062
        cor: relogio.cor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Preferencias.relogioDia && relogio.estilo !== "tracado"
        text: relogio.dias[agora.date.getDay()]
        color: relogio.cor
        font.family: relogio.letra
        font.pixelSize: relogio.escala * 0.07
        font.weight: relogio.estilo === "fina" ? Font.Light : Font.Bold
        font.letterSpacing: relogio.escala * 0.012
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Preferencias.relogioData || Preferencias.relogioHora
        spacing: relogio.escala * 0.006

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: Preferencias.relogioData
            text: `${agora.date.getDate()} ${relogio.meses[agora.date.getMonth()]} ${agora.date.getFullYear()}`
            color: relogio.cor
            font.family: relogio.letra
            font.pixelSize: relogio.escala * 0.022
            font.letterSpacing: relogio.escala * 0.004
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: Preferencias.relogioHora
            text: `- ${Qt.formatTime(agora.date, (Preferencias.relogio12h ? "h:mm" : "HH:mm") + (Preferencias.relogioSegundos ? ":ss" : "") + (Preferencias.relogio12h ? " AP" : ""))} -`
            color: relogio.cor
            font.family: relogio.letra
            font.pixelSize: relogio.escala * 0.022
            font.letterSpacing: relogio.escala * 0.004
        }
    }
}
