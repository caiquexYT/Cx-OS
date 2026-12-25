// Uma página dos Ajustes: título e linhas, com rolagem.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import qs.cx

Flickable {
    id: pagina

    default property alias conteudo: coluna.data
    property string titulo

    contentHeight: coluna.implicitHeight + 48
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar {}

    ColumnLayout {
        id: coluna

        x: 32
        y: 24
        width: pagina.width - 64
        spacing: 0

        Text {
            Layout.bottomMargin: 16
            text: pagina.titulo
            color: Tema.texto
            font.family: Tema.fonte.family
            font.pixelSize: 24
        }
    }
}
