// Barra de tarefas, embaixo: menu, apps fixados, janelas abertas, bandeja, som, relógio e
// "mostrar a área de trabalho" no canto.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import qs.cx

PanelWindow {
    id: barra

    required property var menu
    required property var ajustes
    readonly property var bateria: UPower.displayDevice
    readonly property var ligada: Networking.devices.values.find(d => d.connected) ?? null
    readonly property var fixados: ["org.gnome.Nautilus", "firefox", "org.gnome.TextEditor", "foot"]
    readonly property var som: Pipewire.defaultAudioSink?.audio ?? null

    anchors {
        left: true
        right: true
        bottom: true
    }
    implicitHeight: 44
    color: Tema.fundo
    WlrLayershell.namespace: "cxos-barra"

    SystemClock {
        id: relogio

        precision: SystemClock.Minutes
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Tema.linha
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        spacing: 4

        Botao {
            rotulo: "Cx"
            onClicado: barra.menu.alternar()
        }

        Repeater {
            model: barra.fixados

            Botao {
                required property string modelData
                // A lista de apps chega depois da barra; ler o tamanho dela refaz a busca quando chegar.
                readonly property var app: DesktopEntries.applications.values.length ? DesktopEntries.heuristicLookup(modelData) : null

                visible: app !== null
                icone: Quickshell.iconPath(app?.icon ?? "", "application-x-executable")
                onClicado: app.execute()
            }
        }

        Rectangle {
            implicitWidth: 1
            implicitHeight: 20
            color: Tema.linha
        }

        Repeater {
            model: Hyprland.toplevels

            Botao {
                required property var modelData
                readonly property var app: DesktopEntries.heuristicLookup(modelData.wayland?.appId ?? "")

                visible: Janelas.minimizada(modelData) || modelData.workspace === Hyprland.focusedWorkspace
                icone: Quickshell.iconPath(app?.icon ?? "", "application-x-executable")
                rotulo: modelData.title
                ativo: modelData.activated
                apagado: Janelas.minimizada(modelData)
                onClicado: Janelas.clicar(modelData)
                onMeio: modelData.wayland?.close()
            }
        }

        Item {
            Layout.fillWidth: true
        }

        Repeater {
            model: SystemTray.items

            Botao {
                required property var modelData

                icone: modelData.icon
                onClicado: modelData.activate()
            }
        }

        Botao {
            simbolo: !barra.ligada ? "wifi_off" : barra.ligada.type === DeviceType.Wifi ? "wifi" : "lan"
            onClicado: barra.ajustes.abrir("rede")
        }

        // Clique abre o som; o botão do meio silencia.
        Botao {
            visible: barra.som !== null
            simbolo: barra.som?.muted ? "volume_off" : "volume_up"
            onClicado: barra.ajustes.abrir("som")
            onMeio: barra.som.muted = !barra.som.muted
        }

        Botao {
            visible: barra.bateria?.isLaptopBattery ?? false
            simbolo: "battery_full"
            rotulo: `${Math.round((barra.bateria?.percentage ?? 0) * 100)}%`
            onClicado: barra.ajustes.abrir("energia")
        }

        Column {
            Layout.rightMargin: 4

            Text {
                anchors.right: parent.right
                text: Qt.formatDateTime(relogio.date, "HH:mm")
                color: Tema.texto
                font: Tema.fonte
            }

            Text {
                anchors.right: parent.right
                text: Qt.formatDateTime(relogio.date, "dd/MM/yyyy")
                color: Tema.textoFraco
                font.family: Tema.fonte.family
                font.pixelSize: 11
            }
        }

        Rectangle {
            Layout.fillHeight: true
            implicitWidth: 10
            color: canto.containsMouse ? Tema.linha : "transparent"

            MouseArea {
                id: canto

                anchors.fill: parent
                hoverEnabled: true
                onClicked: Janelas.mostrarAreaDeTrabalho()
            }
        }
    }
}
