// Chave de recuperação do disco criptografado (N-12): o instalador gera, grava num arquivo que só quem
// está na sessão lê e pede esta janela. Só depois de "Anotei" o arquivo recebe "confirmado" e a instalação
// termina. A chave não é enviada nem guardada em lugar nenhum.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

LazyLoader {
    id: recuperacao

    property string arquivo

    function mostrar(caminho) {
        arquivo = caminho;
        active = true; // chamada de novo com a janela aberta: nada muda
    }

    FloatingWindow {
        id: janela

        title: qsTr("Chave de recuperação do disco")
        implicitWidth: 720
        implicitHeight: 440
        color: Tema.fundo
        onVisibleChanged: {
            if (!visible)
                recuperacao.active = false;
        }

        FileView {
            id: guardada

            path: recuperacao.arquivo
            blockLoading: true
            blockWrites: true
            onSaved: recuperacao.active = false
        }

        Paleta {
            anchors.fill: parent
            focus: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Text {
                    Layout.fillWidth: true
                    text: qsTr("Anote esta chave antes de continuar")
                    color: Tema.texto
                    font.family: Tema.fonte.family
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    color: Tema.textoFraco
                    font: Tema.fonte
                    text: qsTr("Se você esquecer a senha do disco, é com ela que os arquivos voltam. Sem a senha e sem a chave, ninguém recupera: ela não é enviada a lugar nenhum. Guarde fora deste computador.")
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 92
                    radius: Tema.raio
                    color: Tema.cartao
                    border.color: Tema.linha

                    Text {
                        id: chave

                        anchors.centerIn: parent
                        text: guardada.text().split("\n")[0]
                        textFormat: Text.PlainText
                        color: Tema.texto
                        font.family: "Noto Sans Mono"
                        font.pixelSize: 30
                    }
                }

                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    color: Tema.textoFraco
                    font: Tema.fonte
                    text: qsTr("Para usar: quando o computador ligar e pedir a senha do disco, digite a chave, com os hífens.")
                }

                Item {
                    Layout.fillHeight: true
                }

                CheckBox {
                    id: anotei

                    focus: true
                    text: qsTr("Anotei num papel ou guardei em outro aparelho")
                }

                Acao {
                    Layout.alignment: Qt.AlignRight
                    text: qsTr("Continuar a instalação")
                    enabled: anotei.checked && chave.text !== ""
                    onClicked: guardada.setText("confirmado\n")
                }
            }
        }
    }
}
