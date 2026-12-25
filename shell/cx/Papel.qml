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

    Loader {
        anchors.fill: parent
        active: !papel.foto

        sourceComponent: Ondas {
            tela: papel.screen
        }
    }

    Image {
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
