// Controle deslizante: trilho fino e pegador retangular.
import QtQuick
import QtQuick.Controls.Basic
import qs.cx

Slider {
    id: deslizante

    background: Rectangle {
        x: deslizante.leftPadding
        y: deslizante.topPadding + (deslizante.availableHeight - height) / 2
        width: deslizante.availableWidth
        height: 2
        color: Tema.linha

        Rectangle {
            width: deslizante.visualPosition * parent.width
            height: 2
            color: Tema.destaque
        }
    }

    handle: Rectangle {
        x: deslizante.leftPadding + deslizante.visualPosition * (deslizante.availableWidth - width)
        y: deslizante.topPadding + (deslizante.availableHeight - height) / 2
        implicitWidth: 12
        implicitHeight: 20
        radius: Tema.raio
        color: deslizante.pressed ? Tema.destaque : Tema.texto
    }
}
