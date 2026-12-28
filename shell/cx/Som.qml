pragma Singleton

// Sons do sistema (1.1). Vêm desligados (conjunto "nenhum"); cada momento tem a sua chave. Os arquivos
// são gerados por design/sons.py. Nada fica rodando: cada som é um pw-play curto.
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.cx

Singleton {
    id: root

    function arquivo(conjunto, evento) {
        return Quickshell.shellPath(`assets/sons/${conjunto}-${evento}.wav`);
    }

    // evento: "entrada", "avisos", "captura", "volume" ou "erro".
    function caminho(evento) {
        const c = Preferencias.somConjunto;
        return c !== "nenhum" && Preferencias[`som${evento[0].toUpperCase()}${evento.slice(1)}`] ? arquivo(c, evento) : "";
    }

    function tocar(evento) {
        const f = caminho(evento);
        if (f)
            Quickshell.execDetached(["pw-play", f]);
    }

    // Só na primeira vez que a interface abre nesta sessão: reabrir a barra não toca de novo.
    // Antes de os ajustes carregarem o conjunto ainda é "nenhum", e a marca gastaria a vez sem tocar.
    function entrada() {
        if (!Preferencias.pronto)
            return;
        Quickshell.execDetached(["sh", "-c", 'm="$XDG_RUNTIME_DIR/cxos-entrou"; [ -e "$m" ] && exit; : >"$m"; [ -n "$0" ] && sleep 2 && exec pw-play "$0"', caminho("entrada")]);
    }

    Connections {
        target: Preferencias

        function onProntoChanged() {
            root.entrada();
        }
    }

    // Um toque quando o volume muda, depois de parar de mexer. Os primeiros segundos não contam: é o
    // PipeWire entregando o volume atual.
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    Connections {
        target: Pipewire.defaultAudioSink?.audio ?? null

        function onVolumeChanged() {
            if (pronto.running)
                return;
            volume.restart();
        }
    }

    Timer {
        id: pronto

        interval: 3000
        running: true
    }

    Timer {
        id: volume

        interval: 150
        onTriggered: root.tocar("volume")
    }
}
