// Controle deslizante: trilho fino e pegador redondo.
import QtQuick
import QtQuick.Controls.Basic
import qs.cx

Slider {
    id: deslizante

    background: Rectangle {
        x: deslizante.leftPadding
        y: deslizante.topPadding + (deslizante.availableHeight - height) / 2
        width: deslizante.availableWidth
        height: 4
        radius: 2
        color: Tema.linha

        Rectangle {
            width: deslizante.visualPosition * parent.width
            height: 4
            radius: 2
            color: Tema.destaque
        }
    }

    handle: Rectangle {
        x: deslizante.leftPadding + deslizante.visualPosition * (deslizante.availableWidth - width)
        y: deslizante.topPadding + (deslizante.availableHeight - height) / 2
        implicitWidth: 18
        implicitHeight: 18
        radius: 9
        color: Tema.destaque
        border.width: 3
        border.color: deslizante.visualFocus ? Tema.foco : Tema.cartao
    }
}
