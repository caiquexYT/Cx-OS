// Um componente na barra: só as peças previstas na API 1.0, sempre como texto puro.
import QtQuick
import Quickshell
import qs.cx

Row {
    id: item

    required property string ident
    required property var barra
    readonly property var estado: Componentes.estado[ident] ?? ({})

    spacing: 6

    // Parado: diz qual é e, com um clique, liga de novo.
    Botao {
        visible: !!(item.estado.pausado || item.estado.erro)
        simbolo: item.estado.pausado ? "pause_circle" : "error"
        rotulo: item.estado.nome ?? item.ident
        nome: qsTr("%1 parado: %2. Ligar de novo").arg(rotulo).arg(item.estado.pausado || item.estado.erro || "")
        onClicado: Componentes.religar(item.ident)
    }

    Repeater {
        model: item.estado.vista ?? []

        Loader {
            id: peca

            required property var modelData

            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: ({ texto: comoTexto, simbolo: comoSimbolo, barra: comoBarra, botao: comoBotao, lista: comoLista })[modelData.tipo] ?? null

            Component {
                id: comoTexto

                Text {
                    text: peca.modelData.valor
                    textFormat: Text.PlainText
                    color: Tema.texto
                    font: Tema.fonte
                }
            }

            Component {
                id: comoSimbolo

                Text {
                    text: peca.modelData.nome
                    textFormat: Text.PlainText
                    color: Tema.texto
                    font.family: "Material Symbols Outlined" // o nome vem do componente: só o Material tem todos
                    font.variableAxes: Tema.eixosSimbolos
                    font.pixelSize: 20
                }
            }

            Component {
                id: comoBarra

                Rectangle {
                    implicitWidth: 48
                    implicitHeight: 6
                    radius: 3
                    color: Tema.linhaForte

                    Rectangle {
                        width: parent.width * peca.modelData.valor
                        height: parent.height
                        radius: 3
                        color: Tema.destaqueTexto
                    }
                }
            }

            Component {
                id: comoBotao

                Botao {
                    rotulo: peca.modelData.texto
                    onClicado: Componentes.clicar(item.ident, peca.modelData.id)
                }
            }

            Component {
                id: comoLista

                Botao {
                    id: abreLista

                    simbolo: "list"
                    nome: qsTr("Abrir a lista")
                    ativo: lista.visible
                    onClicado: lista.visible = !lista.visible

                    PopupWindow {
                        id: lista

                        anchor.item: abreLista
                        anchor.edges: Preferencias.barraTopo ? Edges.Bottom : Edges.Top
                        anchor.gravity: Preferencias.barraTopo ? Edges.Bottom : Edges.Top
                        implicitWidth: 280
                        implicitHeight: Math.max(36, itens.implicitHeight + 16)
                        color: Tema.cartao

                        Column {
                            id: itens

                            x: 12
                            y: 8
                            width: parent.width - 24
                            spacing: 6

                            Repeater {
                                model: peca.modelData.itens

                                Text {
                                    required property string modelData

                                    width: itens.width
                                    text: modelData
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    color: Tema.texto
                                    font: Tema.fonte
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
