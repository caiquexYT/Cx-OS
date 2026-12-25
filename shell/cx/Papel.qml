// Papel de parede. Segue o arquivo que `cxos wallpaper` grava.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.cx

PanelWindow {
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: Tema.fundo
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "cxos-papel"

    FileView {
        id: escolha

        path: `${Quickshell.env("HOME")}/.local/state/cxos/wallpaper/path.txt`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }

    Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: width
        source: {
            const caminho = Preferencias.papel || escolha.text().trim();
            return caminho ? "file://" + caminho : Quickshell.shellPath(Tema.escuro ? "assets/wallpaper.webp" : "assets/wallpaper-claro.webp");
        }
    }
}
