// Botão direito num ícone da barra: as janelas do app e as ações (nova janela, fixar, fechar).
import QtQuick
import Quickshell
import qs.cx

PopupWindow {
    id: menu

    property var grupo: null
    // Pelo teclado, as teclas ficam com a barra (um popup não as recebe): ela anda por aqui com andar e acionar.
    property bool peloTeclado: false

    component Opcao: Rectangle {
        id: opcao

        property string texto
        property string simbolo
        signal clicado
        readonly property bool marcada: parent?.marcada === opcao

        width: parent?.width ?? 0
        height: 32
        radius: Tema.raio
        color: area.containsMouse || marcada ? Tema.fundoAlto : "transparent"
        border.width: marcada ? 2 : 0
        border.color: Tema.foco
        Accessible.role: Accessible.MenuItem
        Accessible.name: texto
        Accessible.onPressAction: clicado()

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: opcao.simbolo
            color: Tema.textoFraco
            font.family: Tema.simbolos
            font.variableAxes: Tema.eixosSimbolos
            font.pixelSize: 16
        }

        Text {
            x: 32
            width: parent.width - 40
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: opcao.texto
            textFormat: Text.PlainText
            color: Tema.texto
            font: Tema.fonte
        }

        MouseArea {
            id: area

            anchors.fill: parent
            hoverEnabled: true
            onClicked: opcao.clicado()
        }
    }

    function abrir(g, item, teclado) {
        anchor.item = item;
        grupo = g;
        peloTeclado = teclado ?? false;
        coluna.marcada = null;
        visible = true;
        if (peloTeclado)
            Qt.callLater(() => andar(1));
    }

    function andar(passo) {
        const l = Array.from(coluna.children).filter(o => o.texto !== undefined && o.visible);
        const i = l.indexOf(coluna.marcada);
        coluna.marcada = l[i < 0 ? 0 : (i + passo + l.length) % l.length] ?? null;
    }

    function acionar() {
        coluna.marcada?.clicado();
    }

    anchor.edges: Preferencias.barraTopo ? Edges.Bottom : Edges.Top
    anchor.gravity: Preferencias.barraTopo ? Edges.Bottom : Edges.Top
    grabFocus: !peloTeclado
    implicitWidth: 280
    implicitHeight: coluna.implicitHeight + 20
    color: "transparent"
    onVisibleChanged: {
        if (!visible)
            grupo = null;
    }

    Rectangle {
        anchors.fill: parent
        anchors.bottomMargin: 8
        radius: Tema.raioJanela
        color: Tema.cartao
        border.color: Tema.linha

        Column {
            id: coluna

            property Item marcada: null

            x: 6
            y: 6
            width: parent.width - 12

            Repeater {
                model: menu.grupo?.janelas ?? []

                Opcao {
                    required property var modelData

                    simbolo: "select_window"
                    texto: modelData.title
                    onClicado: {
                        menu.visible = false;
                        if (Janelas.minimizada(modelData))
                            Janelas.restaurar(modelData);
                        else
                            Janelas.focar(modelData);
                    }
                }
            }

            Rectangle {
                visible: (menu.grupo?.janelas.length ?? 0) > 0
                width: parent.width
                height: 1
                color: Tema.linha
            }

            Opcao {
                visible: !!menu.grupo?.app
                simbolo: "open_in_new"
                texto: qsTr("Nova janela")
                onClicado: {
                    Janelas.abrirApp(menu.grupo.app);
                    menu.visible = false;
                }
            }

            Opcao {
                readonly property bool fixado: menu.grupo?.app ? Preferencias.fixado(menu.grupo.app.id) : false

                visible: !!menu.grupo?.app
                simbolo: "keep"
                texto: fixado ? qsTr("Desafixar da barra") : qsTr("Fixar na barra")
                onClicado: {
                    Preferencias.fixar(menu.grupo.app.id, !fixado);
                    menu.visible = false;
                }
            }

            Opcao {
                visible: (menu.grupo?.janelas.length ?? 0) > 0
                simbolo: "close"
                texto: (menu.grupo?.janelas.length ?? 0) > 1 ? qsTr("Fechar todas as janelas") : qsTr("Fechar janela")
                onClicado: {
                    Janelas.acordar();
                    menu.grupo.janelas.forEach(t => t.wayland?.close());
                    menu.visible = false;
                }
            }
        }
    }
}
