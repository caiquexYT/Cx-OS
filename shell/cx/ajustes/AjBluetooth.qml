import QtQuick
import QtQuick.Controls.Basic
import Quickshell.Bluetooth
import qs.cx

Pagina {
    id: pagina

    readonly property var adaptador: Bluetooth.defaultAdapter

    titulo: qsTr("Bluetooth")

    // Procura aparelhos só enquanto a página está aberta.
    Binding {
        target: pagina.adaptador
        property: "discovering"
        value: true
        when: pagina.adaptador?.enabled ?? false
    }

    Linha {
        nome: qsTr("Bluetooth")
        detalhe: pagina.adaptador ? "" : qsTr("Nenhum adaptador encontrado")

        Switch {
            visible: pagina.adaptador !== null
            checked: pagina.adaptador?.enabled ?? false
            onToggled: pagina.adaptador.enabled = checked
        }
    }

    Repeater {
        model: pagina.adaptador?.enabled ? pagina.adaptador.devices : []

        Linha {
            id: aparelho

            required property var modelData

            visible: modelData.paired || modelData.deviceName !== ""
            nome: modelData.name || modelData.address
            detalhe: modelData.connected ? qsTr("Conectado") : modelData.pairing ? qsTr("Pareando…") : modelData.paired ? qsTr("Pareado") : ""

            Button {
                text: aparelho.modelData.connected ? qsTr("Desconectar") : aparelho.modelData.paired ? qsTr("Conectar") : qsTr("Parear")
                onClicked: {
                    const d = aparelho.modelData;
                    if (d.connected) {
                        d.disconnect();
                    } else if (d.paired) {
                        d.connect();
                    } else {
                        d.trusted = true;
                        d.pair();
                    }
                }
            }

            Button {
                visible: aparelho.modelData.paired
                text: qsTr("Esquecer")
                onClicked: aparelho.modelData.forget()
            }
        }
    }
}
