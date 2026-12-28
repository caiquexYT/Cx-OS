// Cartão da área de trabalho: arrasta pelo título e fica onde for solto.
import QtQuick
import qs.cx

Rectangle {
    id: cartao

    required property Item area
    property string titulo
    property real posX // canto de cima, à esquerda, em fração da tela
    property real posY
    default property alias conteudo: corpo.data

    signal solto(real x, real y)

    width: 260
    height: corpo.y + corpo.height + 14
    radius: Tema.raio + 4
    color: Tema.cartao
    opacity: Preferencias.widgetsOpacidade
    border.color: Tema.linha

    Binding {
        target: cartao
        property: "x"
        value: Math.max(0, Math.min(cartao.area.width - cartao.width, cartao.area.width * cartao.posX))
        when: !arraste.drag.active
        restoreMode: Binding.RestoreNone
    }

    Binding {
        target: cartao
        property: "y"
        value: Math.max(0, Math.min(cartao.area.height - cartao.height, cartao.area.height * cartao.posY))
        when: !arraste.drag.active
        restoreMode: Binding.RestoreNone
    }

    Text {
        x: 14
        y: 10
        text: cartao.titulo
        color: Tema.textoFraco
        font.family: Tema.fonte.family
        font.pixelSize: Tema.fonte.pixelSize
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: arraste

        width: parent.width
        height: 34
        cursorShape: Qt.SizeAllCursor
        drag.target: cartao
        drag.minimumX: 0
        drag.maximumX: cartao.area.width - cartao.width
        drag.minimumY: 0
        drag.maximumY: cartao.area.height - cartao.height
        onReleased: cartao.solto(cartao.x / cartao.area.width, cartao.y / cartao.area.height)
    }

    Item {
        id: corpo

        x: 14
        y: 38
        width: parent.width - 28
        height: childrenRect.height
    }
}
