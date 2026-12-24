// Barra mínima, só para medir o piso de memória de um shell próprio em Quickshell.
// Tem o que uma barra de tarefas precisa: janelas abertas, bandeja, som, relógio e a lista de apps.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Wayland

ShellRoot {
    property int apps: DesktopEntries.applications.values.length

    LazyLoader {
        active: Quickshell.env("CX_PAPEL") !== "0"

        PanelWindow {
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Background

            Image {
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                source: "file:///etc/xdg/quickshell/cxos/assets/wallpaper.webp"
                sourceSize.width: 1920
            }
        }
    }

    PanelWindow {
        anchors { bottom: true; left: true; right: true }
        implicitHeight: 40
        color: "#1c1b19"

        SystemClock {
            id: relogio
            precision: SystemClock.Minutes
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 12

            Text { text: "Cx"; color: "#ece8e1"; font.pixelSize: 16 }
            Repeater {
                model: Hyprland.toplevels
                delegate: Text { required property var modelData; text: modelData.title; color: "#ece8e1" }
            }
            Item { Layout.fillWidth: true }
            Repeater {
                model: SystemTray.items
                delegate: Image { required property var modelData; source: modelData.icon; sourceSize: Qt.size(18, 18) }
            }
            Text { text: Pipewire.defaultAudioSink ? "Som" : "Sem som"; color: "#ece8e1" }
            Text { text: Qt.formatDateTime(relogio.date, "hh:mm"); color: "#ece8e1" }
        }
    }
}
