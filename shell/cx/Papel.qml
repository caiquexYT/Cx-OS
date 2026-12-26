// Papel de parede. Segue o arquivo que `cxos wallpaper` grava.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.cx
import qs.cx.fundo

PanelWindow {
    id: papel

    required property var menuRelogio
    required property var menu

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
    // Depois de um clique na área de trabalho, digitar abre o menu já pesquisando (e as notas aceitam texto).
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    Item {
        focus: true
        Keys.onPressed: evento => {
            if (evento.text.trim() === "" || (evento.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)))
                return;
            papel.menu.digitar(evento.text);
            evento.accepted = true;
        }
    }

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

    // Dia, data e hora: item próprio da área de trabalho, sobre qualquer papel de parede. Arrasta com o
    // botão esquerdo (se destravado); o direito abre as opções.
    Item {
        id: widget

        visible: Preferencias.mostrarDiaHora
        width: relogio.width
        height: relogio.height

        Binding {
            target: widget
            property: "x"
            value: papel.width * Preferencias.relogioX - widget.width / 2
            when: !arraste.drag.active
            restoreMode: Binding.RestoreNone
        }

        Binding {
            target: widget
            property: "y"
            value: papel.height * Preferencias.relogioY
            when: !arraste.drag.active
            restoreMode: Binding.RestoreNone
        }

        RelogioGrande {
            id: relogio

            referencia: papel.height
            sobreFoto: !!papel.foto
        }

        MouseArea {
            id: arraste

            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Preferencias.relogioTravado ? Qt.ArrowCursor : Qt.SizeAllCursor
            drag.target: !Preferencias.relogioTravado && pressedButtons === Qt.LeftButton ? widget : null
            drag.minimumX: 0
            drag.maximumX: papel.width - widget.width
            drag.minimumY: 0
            drag.maximumY: papel.height - widget.height
            onReleased: event => {
                if (event.button === Qt.LeftButton && !Preferencias.relogioTravado) {
                    Preferencias.relogioX = (widget.x + widget.width / 2) / papel.width;
                    Preferencias.relogioY = widget.y / papel.height;
                }
            }
            onClicked: event => {
                if (event.button === Qt.RightButton)
                    papel.menuRelogio.abrir(papel.screen, widget.x, widget.x + widget.width, widget.y);
            }
        }
    }

    Loader {
        active: Preferencias.mostrarUso
        sourceComponent: UsoPc {
            area: papel.contentItem
        }
    }

    Loader {
        active: Preferencias.mostrarNotas
        sourceComponent: Notas {
            area: papel.contentItem
        }
    }
}
