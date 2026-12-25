import QtQuick
import QtQuick.Controls.Basic
import Quickshell.Networking
import qs.cx

Pagina {
    id: pagina

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var cabos: Networking.devices.values.filter(d => d.type === DeviceType.Wired)
    readonly property var redes: wifi ? wifi.networks.values.slice().sort((a, b) => b.connected - a.connected || b.known - a.known || b.signalStrength - a.signalStrength) : []

    titulo: qsTr("Rede")

    // Procura redes só enquanto a página está aberta.
    Binding {
        target: pagina.wifi
        property: "scannerEnabled"
        value: true
        when: pagina.wifi !== null
    }

    Repeater {
        model: pagina.cabos

        Linha {
            required property var modelData

            nome: qsTr("Cabo de rede")
            detalhe: modelData.connected ? qsTr("Conectado") : qsTr("Desconectado")
        }
    }

    Linha {
        nome: qsTr("Wi-Fi")
        detalhe: pagina.wifi ? "" : qsTr("Nenhuma placa de Wi-Fi encontrada")

        Switch {
            visible: pagina.wifi !== null
            checked: Networking.wifiEnabled
            onToggled: Networking.wifiEnabled = checked
        }
    }

    Repeater {
        model: pagina.redes

        Linha {
            id: rede

            required property var modelData
            property bool pedindo: false
            property string falha

            nome: modelData.name
            alerta: falha !== ""
            detalhe: falha || (modelData.connected ? qsTr("Conectada") : modelData.stateChanging ? qsTr("Conectando…") : `${modelData.security === WifiSecurityType.Open ? qsTr("Aberta") : qsTr("Com senha")} · ${qsTr("sinal")} ${Math.round(modelData.signalStrength * 100)}%`)

            Connections {
                target: rede.modelData

                function onConnectionFailed(motivo) {
                    rede.falha = qsTr("Não foi possível conectar. Confira a senha.");
                    rede.pedindo = true;
                }
            }

            TextField {
                id: senha

                visible: rede.pedindo
                implicitWidth: 200
                echoMode: TextInput.Password
                placeholderText: qsTr("Senha da rede")
                onVisibleChanged: {
                    if (visible)
                        forceActiveFocus();
                }
                onAccepted: {
                    rede.falha = "";
                    rede.pedindo = false;
                    rede.modelData.connectWithPsk(text);
                }
            }

            Button {
                text: rede.modelData.connected ? qsTr("Desconectar") : qsTr("Conectar")
                onClicked: {
                    const n = rede.modelData;
                    if (n.connected)
                        n.disconnect();
                    else if (rede.pedindo)
                        senha.accepted();
                    else if (n.known || n.security === WifiSecurityType.Open)
                        n.connect();
                    else
                        rede.pedindo = true;
                }
            }

            Button {
                visible: rede.modelData.known
                text: qsTr("Esquecer")
                onClicked: rede.modelData.forget()
            }
        }
    }
}
