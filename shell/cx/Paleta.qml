// Cores do Cx OS para os controles do Qt (botões, listas, chaves, campos).
import QtQuick
import QtQuick.Controls.Basic
import qs.cx

Pane {
    padding: 0
    font: Tema.fonte
    background: Rectangle {
        color: Tema.fundo
    }
    palette.window: Tema.fundo
    palette.windowText: Tema.texto
    palette.base: Tema.fundoAlto
    palette.text: Tema.texto
    palette.button: Tema.fundoAlto
    palette.buttonText: Tema.texto
    palette.highlight: Tema.destaque
    palette.highlightedText: Tema.destaqueContraste
    palette.light: Tema.fundoAlto
    palette.midlight: Tema.linha
    palette.mid: Tema.linha
    palette.dark: Tema.destaque
    palette.brightText: Tema.destaqueContraste
    palette.placeholderText: Tema.textoFraco
}
