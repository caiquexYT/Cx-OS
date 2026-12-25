// Tela de bloqueio. Só trava; destravar é sempre com a senha (não há comando para isso).
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.cx

Scope {
    id: root

    property string senha
    property string erro

    function bloquear() {
        if (Preferencias.aoVivo)
            return;
        erro = "";
        trava.locked = true;
    }

    function tentar(texto) {
        if (pam.active || texto === "")
            return;
        senha = texto;
        erro = "";
        pam.start();
    }

    PamContext {
        id: pam

        config: "cxos-bloqueio"
        configDirectory: Quickshell.shellPath("assets/pam.d")
        onPamMessage: {
            if (responseRequired)
                respond(root.senha);
        }
        onCompleted: resultado => {
            root.senha = "";
            if (resultado === PamResult.Success)
                trava.locked = false;
            else
                root.erro = qsTr("Senha incorreta");
        }
    }

    WlSessionLock {
        id: trava

        WlSessionLockSurface {
            color: Tema.fundo

            SystemClock {
                id: relogio

                precision: SystemClock.Minutes
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 12

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(relogio.date, "HH:mm")
                    color: Tema.texto
                    font.family: Tema.fonte.family
                    font.pixelSize: 96
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.bottomMargin: 32
                    text: Qt.formatDateTime(relogio.date, "dd/MM/yyyy")
                    color: Tema.textoFraco
                    font: Tema.fonte
                }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 280
                    implicitHeight: 40
                    radius: Tema.raio
                    color: Tema.fundoAlto
                    border.color: campo.activeFocus ? Tema.destaque : Tema.linha

                    TextInput {
                        id: campo

                        anchors.fill: parent
                        anchors.margins: 12
                        focus: true
                        echoMode: TextInput.Password
                        color: Tema.texto
                        font: Tema.fonte
                        enabled: !pam.active
                        onAccepted: {
                            root.tentar(text);
                            text = "";
                        }
                        onEnabledChanged: {
                            if (enabled)
                                forceActiveFocus();
                        }

                        Text {
                            visible: campo.text === ""
                            text: pam.active ? qsTr("Conferindo…") : qsTr("Senha")
                            color: Tema.textoFraco
                            font: Tema.fonte
                        }
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.erro
                    color: Tema.destaqueTexto
                    font: Tema.fonte
                }
            }
        }
    }
}
