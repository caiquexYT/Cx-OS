// Mouse parado num ícone da barra: miniaturas das janelas do app (uma foto, sem vídeo ao vivo).
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.cx

PopupWindow {
    id: miniaturas

    property var grupo: null
    property Item alvo: null
    readonly property bool sobre: ponteiro.hovered

    function mostrar(g, item) {
        anchor.item = item;
        alvo = item;
        grupo = g;
        visible = true;
    }

    function esconder() {
        visible = false;
        grupo = null;
    }

    anchor.edges: Preferencias.barraTopo ? Edges.Bottom : Edges.Top
    anchor.gravity: Preferencias.barraTopo ? Edges.Bottom : Edges.Top
    implicitWidth: Math.max(1, linha.implicitWidth + 16)
    implicitHeight: 176
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        anchors.bottomMargin: 8
        radius: Tema.raioJanela
        color: Tema.cartao
        border.color: Tema.linha

        HoverHandler {
            id: ponteiro
        }

        Row {
            id: linha

            x: 8
            y: 8
            spacing: 8

            Repeater {
                model: miniaturas.grupo?.janelas ?? []

                Rectangle {
                    id: cartao

                    required property var modelData

                    width: 200
                    height: 152
                    radius: Tema.raio
                    color: toque.containsMouse ? Tema.fundoAlto : "transparent"

                    Text {
                        x: 8
                        y: 4
                        width: parent.width - 16
                        elide: Text.ElideRight
                        text: cartao.modelData?.title ?? ""
                        textFormat: Text.PlainText
                        color: Tema.texto
                        font: Tema.fonte
                    }

                    Item {
                        x: 8
                        y: 28
                        width: 184
                        height: 116

                        ScreencopyView {
                            id: foto

                            anchors.centerIn: parent
                            captureSource: miniaturas.visible ? (cartao.modelData?.wayland ?? null) : null
                            constraintSize: Qt.size(parent.width, parent.height)
                            live: false
                        }

                        // Sem placa de vídeo não há foto da janela: fica o ícone do programa.
                        IconImage {
                            anchors.centerIn: parent
                            visible: !foto.hasContent && !Janelas.minimizada(cartao.modelData)
                            implicitSize: 48
                            source: Quickshell.iconPath(DesktopEntries.heuristicLookup(cartao.modelData?.wayland?.appId ?? "")?.icon ?? "", "application-x-executable")
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !foto.hasContent
                            text: Janelas.minimizada(cartao.modelData) ? qsTr("Minimizada") : ""
                            color: Tema.textoFraco
                            font: Tema.fonte
                        }
                    }

                    MouseArea {
                        id: toque

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            const t = cartao.modelData;
                            miniaturas.esconder();
                            if (Janelas.minimizada(t))
                                Janelas.restaurar(t);
                            else
                                Janelas.focar(t);
                        }
                    }
                }
            }
        }
    }
}
