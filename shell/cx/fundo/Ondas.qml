// Fundo de ondas com o dia e a hora. Só se mexe com placa de vídeo de verdade e com a área de trabalho
// livre: para com qualquer janela aberta, na bateria, sem ninguém usando e com "reduzir movimento".
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.cx

Item {
    id: fundo

    property var tela
    property bool placa: false
    property real tempo: 0 // uma volta de 24 s
    readonly property bool animar: placa && Preferencias.animarFundo && !Preferencias.reduzirMovimento && !UPower.onBattery && !parado.isIdle && !(Hyprland.monitorFor(tela)?.activeWorkspace?.toplevels.values.length > 0)

    // Sem 3D o processador desenharia cada quadro: aí fica a imagem parada. CXOS_ANIMAR é para testes.
    Process {
        running: true
        command: ["sh", "-c", "[ -n \"$CXOS_ANIMAR\" ] && exit 0; for d in /sys/class/drm/card*/device/driver; do case $(basename \"$(readlink -f \"$d\")\") in i915|xe|amdgpu|radeon|nouveau|nvidia) exit 0;; esac; done; exit 1"]
        onExited: codigo => fundo.placa = codigo === 0
    }

    IdleMonitor {
        id: parado

        timeout: 120
        respectInhibitors: false
    }

    Timer {
        interval: 50 // 20 quadros por segundo bastam para um movimento lento
        running: fundo.animar
        repeat: true
        onTriggered: fundo.tempo = (fundo.tempo + interval / 24000) % 1
    }

    Image {
        anchors.fill: parent
        visible: !fundo.placa
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: width
        source: visible ? "file://" + Quickshell.shellPath("assets/ondas.webp") : ""
    }

    // Desenhado na metade da resolução: as ondas são suaves e o custo cai para um quarto.
    Item {
        anchors.fill: parent
        visible: fundo.placa
        layer.enabled: true
        layer.smooth: true
        layer.textureSize: Qt.size(Math.ceil(width / 2), Math.ceil(height / 2))

        ShaderEffect {
            anchors.fill: parent

            property real tempo: fundo.tempo
            property real proporcao: width / Math.max(1, height)

            fragmentShader: fundo.placa ? "file://" + Quickshell.shellPath("cx/fundo/ondas.frag.qsb") : ""
        }
    }

    RelogioGrande {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.37
        referencia: parent.height
    }
}
