// Fundo de ondas. Só se mexe com placa de vídeo de verdade e com a área de trabalho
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

    // Sem 3D o processador desenharia cada quadro: aí as ondas ficam paradas. CXOS_ANIMAR é para testes.
    Process {
        running: true
        command: ["/usr/lib/cxos/tem-placa"]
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

    OndasDesenho {
        anchors.fill: parent
        tempo: fundo.tempo
    }
}
