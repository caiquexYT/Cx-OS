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
    // As cores do texto e da lista vêm junto: sem isto, fora das janelas com Paleta o Qt escreve
    // em cinza escuro sobre o fundo escuro e a caixa parece vazia.
    palette.buttonText: Tema.texto
    palette.text: Tema.texto
    palette.window: Tema.fundoAlto
    palette.dark: Tema.textoFraco
    palette.mid: Tema.linha
    palette.light: Tema.linha // fundo do item apontado na lista
    palette.midlight: Tema.linhaForte
    palette.highlight: Tema.destaque
    palette.highlightedText: Tema.texto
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
