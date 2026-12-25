// Lista de opções com o mesmo canto dos outros controles.
import QtQuick
import QtQuick.Controls.Basic
import qs.cx

ComboBox {
    id: escolha

    // Índice do valor em vigor. O ComboBox volta ao 1º item quando a lista chega depois; aqui ele é reposto.
    property int atual: -1
    function sincronizar() {
        currentIndex = atual;
    }

    implicitHeight: 32
    font: Tema.fonte
    onAtualChanged: sincronizar()
    onModelChanged: Qt.callLater(sincronizar)
    Component.onCompleted: sincronizar()

    background: Rectangle {
        radius: Tema.raio
        color: escolha.hovered ? Tema.linha : Tema.fundoAlto
        border.width: escolha.visualFocus ? 1 : 0
        border.color: Tema.texto
    }
}
