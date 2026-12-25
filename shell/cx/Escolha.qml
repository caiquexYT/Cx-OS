// Lista de opções com o mesmo canto dos outros controles.
import QtQuick
import QtQuick.Controls.Basic
import qs.cx

ComboBox {
    id: escolha

    implicitHeight: 32
    font: Tema.fonte

    background: Rectangle {
        radius: Tema.raio
        color: escolha.hovered ? Tema.linha : Tema.fundoAlto
        border.width: escolha.visualFocus ? 1 : 0
        border.color: Tema.texto
    }
}
