// Bolinhas de cor, com "Automática" na frente. A barra de matiz dá qualquer outra cor.
import QtQuick
import qs.cx

Column {
    id: escolha

    property string valor // "" = automática
    property var opcoes // [[cor, nome]]
    property bool semAutomatica: false
    signal escolhido(string cor)

    spacing: 8

    Row {
        anchors.right: parent.right
        spacing: 8

        Botao {
            anchors.verticalCenter: parent.verticalCenter
            visible: !escolha.semAutomatica
            rotulo: qsTr("Automática")
            ativo: escolha.valor === ""
            onClicado: escolha.escolhido("")
        }

        Repeater {
            model: escolha.opcoes

            Rectangle {
                id: bolinha

                required property var modelData

                anchors.verticalCenter: parent.verticalCenter
                width: 24
                height: 24
                radius: 12
                color: modelData[2] ?? modelData[0] // cor mostrada, se diferente da gravada
                border.width: escolha.valor === modelData[0] || activeFocus ? 3 : 1
                border.color: activeFocus ? Tema.foco : escolha.valor === modelData[0] ? Tema.destaque : Tema.linha

                Accessible.name: modelData[1]
                Accessible.role: Accessible.Button
                Accessible.onPressAction: escolha.escolhido(modelData[0])
                activeFocusOnTab: true
                Keys.onSpacePressed: escolha.escolhido(modelData[0])
                Keys.onReturnPressed: escolha.escolhido(modelData[0])

                MouseArea {
                    anchors.fill: parent
                    onClicked: escolha.escolhido(bolinha.modelData[0])
                }
            }
        }
    }

    Row {
        anchors.right: parent.right
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("Outra cor")
            color: Tema.textoFraco
            font: Tema.fonte
        }

        Deslizante {
            readonly property color atual: escolha.valor || "#808080"

            width: 220
            from: 0
            to: 1
            value: Math.max(0, atual.hslHue)
            onMoved: escolha.escolhido(Qt.hsla(value, 0.6, 0.5, 1).toString())
            Accessible.name: qsTr("Outra cor")
        }
    }
}
