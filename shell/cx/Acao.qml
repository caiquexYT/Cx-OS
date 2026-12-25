// Botão dos Ajustes: retângulo com um canto pequeno; o principal na cor de destaque.
import QtQuick
import QtQuick.Controls.Basic
import qs.cx

Button {
    id: acao

    implicitHeight: 32
    leftPadding: 14
    rightPadding: 14
    font: Tema.fonte
    opacity: enabled ? 1 : 0.45

    background: Rectangle {
        radius: Tema.raio
        color: acao.highlighted ? Tema.destaque : acao.hovered ? Tema.linha : acao.flat ? "transparent" : Tema.fundoAlto
        border.width: acao.visualFocus ? 1 : 0
        border.color: Tema.texto
    }

    contentItem: Text {
        text: acao.text
        font: acao.font
        color: acao.highlighted ? "#ffffff" : Tema.texto
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
