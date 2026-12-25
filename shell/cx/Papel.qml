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

    // Cor média do papel, para o material "tingido": calculada uma vez por troca de papel.
    Canvas {
        id: amostra

        readonly property string alvo: imagem.source

        width: 16
        height: 16
        visible: Preferencias.material === "tingido"

        function pedir() {
            if (visible && alvo !== "")
                loadImage(alvo);
        }

        onAlvoChanged: pedir()
        onVisibleChanged: pedir()
        onAvailableChanged: pedir()
        onImageLoaded: requestPaint()
        onPaint: {
            if (!isImageLoaded(alvo))
                return;
            const c = getContext("2d");
            c.drawImage(alvo, 0, 0, 16, 16);
            const d = c.getImageData(0, 0, 16, 16).data;
            let r = 0, g = 0, b = 0;
            for (let i = 0; i < d.length; i += 4) {
                r += d[i];
                g += d[i + 1];
                b += d[i + 2];
            }
            Preferencias.corPapel = Qt.rgba(r / 65280, g / 65280, b / 65280, 1);
        }
    }

    Image {
        id: imagem

        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: width
        source: {
            const caminho = Preferencias.papel || escolha.text().trim();
            return caminho ? "file://" + caminho : Quickshell.shellPath("assets/wallpaper.webp");
        }
    }
}
