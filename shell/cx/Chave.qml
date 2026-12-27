// Liga e desliga.
import QtQuick
import QtQuick.Controls.Basic
import qs.cx

Switch {
    id: chave

    font: Tema.fonte

    indicator: Rectangle {
        x: chave.leftPadding
        y: chave.topPadding + (chave.availableHeight - height) / 2
        implicitWidth: 40
        implicitHeight: 22
        radius: height / 2
        color: chave.checked ? Tema.destaque : "transparent"
        border.width: chave.visualFocus ? 2 : 1
        border.color: chave.visualFocus ? Tema.foco : chave.checked ? Tema.destaque : Tema.textoFraco

        Rectangle {
            x: chave.checked ? parent.width - width - 3 : 3
            y: 3
            width: 16
            height: 16
            radius: 8
            color: chave.checked ? Tema.destaqueContraste : Tema.textoFraco

            Behavior on x {
                NumberAnimation {
                    duration: Tema.duracao
                }
            }
        }
    }

    contentItem: Text {
        leftPadding: chave.text ? chave.indicator.width + 8 : chave.indicator.width
        text: chave.text
        font: chave.font
        color: Tema.texto
        verticalAlignment: Text.AlignVCenter
    }
}
