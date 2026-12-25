// Liga e desliga, sem formato de pílula.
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
        radius: Tema.raio
        color: chave.checked ? Tema.destaque : "transparent"
        border.color: chave.checked ? Tema.destaque : Tema.textoFraco

        Rectangle {
            x: chave.checked ? parent.width - width - 3 : 3
            y: 3
            width: 16
            height: 16
            radius: 2
            color: chave.checked ? "#ffffff" : Tema.textoFraco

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
