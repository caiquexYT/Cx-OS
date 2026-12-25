// Nada que apaga acontece com um clique só: o botão pergunta antes.
import QtQuick
import QtQuick.Layouts
import qs.cx

RowLayout {
    id: confirmar

    property string rotulo
    property string pergunta: qsTr("Tem certeza?")
    property bool perguntando: false

    signal confirmado

    spacing: 8

    Acao {
        visible: !confirmar.perguntando
        text: confirmar.rotulo
        onClicked: confirmar.perguntando = true
    }

    Text {
        visible: confirmar.perguntando
        Layout.maximumWidth: 240
        wrapMode: Text.Wrap
        text: confirmar.pergunta
        color: Tema.destaqueTexto
        font: Tema.fonte
    }

    Acao {
        visible: confirmar.perguntando
        highlighted: true
        text: qsTr("Sim")
        onClicked: {
            confirmar.perguntando = false;
            confirmar.confirmado();
        }
    }

    Acao {
        visible: confirmar.perguntando
        text: qsTr("Não")
        onClicked: confirmar.perguntando = false
    }
}
