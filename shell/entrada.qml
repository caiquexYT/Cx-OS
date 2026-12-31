//@ pragma DefaultEnv QS_NO_RELOAD_POPUP=1
//@ pragma IconTheme Papirus

// Tela de entrada (greetd): nome e senha, e a área de trabalho começa. Roda como o usuário do
// greetd, por isso não usa as preferências de ninguém.
import QtQuick
import QtQuick.Layouts
import CxIdioma // traduções (distro/idioma)
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import Quickshell.Wayland

ShellRoot {
    id: root

    property string usuario
    property string senha
    property string erro
    property bool ocupado: false
    // Escolhas gravadas pelo administrador em Super+C > Tela de bloqueio (/usr/lib/cxos/entrada).
    property var escolhas: ({})

    FileView {
        path: "/var/lib/cxos/entrada"
        printErrors: false
        onLoaded: { // o JavaScript do Qt não tem Object.fromEntries
            const e = {};
            for (const l of text().split("\n")) {
                const i = l.indexOf("=");
                if (i > 0)
                    e[l.slice(0, i)] = l.slice(i + 1);
            }
            root.escolhas = e;
        }
    }

    function entrar() {
        if (ocupado || !usuario || !senha)
            return;
        erro = "";
        ocupado = true;
        Greetd.createSession(usuario);
    }

    // Sugere a primeira conta de pessoa (uid de 1000 a 59999) do computador.
    FileView {
        path: "/etc/passwd"
        onLoaded: {
            const conta = text().split("\n").map(l => l.split(":")).find(c => c[2] >= 1000 && c[2] < 60000);
            if (conta)
                root.usuario = conta[0];
        }
    }

    Connections {
        target: Greetd

        function onAuthMessage(mensagem, erroPam, precisaResposta, mostrar) {
            if (precisaResposta)
                Greetd.respond(root.senha);
            else if (erroPam)
                root.erro = mensagem;
        }

        function onAuthFailure(mensagem) {
            root.erro = qsTr("Nome ou senha incorretos");
            root.senha = "";
            root.ocupado = false;
        }

        function onError(mensagem) {
            root.erro = mensagem;
            root.ocupado = false;
        }

        function onReadyToLaunch() {
            root.senha = "";
            Greetd.launch(["start-hyprland"]);
        }
    }

    PanelWindow {
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "#0b0c0f"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // Já desfocado no arquivo: nada de desfoque em tempo real.
        Image {
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            cache: false
            source: root.escolhas.fundo === "foto" ? "file:///var/lib/cxos/entrada-fundo" : Quickshell.shellPath("assets/ondas-desfocado.webp")
        }

        Rectangle {
            anchors.fill: parent
            visible: root.escolhas.fundo === "cor"
            color: root.escolhas.cor ?? "#0b0c0f"
        }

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

            Image {
                Layout.alignment: Qt.AlignHCenter
                sourceSize: Qt.size(128, 128)
                Layout.preferredWidth: 64
                Layout.preferredHeight: 64
                source: Quickshell.shellPath("assets/marca/simbolo-branco.svg")
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: dataHoje.visible || mensagem.visible ? 0 : 24
                text: Qt.formatDateTime(relogio.date, root.escolhas.h12 === "1" ? "h:mm AP" : "HH:mm")
                color: "#ffffff"
                font.family: "Open Sans"
                font.pixelSize: root.escolhas.relogio === "grande" ? 144 : 96
                font.weight: Font.DemiBold
            }

            Text {
                id: dataHoje

                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: mensagem.visible ? 0 : 24
                visible: root.escolhas.data === "1"
                text: Qt.formatDateTime(relogio.date, Qt.locale().dateFormat(Locale.ShortFormat).replace(/y+/, "yyyy"))
                color: "#ffffff"
                font.family: "Open Sans"
                font.pixelSize: 16
            }

            Text {
                id: mensagem

                Layout.alignment: Qt.AlignHCenter
                Layout.maximumWidth: 600
                Layout.bottomMargin: 24
                visible: text !== ""
                text: root.escolhas.mensagem ?? ""
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                color: "#ffffff"
                font.family: "Open Sans"
                font.pixelSize: 16
            }

            Campo {
                id: nome

                texto: root.usuario
                dica: qsTr("Nome de usuário")
                onDigitado: t => root.usuario = t
                onConfirmado: chave.focar()
                proximo: chave
            }

            Campo {
                id: chave

                texto: root.senha
                dica: root.ocupado ? qsTr("Conferindo…") : qsTr("Senha")
                segredo: true
                onDigitado: t => root.senha = t
                onConfirmado: root.entrar()
                proximo: nome
                Component.onCompleted: focar()
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: root.erro
                color: "#ffd0d0"
                font.family: "Open Sans"
                font.pixelSize: 13
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 24
                spacing: 24

                Repeater {
                    model: [[qsTr("Reiniciar"), ["systemctl", "reboot"]], [qsTr("Desligar"), ["systemctl", "poweroff"]]]

                    Text {
                        required property var modelData

                        text: modelData[0]
                        color: "#ffffff"
                        font.family: "Open Sans"
                        font.pixelSize: 14

                        MouseArea {
                            anchors.fill: parent
                            onClicked: Quickshell.execDetached(parent.modelData[1])
                        }
                    }
                }
            }
        }
    }

    component Campo: Rectangle {
        id: campo

        property alias texto: entrada.text
        property string dica
        property bool segredo: false
        property Item proximo

        signal digitado(string t)
        signal confirmado

        function focar() {
            entrada.forceActiveFocus();
        }

        Layout.alignment: Qt.AlignHCenter
        implicitWidth: 280
        implicitHeight: 40
        radius: 20
        color: "#e616171b"
        border.width: entrada.activeFocus ? 2 : 1
        border.color: entrada.activeFocus ? "#e8e8ea" : "#2a2b31"

        TextInput {
            id: entrada

            anchors.fill: parent
            anchors.margins: 12
            echoMode: campo.segredo ? TextInput.Password : TextInput.Normal
            color: "#f2f3f5"
            font.family: "Open Sans"
            font.pixelSize: 13
            onTextEdited: campo.digitado(text)
            Keys.onTabPressed: campo.proximo?.focar()
            onAccepted: campo.confirmado()

            Text {
                visible: entrada.text === ""
                text: campo.dica
                color: "#a9abb3"
                font: entrada.font
            }
        }
    }
}
