// Nome (e detalhe) à esquerda, controles à direita, e uma linha de 1 px embaixo.
import QtQuick
import QtQuick.Layouts
import qs.cx

ColumnLayout {
    id: linha

    default property alias controles: lugar.data
    property string nome
    property string detalhe
    property bool alerta: false

    Layout.fillWidth: true
    spacing: 0

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 10 * Tema.densidade
        Layout.bottomMargin: 10 * Tema.densidade
        spacing: 16

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: linha.nome
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Tema.texto
                font: Tema.fonte
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: linha.detalhe
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                color: linha.alerta ? Tema.destaqueTexto : Tema.textoFraco
                font.family: Tema.fonte.family
                font.pixelSize: 12
            }
        }

        RowLayout {
            id: lugar

            spacing: 8
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Tema.linha
    }
}
