// Modo seguro: a interface não abriu 3 vezes com os ajustes da pessoa e abriu com o padrão.
// Nada foi apagado; aqui se escolhe o que fazer com os arquivos.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

Scope {
    id: modo

    property bool aberto: Preferencias.seguro

    FileView {
        id: guardado

        path: `${Preferencias.estadoCx}/seguro` // o arquivo diz onde ficou a cópia
        blockLoading: true
        printErrors: false
    }

    function escolher(acao) {
        aberto = false;
        Quickshell.execDetached(["/usr/lib/cxos/iniciar", "--depois", acao]);
    }

    LazyLoader {
        active: modo.aberto

        FloatingWindow {
            title: qsTr("Modo seguro")
            implicitWidth: 560
            implicitHeight: 290
            color: Tema.fundo
            onVisibleChanged: if (!visible) modo.aberto = false

            Paleta {
                anchors.fill: parent

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 12

                    Text {
                        text: qsTr("O Cx OS abriu no modo seguro")
                        color: Tema.texto
                        font.family: Tema.fonte.family
                        font.pixelSize: 20
                        font.weight: Font.DemiBold
                    }

                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Com os seus ajustes a interface não abriu 3 vezes seguidas, então ela abriu com o padrão. Nada foi apagado. Uma cópia dos seus arquivos está em:\n%1").arg(guardado.text())
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        color: Tema.texto
                        font: Tema.fonte
                    }

                    Item {
                        Layout.fillHeight: true
                    }

                    Acao {
                        Layout.fillWidth: true
                        highlighted: true
                        focus: true
                        Component.onCompleted: forceActiveFocus() // Espaço já escolhe esta
                        text: qsTr("Voltar à última que funcionou")
                        onClicked: modo.escolher("voltar")
                    }

                    Acao {
                        Layout.fillWidth: true
                        text: qsTr("Continuar no padrão")
                        onClicked: modo.escolher("padrao")
                    }

                    Acao {
                        Layout.fillWidth: true
                        text: qsTr("Tentar a minha de novo")
                        onClicked: modo.escolher("tentar")
                    }
                }
            }
        }
    }
}
