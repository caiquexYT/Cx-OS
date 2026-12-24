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

    function abrir(modoGeral) {
        const lista = Janelas.recentes();
        if (!lista.length)
            return false;
        geral = modoGeral;
        janelas = modoGeral ? lista.slice().sort((a, b) => (a.workspace?.id ?? 0) - (b.workspace?.id ?? 0)) : lista;
        indice = modoGeral ? janelas.indexOf(lista[0]) : 0;
        active = true;
        return true;
    }

    function avancar(passo) {
        if (!active && !abrir(false))
            return;
        indice = (indice + passo + janelas.length) % janelas.length;
    }

    function soltouAlt() {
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
        if (Janelas.minimizada(t))
            Janelas.restaurar(t);
        else
            Janelas.focar(t);
    }

    PanelWindow {
        id: painel

        implicitWidth: grade.implicitWidth + 24
        implicitHeight: grade.implicitHeight + 24
        color: Tema.fundo
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "cxos-alternador"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: alternador.geral ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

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
                        // Só muda a escolha se o ponteiro se mexer, não por a janela surgir embaixo dele.
                        onPositionChanged: alternador.indice = cartao.index
                        onClicked: alternador.escolher(cartao.modelData)
                    }
                }
            }
        }
    }
}
