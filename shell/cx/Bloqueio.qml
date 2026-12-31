// Tela de bloqueio. Só trava; destravar é com a senha ou a digital (não há comando para isso).
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.cx
import qs.cx.fundo

Scope {
    id: root

    property string senha
    property string erro
    onErroChanged: if (erro) Som.tocar("erro")
    property int dedosErrados: 0
    property int esperas: 0

    // Função, e não propriedade: ao destravar com a senha, a propriedade ligada a trava.locked ficava em "true".
    function travado() {
        return trava.locked;
    }

    function bloquear() {
        if (Preferencias.aoVivo)
            return;
        erro = "";
        dedosErrados = 0;
        esperas = 0;
        trava.locked = true;
        temDigital.running = true;
    }

    // D-09: com digital cadastrada, o dedo também destrava, sem esperar a senha.
    Process {
        id: temDigital

        command: ["sh", "-c", "fprintd-list \"$USER\" 2>/dev/null | grep -q -- '- #'"]
        onExited: codigo => {
            if (codigo === 0 && trava.locked)
                digital.start();
        }
    }

    PamContext {
        id: digital

        config: "fprint"
        configDirectory: Quickshell.shellPath("assets/pam.d")
        onCompleted: resultado => {
            if (resultado === PamResult.Success) {
                trava.locked = false;
                return;
            }
            // Erro é o tempo de espera do leitor acabar; os outros são um dedo que não bateu.
            if (resultado === PamResult.Error)
                root.esperas++;
            else {
                root.dedosErrados++;
                root.erro = qsTr("Digital não reconhecida");
            }
            // Cinco dedos errados ou um leitor que só dá erro: fica só a senha até a próxima vez.
            if (trava.locked && root.dedosErrados < 5 && root.esperas < 30)
                outraVez.start();
        }
    }

    Timer {
        id: outraVez

        interval: 1000
        onTriggered: {
            if (trava.locked)
                digital.start();
        }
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
            if (resultado === PamResult.Success) {
                trava.locked = false;
                digital.abort(); // solta o leitor já, para o sudo poder usá-lo
            } else {
                root.erro = qsTr("Senha incorreta");
            }
        }
    }

    WlSessionLock {
        id: trava

        onLockedChanged: {
            if (!locked)
                digital.abort();
        }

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

            // A foto já vem desfocada de um arquivo feito uma vez, quando foi escolhida.
            Image {
                anchors.fill: parent
                visible: superficie.comFoto
                fillMode: Image.PreserveAspectCrop
                cache: false
                source: superficie.comFoto ? "file://" + Preferencias.papelDesfocado : ""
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

            // Com a tela bloqueada, de uma notificação urgente só o nome do app: nunca o texto (P-02).
            Rectangle {
                anchors.top: parent.top
                anchors.topMargin: 2
                anchors.horizontalCenter: parent.horizontalCenter
                visible: Preferencias.notchBloqueio === "app" && NotchEventos.urgentes.length > 0
                width: avisoUrgente.implicitWidth + 32
                height: 36
                radius: 18
                color: NotchEventos.cor

                Text {
                    id: avisoUrgente

                    anchors.centerIn: parent
                    text: qsTr("Aviso urgente de %1").arg(NotchEventos.urgentes[0]?.appName || qsTr("um app"))
                    textFormat: Text.PlainText
                    color: NotchEventos.texto
                    font: Tema.fonte
                }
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
                    Layout.bottomMargin: recado.visible ? 0 : 32
                    visible: Preferencias.bloqueioData
                    text: Qt.formatDateTime(relogio.date, Qt.locale().dateFormat(Locale.ShortFormat).replace(/y+/, "yyyy"))
                    color: "#ffffff"
                    font.family: Tema.fonte.family
                    font.pixelSize: 16
                }

                Text {
                    id: recado

                    Layout.alignment: Qt.AlignHCenter
                    Layout.maximumWidth: 600
                    Layout.bottomMargin: 32
                    visible: text !== ""
                    text: Preferencias.bloqueioMensagem
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    horizontalAlignment: Text.AlignHCenter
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
                    visible: digital.active
                    text: qsTr("Ou encoste o dedo no leitor")
                    color: "#ffffff"
                    font.family: Tema.fonte.family
                    font.pixelSize: 14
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
