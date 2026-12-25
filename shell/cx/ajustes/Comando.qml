// Roda um comando e guarda o que ele respondeu.
import QtQuick
import Quickshell.Io

Process {
    id: comando

    property string texto

    signal pronto

    function repetir() {
        running = false;
        running = true;
    }

    running: true
    stdout: StdioCollector {
        onStreamFinished: {
            comando.texto = text.trim();
            comando.pronto();
        }
    }
}
