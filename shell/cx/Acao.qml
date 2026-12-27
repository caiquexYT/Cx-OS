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

    background: Rectangle {
        radius: Tema.raio
        color: !acao.enabled ? Tema.fundoAlto : acao.highlighted ? (acao.down ? Qt.darker(Tema.destaque, 1.15) : Tema.destaque) : acao.down ? Tema.linhaForte : acao.hovered ? Tema.linha : acao.flat ? "transparent" : Tema.fundoAlto
        border.width: acao.visualFocus ? 2 : 0
        border.color: acao.highlighted ? Tema.destaqueContraste : Tema.foco
    }

    contentItem: Text {
        text: acao.text
        font: acao.font
        color: !acao.enabled ? Tema.textoInativo : acao.highlighted ? Tema.destaqueContraste : Tema.texto
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
