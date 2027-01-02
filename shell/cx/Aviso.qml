// Cartão de uma notificação, usado no canto e na central: título, texto e botões de ação.
import QtQuick
import QtQuick.Layouts
import qs.cx

Rectangle {
    id: cartao

    required property var aviso
    signal fechar

    implicitHeight: conteudo.implicitHeight + 24
    radius: Tema.raioJanela
    color: Tema.cartao
    border.color: activeFocus ? Tema.foco : Tema.linha
    // Pelo teclado (central de notificações): Tab chega no aviso, Enter abre.
    activeFocusOnTab: true
    Keys.onReturnPressed: Avisos.abrir(aviso)
    Keys.onEnterPressed: Avisos.abrir(aviso)

    MouseArea {
        anchors.fill: parent
        onClicked: Avisos.abrir(cartao.aviso)
    }

    ColumnLayout {
        id: conteudo

        x: 12
        y: 12
        width: parent.width - 24
        spacing: 4

        RowLayout {
            Layout.fillWidth: true

            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: cartao.aviso.summary
                Accessible.role: Accessible.StaticText // o leitor de tela lê o aviso
                Accessible.name: text
                textFormat: Text.PlainText
                color: Tema.texto
                font.family: Tema.fonte.family
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            Botao {
                implicitWidth: 28
                implicitHeight: 24
                simbolo: "close"
                Accessible.name: qsTr("Dispensar")
                onClicado: cartao.fechar()
            }
        }

        // Miniatura (capturas e gravações mandam a imagem).
        Image {
            Layout.fillWidth: true
            Layout.preferredHeight: 120
            visible: source != ""
            source: cartao.aviso.image ?? ""
            fillMode: Image.PreserveAspectFit
            sourceSize.width: 640
            asynchronous: true
        }

        Text {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            visible: text !== ""
            text: cartao.aviso.body
            Accessible.role: Accessible.StaticText
            Accessible.name: text
            textFormat: Text.PlainText
            color: Tema.textoFraco
            font: Tema.fonte
        }

        Flow {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: cartao.aviso.actions.filter(a => a.identifier !== "default").slice(0, 4)

                Acao {
                    required property var modelData

                    text: modelData.text
                    onClicked: modelData.invoke()
                }
            }
        }
    }
}
