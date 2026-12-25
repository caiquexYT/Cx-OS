// Notas na área de trabalho: o texto fica guardado sozinho e não muda com o modelo visual.
import QtQuick
import qs.cx

Widget {
    id: notas

    titulo: qsTr("Notas")
    posX: Preferencias.notasX
    posY: Preferencias.notasY
    onSolto: (x, y) => {
        Preferencias.notasX = x;
        Preferencias.notasY = y;
    }

    Flickable {
        id: rolagem

        width: parent.width
        height: 160
        contentHeight: texto.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        TextEdit {
            id: texto

            readonly property string salvo: Preferencias.notas

            width: rolagem.width
            height: Math.max(rolagem.height, contentHeight)
            wrapMode: TextEdit.Wrap
            textFormat: TextEdit.PlainText
            color: Tema.texto
            selectionColor: Tema.destaque
            selectedTextColor: Tema.destaqueContraste
            font: Tema.fonte
            selectByMouse: true
            Accessible.name: notas.titulo

            Component.onCompleted: text = salvo
            onSalvoChanged: if (!activeFocus && text !== salvo) text = salvo
            onTextChanged: if (text !== salvo) guardar.restart()
            onCursorRectangleChanged: {
                if (cursorRectangle.y < rolagem.contentY)
                    rolagem.contentY = cursorRectangle.y;
                else if (cursorRectangle.y + cursorRectangle.height > rolagem.contentY + rolagem.height)
                    rolagem.contentY = cursorRectangle.y + cursorRectangle.height - rolagem.height;
            }

            Timer {
                id: guardar

                interval: 500
                onTriggered: Preferencias.notas = texto.text
            }

            Text {
                visible: texto.text === "" && !texto.activeFocus
                text: qsTr("Clique e escreva.")
                color: Tema.textoFraco
                font: Tema.fonte
            }
        }
    }
}
