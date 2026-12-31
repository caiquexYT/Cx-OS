// Botão da barra e do menu: ícone, símbolo ou texto; o fundo marca o que está sob o mouse ou em uso.
import QtQuick
import Quickshell.Widgets
import qs.cx

Rectangle {
    id: botao

    property string icone
    property string simbolo // nome de um Material Symbol
    property string rotulo
    property bool ativo: false
    property bool apagado: false
    property bool esquerda: false // conteúdo alinhado à esquerda, como item de menu
    property string nome: rotulo // lido pelo leitor de tela
    property int larguraRotulo: 160
    // O notch é sempre escuro, qualquer que seja o tema: ele troca estas três.
    property color cor: Tema.texto
    property color realce: Tema.cartao
    property color foco: Tema.foco

    Accessible.role: Accessible.Button
    Accessible.name: nome
    Accessible.onPressAction: clicado()

    // Também pelo teclado: Tab chega, Espaço ou Enter aperta.
    activeFocusOnTab: true
    Keys.onSpacePressed: clicado()
    Keys.onReturnPressed: clicado()
    Keys.onEnterPressed: clicado()
    // O botão direito pelo teclado: tecla Menu ou Shift+F10.
    Keys.onMenuPressed: direito()
    Keys.onPressed: evento => {
        if (evento.key === Qt.Key_F10 && evento.modifiers & Qt.ShiftModifier) {
            direito();
            evento.accepted = true;
        }
    }
    border.width: activeFocus ? 2 : 0
    border.color: botao.foco

    readonly property alias sobre: area.containsMouse
    signal clicado
    signal meio
    signal direito

    implicitHeight: 36
    implicitWidth: Math.max(36, conteudo.implicitWidth + 16)
    radius: Tema.raio
    color: area.containsMouse || ativo ? botao.realce : "transparent"
    opacity: apagado ? 0.55 : 1

    Row {
        id: conteudo

        x: botao.esquerda ? 12 : (parent.width - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        IconImage {
            anchors.verticalCenter: parent.verticalCenter
            visible: botao.icone !== ""
            implicitSize: 22
            source: botao.icone
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: botao.simbolo !== ""
            text: botao.simbolo
            color: botao.cor
            font.family: Tema.simbolos
            font.variableAxes: Tema.eixosSimbolos
            font.pixelSize: 20
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: botao.rotulo !== ""
            width: Math.min(implicitWidth, botao.larguraRotulo)
            elide: Text.ElideRight
            text: botao.rotulo
            color: botao.cor
            font: Tema.fonte
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: event => event.button === Qt.MiddleButton ? botao.meio() : event.button === Qt.RightButton ? botao.direito() : botao.clicado()
    }
}
