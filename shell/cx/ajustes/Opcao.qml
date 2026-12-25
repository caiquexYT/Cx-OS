// Linha com uma lista de escolhas: `valores` é o que se grava, `nomes` é o que se lê.
import QtQuick
import qs.cx

Linha {
    id: opcao

    property var valores: []
    property var nomes: []
    property var valor
    property string vazio: qsTr("Escolher…") // quando o valor atual não está na lista

    signal escolhido(var valor)

    Escolha {
        implicitWidth: 240
        model: opcao.nomes
        currentIndex: opcao.valores.indexOf(opcao.valor)
        displayText: currentIndex < 0 ? opcao.vazio : currentText
        onActivated: i => opcao.escolhido(opcao.valores[i])
    }
}
