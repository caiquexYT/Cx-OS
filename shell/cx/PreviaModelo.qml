// Desenho pequeno de como um modelo fica: fundo, relógio, uma janela e a barra.
import QtQuick
import qs.cx

Rectangle {
    id: previa

    property var v // valores do modelo
    readonly property bool escuro: v.tema === "escuro" || (v.tema === "auto" && Preferencias.escuro)
    readonly property var cores: escuro ? Tokens.escuro : Tokens.claro
    readonly property color destaque: v.destaque === Tokens.destaques[0][0] && escuro ? Tokens.destaques[0][3] : v.destaque
    readonly property color tinta: v.corFundo || v.destaque
    readonly property real canto: ({ quadrado: 1, arredondado: 7 })[v.cantos] ?? 4

    color: Qt.tint(escuro ? "#1b1c20" : "#c9cacd", Qt.alpha(tinta, 0.2))
    clip: true

    Image {
        anchors.fill: parent
        visible: !!previa.v.papel
        asynchronous: true
        sourceSize.width: 320
        fillMode: Image.PreserveAspectCrop
        source: previa.v.papel ? "file://" + previa.v.papel : ""
    }

    // As ondas, em duas formas suaves.
    Repeater {
        model: previa.v.papel ? 0 : 2

        Rectangle {
            required property int index

            width: previa.width * 1.4
            height: width
            radius: width / 2
            x: index === 0 ? -previa.width * 0.7 : previa.width * 0.1
            y: previa.height * (index === 0 ? 0.62 : 0.74)
            color: Qt.tint(previa.escuro ? "#0a0b0e" : "#9a9ca1", Qt.alpha(previa.tinta, 0.2))
            opacity: index === 0 ? 0.8 : 1
        }
    }

    Column {
        visible: previa.v.mostrarDiaHora
        x: previa.width * previa.v.relogioX - width / 2
        y: previa.height * previa.v.relogioY - 8
        opacity: previa.v.relogioOpacidade

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: previa.v.relogioDia
            text: "SEXTA"
            color: previa.v.corTexto || (previa.v.papel || previa.escuro ? "#ffffff" : "#1d1e21")
            font.family: previa.v.relogioEstilo === "mono" ? "Noto Sans Mono" : previa.v.fonte
            font.pixelSize: 14 * previa.v.relogioTamanho
            font.weight: previa.v.relogioEstilo === "forte" ? Font.Bold : Font.Light
            font.letterSpacing: 3
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: previa.v.relogioHora
            text: previa.v.relogio12h ? "4:30 PM" : "16:30"
            color: previa.v.corTexto || (previa.v.papel || previa.escuro ? "#ffffff" : "#1d1e21")
            font.family: previa.v.fonte
            font.pixelSize: 8
        }
    }

    // Uma janela com a barra de título.
    Rectangle {
        x: previa.width * 0.04
        y: previa.height * 0.07
        width: previa.width * 0.23
        height: previa.height * 0.24
        radius: previa.canto
        color: previa.cores.fundo
        opacity: previa.v.opacidadeJanelas
        border.width: previa.v.borda ? 1 : 0
        border.color: previa.v.bordaDestaque ? previa.destaque : previa.cores.linha

        Row {
            x: previa.v.botoesEsquerda ? 3 : parent.width - width - 3
            y: 3
            spacing: 2

            Repeater {
                model: 3

                Rectangle {
                    width: 4
                    height: 4
                    radius: 2
                    color: previa.cores.textoFraco
                }
            }
        }
    }

    // A barra com o botão do menu e alguns apps.
    Rectangle {
        width: parent.width
        height: ({ pequena: 11, grande: 17 })[previa.v.barraAltura] ?? 14
        y: previa.v.barraTopo ? 0 : parent.height - height
        visible: !previa.v.ocultarBarra
        color: previa.v.material === "vidro" ? Qt.alpha(previa.cores.lateral, previa.v.opacidadeVidro) : previa.cores.lateral

        Row {
            anchors.verticalCenter: parent.verticalCenter
            x: previa.v.barraCentro ? (parent.width - width) / 2 : 4
            spacing: 3

            Repeater {
                model: 5

                Rectangle {
                    required property int index

                    width: ({ pequeno: 6, grande: 10 })[previa.v.iconeTamanho] ?? 8
                    height: width
                    radius: previa.canto / 2
                    color: index === 0 ? previa.destaque : previa.cores.textoFraco
                }
            }
        }
    }

    // Widgets ligados, no lugar em que ficam.
    Repeater {
        model: [[previa.v.mostrarUso, previa.v.usoX, previa.v.usoY], [previa.v.mostrarNotas, previa.v.notasX, previa.v.notasY]]

        Rectangle {
            required property var modelData

            visible: modelData[0]
            x: Math.min(previa.width - width - 2, previa.width * modelData[1])
            y: previa.height * modelData[2]
            width: 24
            height: 18
            radius: previa.canto / 2
            color: previa.cores.cartao
            border.color: previa.cores.linha
        }
    }
}
