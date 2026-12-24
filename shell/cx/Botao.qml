// Botão da barra: ícone, símbolo ou texto; a linha embaixo marca a janela ativa.
import QtQuick
import Quickshell.Widgets
import qs.cx

Rectangle {
    id: botao

    property string icone
    property string simbolo // nome de um Material Symbol
    property string rotulo
    property bool ativo: false
    property bool apagado: false

    signal clicado
    signal meio

    implicitHeight: 36
    implicitWidth: Math.max(36, conteudo.implicitWidth + 16)
    radius: Tema.raio
    color: area.containsMouse || ativo ? Tema.fundoAlto : "transparent"
    opacity: apagado ? 0.55 : 1

    Row {
        id: conteudo

        anchors.centerIn: parent
        spacing: 8

        IconImage {
            anchors.verticalCenter: parent.verticalCenter
            visible: botao.icone !== ""
            implicitSize: 22
            source: botao.icone
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: botao.simbolo !== ""
            text: botao.simbolo
            color: Tema.texto
            font.family: "Material Symbols Outlined"
            font.pixelSize: 20
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: botao.rotulo !== ""
            width: Math.min(implicitWidth, 160)
            elide: Text.ElideRight
            text: botao.rotulo
            color: Tema.texto
            font: Tema.fonte
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        visible: botao.ativo
        width: parent.width - 12
        height: 2
        color: Tema.destaque
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: event => event.button === Qt.MiddleButton ? botao.meio() : botao.clicado()
    }
}
