//@ pragma DefaultEnv QS_NO_RELOAD_POPUP=1
//@ pragma IconTheme Papirus

// Tela de entrada (greetd): nome e senha, e a área de trabalho começa. Roda como o usuário do
// greetd, por isso não usa as preferências de ninguém.
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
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
        color: "#1f3b6e"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Image {
            id: papel

            anchors.fill: parent
            visible: GraphicsInfo.api === GraphicsInfo.Software
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: width
            source: Quickshell.shellPath("assets/wallpaper.webp")
        }

        MultiEffect {
            anchors.fill: papel
            visible: !papel.visible
            source: papel
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1
            blurMax: 48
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

            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 24
                text: Qt.formatDateTime(relogio.date, "HH:mm")
                color: "#ffffff"
                font.family: "Inter"
                font.pixelSize: 96
                font.weight: Font.DemiBold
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
                font.family: "Inter"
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
                        font.family: "Inter"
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
        color: "#f2ffffff"
        border.width: entrada.activeFocus ? 2 : 0
        border.color: "#2f6bd8"

        TextInput {
            id: entrada

            anchors.fill: parent
            anchors.margins: 12
            echoMode: campo.segredo ? TextInput.Password : TextInput.Normal
            color: "#1d1f23"
            font.family: "Inter"
            font.pixelSize: 13
            onTextEdited: campo.digitado(text)
            Keys.onTabPressed: campo.proximo?.focar()
            onAccepted: campo.confirmado()

            Text {
                visible: entrada.text === ""
                text: campo.dica
                color: "#5d626b"
                font: entrada.font
            }
        }
    }
}
