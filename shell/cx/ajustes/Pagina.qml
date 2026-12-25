// Uma página dos Ajustes: título e as linhas num cartão, com rolagem.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import qs.cx

Flickable {
    id: pagina

    default property alias conteudo: coluna.data
    property string titulo

    contentHeight: coluna.implicitHeight + 112
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar {}

    Text {
        x: 32
        y: 24
        text: pagina.titulo
        color: Tema.texto
        font.family: Tema.fonte.family
        font.pixelSize: 24
        font.weight: Font.DemiBold
    }

    Rectangle {
        x: 24
        y: 72
        width: pagina.width - 48
        height: coluna.implicitHeight + 24
        radius: 12
        color: Tema.cartao
        border.color: Tema.linha
    }

    ColumnLayout {
        id: coluna

        x: 44
        y: 84
        width: pagina.width - 88
        spacing: 0
    }
}
