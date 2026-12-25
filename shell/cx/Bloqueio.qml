// Tela de bloqueio. Só trava; destravar é sempre com a senha (não há comando para isso).
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.cx
import qs.cx.fundo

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
            id: superficie

            color: Tema.fundo

            // As ondas paradas, a foto escolhida desfocada uma vez, ou uma cor lisa.
            readonly property bool comFoto: Preferencias.bloqueioFundo === "area" && !!Preferencias.papel

            OndasDesenho {
                anchors.fill: parent
                visible: !superficie.comFoto && Preferencias.bloqueioFundo !== "cor"
            }

            Rectangle {
                anchors.fill: parent
                visible: Preferencias.bloqueioFundo === "cor"
                color: Preferencias.corFundo || "#0b0c0f"
            }

            Image {
                id: papel

                anchors.fill: parent
                visible: superficie.comFoto && GraphicsInfo.api === GraphicsInfo.Software
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: width
                source: Preferencias.papel ? "file://" + Preferencias.papel : ""
            }

            MultiEffect {
                anchors.fill: papel
                visible: superficie.comFoto && !papel.visible
                source: papel
                autoPaddingEnabled: false
                blurEnabled: true
                blur: 1
                blurMax: 48
            }

            // Escurece o papel para o texto branco ter contraste em qualquer foto.
            Rectangle {
                anchors.fill: parent
                color: "#66000a20"
            }

            SystemClock {
                id: relogio

                precision: SystemClock.Minutes
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 12

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(relogio.date, Preferencias.relogio12h ? "h:mm AP" : "HH:mm")
                    color: "#ffffff"
                    font.family: Tema.fonte.family
                    font.pixelSize: Preferencias.bloqueioRelogio === "grande" ? 144 : 96
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.bottomMargin: 32
                    visible: Preferencias.bloqueioData
                    text: Qt.formatDateTime(relogio.date, "dd/MM/yyyy")
                    color: "#ffffff"
                    font.family: Tema.fonte.family
                    font.pixelSize: 16
                }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 88
                    implicitHeight: 88
                    visible: Preferencias.bloqueioAvatar
                    radius: 44
                    color: Tema.destaque

                    Text {
                        anchors.centerIn: parent
                        text: (Quickshell.env("USER") ?? "").charAt(0).toUpperCase()
                        color: Tema.destaqueContraste
                        font.family: Tema.fonte.family
                        font.pixelSize: 36
                    }
                }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 280
                    implicitHeight: 40
                    radius: 20
                    color: Tema.cartao
                    border.width: campo.activeFocus ? 2 : 1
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
                    color: "#ffd0d0"
                    font.family: Tema.fonte.family
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
