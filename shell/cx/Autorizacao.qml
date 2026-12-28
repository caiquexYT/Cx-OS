// Pede a senha quando um app precisa de permissão de administrador (polkit).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Polkit
import qs.cx

Scope {
    PolkitAgent {
        id: agente
    }

    LazyLoader {
        active: agente.isActive

        FloatingWindow {
            id: janela

            readonly property var pedido: agente.flow

            title: qsTr("Autorização")
            implicitWidth: 440
            implicitHeight: 220
            color: Tema.fundo
            onVisibleChanged: {
                if (!visible && pedido && !pedido.isCompleted)
                    pedido.cancelAuthenticationRequest();
            }

            Paleta {
                anchors.fill: parent

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 12

                    Text {
                        Layout.fillWidth: true
                        text: janela.pedido?.message ?? ""
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        color: Tema.texto
                        font: Tema.fonte
                    }

                    Campo {
                        id: senha

                        Layout.fillWidth: true
                        focus: true
                        echoMode: janela.pedido?.responseVisible ? TextInput.Normal : TextInput.Password
                        placeholderText: qsTr("Senha")
                        onAccepted: {
                            janela.pedido?.submit(text);
                            text = "";
                        }
                        Component.onCompleted: forceActiveFocus()
                    }

                    Text {
                        readonly property bool falhou: janela.pedido?.failed ?? false
                        onFalhouChanged: if (falhou) Som.tocar("erro")

                        Layout.fillWidth: true
                        text: janela.pedido?.failed ? qsTr("Senha incorreta. Tente de novo.") : (janela.pedido?.supplementaryMessage ?? "")
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        color: Tema.destaqueTexto
                        font: Tema.fonte
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignRight

                        Acao {
                            text: qsTr("Cancelar")
                            onClicked: janela.pedido?.cancelAuthenticationRequest()
                        }

                        Acao {
                            text: qsTr("Confirmar")
                            highlighted: true
                            onClicked: senha.accepted()
                        }
                    }
                }
            }
        }
    }
}
