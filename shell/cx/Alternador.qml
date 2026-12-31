// Alt+Tab (soltar o Alt escolhe) e visão geral (Super+Tab: janelas de todas as áreas), com prévia.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.cx

LazyLoader {
    id: alternador

    property bool geral: false
    property int indice: 0
    property var janelas: []
    property point ponteiro: Qt.point(-1, -1) // última posição vista; só um movimento de verdade escolhe

    function abrir(modoGeral) {
        const lista = Janelas.recentes();
        if (!lista.length)
            return false;
        geral = modoGeral;
        janelas = modoGeral ? lista.slice().sort((a, b) => (a.workspace?.id ?? 0) - (b.workspace?.id ?? 0)) : lista;
        indice = modoGeral ? janelas.indexOf(lista[0]) : 0;
        ponteiro = Qt.point(-1, -1);
        active = true;
        return true;
    }

    function avancar(passo) {
        if (!active && !abrir(false))
            return;
        indice = (indice + passo + janelas.length) % janelas.length;
    }

    function soltouAlt() {
        console.warn("DIAG soltouAlt", active, geral, indice);
        if (active && !geral)
            escolher(janelas[indice]);
    }

    function visaoGeral() {
        if (active)
            active = false;
        else
            abrir(true);
    }

    function escolher(t) {
        active = false;
        if (!t)
            return;
        focarDepois.janela = t;
        focarDepois.restart();
    }

    // Só depois de o alternador sair da tela: enquanto ele segura o teclado, o Hyprland o devolveria à
    // janela de antes em vez da escolhida.
    property Timer focarDepois: Timer {
        property var janela

        interval: 60
        onTriggered: Janelas.minimizada(janela) ? Janelas.restaurar(janela) : Janelas.focar(janela)
    }

    PanelWindow {
        id: painel

        implicitWidth: grade.implicitWidth + 24
        implicitHeight: grade.implicitHeight + 24
        color: Tema.fundo
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "cxos-alternador"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        HyprlandFocusGrab {
            windows: [painel]
            active: alternador.geral
            onCleared: alternador.active = false
        }

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.color: Tema.linha
            border.width: 1
        }

        GridLayout {
            id: grade

            anchors.centerIn: parent
            columns: Math.min(alternador.janelas.length, 5)
            columnSpacing: 8
            rowSpacing: 8
            focus: true
            Component.onCompleted: forceActiveFocus()

            // Quem levanta o Alt antes do Tab: o atalho do Hyprland não dispara, mas as teclas chegam aqui.
            Keys.onReleased: event => {
                console.warn("DIAG tecla", event.key, event.modifiers);
                if (event.key === Qt.Key_Alt || ((event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) && !(event.modifiers & Qt.AltModifier)))
                    alternador.soltouAlt();
            }
            Keys.onEscapePressed: alternador.active = false
            Keys.onLeftPressed: alternador.avancar(-1)
            Keys.onRightPressed: alternador.avancar(1)
            Keys.onReturnPressed: alternador.escolher(alternador.janelas[alternador.indice])

            Repeater {
                model: alternador.janelas

                Rectangle {
                    id: cartao

                    required property var modelData
                    required property int index
                    readonly property var app: DesktopEntries.heuristicLookup(modelData?.wayland?.appId ?? "")

                    implicitWidth: 260
                    implicitHeight: 200
                    radius: Tema.raio
                    color: index === alternador.indice ? Tema.fundoAlto : "transparent"
                    border.color: index === alternador.indice ? Tema.destaque : "transparent"
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 4

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            ScreencopyView {
                                id: previa

                                anchors.centerIn: parent
                                captureSource: cartao.modelData?.wayland ?? null
                                constraintSize: Qt.size(parent.width, parent.height)
                            }

                            IconImage {
                                anchors.centerIn: parent
                                visible: !previa.hasContent
                                implicitSize: 48
                                source: Quickshell.iconPath(cartao.app?.icon ?? "", "application-x-executable")
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: cartao.modelData?.title ?? ""
                            elide: Text.ElideRight
                            color: Tema.texto
                            font: Tema.fonte
                        }

                        Text {
                            visible: alternador.geral
                            text: Janelas.minimizada(cartao.modelData) ? qsTr("Minimizada") : qsTr("Área %1").arg(cartao.modelData?.workspace?.name ?? "")
                            color: Tema.textoFraco
                            font.family: Tema.fonte.family
                            font.pixelSize: 11
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        // Só muda a escolha se o ponteiro se mexer: a janela surgir ou se redesenhar embaixo dele
                        // também gera "posição mudou", e o Alt solto escolheria o cartão sob o ponteiro.
                        onPositionChanged: mouse => {
                            const p = mapToItem(null, mouse.x, mouse.y);
                            if (alternador.ponteiro.x >= 0 && (p.x !== alternador.ponteiro.x || p.y !== alternador.ponteiro.y))
                                alternador.indice = cartao.index;
                            alternador.ponteiro = p;
                        }
                        onClicked: alternador.escolher(cartao.modelData)
                    }
                }
            }
        }
    }
}
