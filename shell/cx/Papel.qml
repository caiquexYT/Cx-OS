// Papel de parede. Segue o arquivo que `cxos wallpaper` grava.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.cx
import qs.cx.fundo

PanelWindow {
    id: papel

    // Vazio = o fundo de ondas do Cx OS.
    readonly property string foto: Preferencias.papel || escolha.text().trim()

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

    Loader {
        anchors.fill: parent
        active: !papel.foto

        sourceComponent: Ondas {
            tela: papel.screen
        }
    }

    Image {
        id: imagem

        anchors.fill: parent
        visible: !!papel.foto
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: width
        source: papel.foto ? "file://" + papel.foto : ""
    }

    // Dia, data e hora: item próprio da área de trabalho, sobre qualquer papel de parede. Desliga nos Ajustes.
    RelogioGrande {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.37
        visible: Preferencias.mostrarDiaHora
        referencia: papel.height
        sobreFoto: !!papel.foto
    }
}
