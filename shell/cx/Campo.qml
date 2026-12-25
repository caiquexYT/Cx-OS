// Campo de texto (senhas inclusive).
import QtQuick
import QtQuick.Controls.Basic
import qs.cx

TextField {
    id: campo

    implicitHeight: 34
    font: Tema.fonte
    color: Tema.texto
    placeholderTextColor: Tema.textoFraco

    background: Rectangle {
        radius: Tema.raio
        color: Tema.fundoAlto
        border.color: campo.activeFocus ? Tema.destaque : Tema.linha
    }
}
