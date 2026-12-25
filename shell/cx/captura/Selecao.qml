// Tela de escolha (Super+Shift+S, Super+Shift+R e Super+Shift+T): a foto parada de cada monitor,
// escurecida, com a barra de modos. Retângulo (com ajuste), forma livre, janela e tela inteira.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.cx

Scope {
    id: raiz

    required property var controle // finalidade, modo, pasta das fotos

    readonly property var modos: controle.finalidade === "texto" ? ["retangulo"] : controle.finalidade === "video" ? ["retangulo", "janela", "tela"] : ["retangulo", "livre", "janela", "tela"]
    readonly property var dadosModos: ({
            retangulo: ["crop_free", qsTr("Retângulo (R)")],
            livre: ["gesture", qsTr("Forma livre (L)")],
            janela: ["select_window", qsTr("Janela (J)")],
            tela: ["fullscreen", qsTr("Tela inteira (T)")]
        })

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: janela

            required property ShellScreen modelData
            readonly property bool focada: (Hyprland.focusedMonitor?.name ?? modelData.name) === modelData.name
            readonly property real escala: foto.implicitWidth > 0 && width > 0 ? foto.implicitWidth / width : 1
            property rect sel: Qt.rect(0, 0, 0, 0)
            property var pontos: [] // forma livre
            property rect sobJanela: Qt.rect(0, 0, 0, 0)
            readonly property bool temSel: sel.width > 4 && sel.height > 4
            readonly property rect marcado: raiz.controle.modo === "janela" && !temSel ? sobJanela : raiz.controle.modo === "tela" ? (toque.containsMouse ? Qt.rect(0, 0, width, height) : Qt.rect(0, 0, 0, 0)) : sel

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "black"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "cxos-selecao"
            WlrLayershell.keyboardFocus: focada ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            // Janelas visíveis neste monitor, a da frente primeiro, com a barra de título.
            function janelas() {
                const area = Hyprland.monitorFor(modelData)?.activeWorkspace?.id;
                return Hyprland.toplevels.values.map(t => t.lastIpcObject).filter(o => o?.at && o.size && o.mapped !== false && !o.hidden && o.workspace?.id === area).sort((a, b) => a.focusHistoryID - b.focusHistoryID).map(o => {
                    const t = o.fullscreen ? 0 : Preferencias.tituloPixels;
                    const x = Math.max(0, o.at[0] - modelData.x), y = Math.max(0, o.at[1] - modelData.y - t);
                    return Qt.rect(x, y, Math.min(width - x, o.at[0] - modelData.x + o.size[0] - x), Math.min(height - y, o.at[1] - modelData.y + o.size[1] - y));
                });
            }

            function limpar() {
                sel = Qt.rect(0, 0, 0, 0);
                pontos = [];
                traco.requestPaint();
            }

            function confirmar() {
                const m = raiz.controle.modo;
                if (m === "tela") {
                    raiz.controle.concluir(modelData, Qt.rect(0, 0, width, height), escala, true, "");
                } else if (m === "livre" && temSel) {
                    mascara.salvarEContinuar();
                } else if (temSel) {
                    raiz.controle.concluir(modelData, sel, escala, false, "");
                }
            }

            Component.onCompleted: Hyprland.refreshToplevels()

            Connections {
                target: raiz.controle

                function onModoChanged() {
                    janela.limpar();
                }
            }

            Item {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: raiz.controle.fechar()
                Keys.onReturnPressed: janela.confirmar()
                Keys.onEnterPressed: janela.confirmar()
                Keys.onPressed: evento => {
                    const m = evento.key === Qt.Key_R ? "retangulo" : evento.key === Qt.Key_L ? "livre" : evento.key === Qt.Key_J ? "janela" : evento.key === Qt.Key_T ? "tela" : "";
                    if (raiz.modos.includes(m)) {
                        raiz.controle.modo = m;
                        evento.accepted = true;
                    }
                }

                // A máscara da forma livre (branco dentro do traço): fica atrás da foto, só para gravar em arquivo.
                Canvas {
                    id: mascara

                    property bool salvando: false

                    width: Math.max(1, Math.round(janela.sel.width))
                    height: Math.max(1, Math.round(janela.sel.height))

                    function salvarEContinuar() {
                        salvando = true;
                        requestPaint();
                    }

                    onPaint: {
                        const c = getContext("2d");
                        c.fillStyle = "black";
                        c.fillRect(0, 0, width, height);
                        c.fillStyle = "white";
                        c.beginPath();
                        janela.pontos.forEach((p, i) => i ? c.lineTo(p.x - janela.sel.x, p.y - janela.sel.y) : c.moveTo(p.x - janela.sel.x, p.y - janela.sel.y));
                        c.closePath();
                        c.fill();
                    }
                    onPainted: {
                        if (!salvando)
                            return;
                        salvando = false;
                        const arquivo = `${raiz.controle.quadros}/mascara.png`;
                        if (save(arquivo))
                            raiz.controle.concluir(janela.modelData, janela.sel, janela.escala, false, arquivo);
                    }
                }

                Image {
                    id: foto

                    anchors.fill: parent
                    source: `file://${raiz.controle.quadros}/${janela.modelData.name}.png`
                    cache: false
                }

                // Escuro em volta do que está marcado.
                component Sombra: Rectangle {
                    color: "#80000000"
                }
                Item {
                    anchors.fill: parent
                    visible: raiz.controle.modo !== "livre"

                    Sombra {
                        width: parent.width
                        height: janela.marcado.width > 0 ? janela.marcado.y : parent.height
                    }
                    Sombra {
                        y: janela.marcado.y + janela.marcado.height
                        width: parent.width
                        height: janela.marcado.width > 0 ? parent.height - y : 0
                    }
                    Sombra {
                        y: janela.marcado.y
                        width: janela.marcado.width > 0 ? janela.marcado.x : 0
                        height: janela.marcado.height
                    }
                    Sombra {
                        x: janela.marcado.x + janela.marcado.width
                        y: janela.marcado.y
                        width: janela.marcado.width > 0 ? parent.width - x : 0
                        height: janela.marcado.height
                    }
                    Rectangle {
                        x: janela.marcado.x - 1
                        y: janela.marcado.y - 1
                        width: janela.marcado.width + 2
                        height: janela.marcado.height + 2
                        visible: janela.marcado.width > 0
                        color: "transparent"
                        border.width: 1
                        border.color: "white"
                    }
                }

                // Forma livre: escurece fora do traço.
                Canvas {
                    id: traco

                    anchors.fill: parent
                    visible: raiz.controle.modo === "livre"
                    onPaint: {
                        const c = getContext("2d");
                        c.reset();
                        c.fillStyle = "rgba(0, 0, 0, 0.5)";
                        c.fillRect(0, 0, width, height);
                        const p = janela.pontos;
                        if (p.length < 2)
                            return;
                        c.beginPath();
                        p.forEach((q, i) => i ? c.lineTo(q.x, q.y) : c.moveTo(q.x, q.y));
                        c.closePath();
                        c.globalCompositeOperation = "destination-out";
                        c.fillStyle = "black";
                        c.fill();
                        c.globalCompositeOperation = "source-over";
                        c.strokeStyle = "white";
                        c.lineWidth = 1.5;
                        c.stroke();
                    }
                }

                MouseArea {
                    id: toque

                    property point inicio
                    property string fazendo: "" // "novo", "mover" ou a alça ("e", "d", "c", "b" combinados)
                    property rect antes

                    function alca(p) {
                        const s = janela.sel, t = 10;
                        if (!janela.temSel || p.x < s.x - t || p.x > s.x + s.width + t || p.y < s.y - t || p.y > s.y + s.height + t)
                            return "";
                        return (Math.abs(p.x - s.x) < t ? "e" : Math.abs(p.x - s.x - s.width) < t ? "d" : "") + (Math.abs(p.y - s.y) < t ? "c" : Math.abs(p.y - s.y - s.height) < t ? "b" : "");
                    }

                    function retangulo(a, b) {
                        const x = Math.max(0, Math.min(a.x, b.x)), y = Math.max(0, Math.min(a.y, b.y));
                        return Qt.rect(x, y, Math.min(width, Math.max(a.x, b.x)) - x, Math.min(height, Math.max(a.y, b.y)) - y);
                    }

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: raiz.controle.modo === "janela" || raiz.controle.modo === "tela" ? Qt.PointingHandCursor : Qt.CrossCursor
                    onPressed: m => {
                        const modo = raiz.controle.modo;
                        inicio = Qt.point(m.x, m.y);
                        antes = janela.sel;
                        if (modo === "livre") {
                            fazendo = "novo";
                            janela.pontos = [inicio];
                            janela.sel = Qt.rect(0, 0, 0, 0);
                        } else if (modo === "retangulo") {
                            const a = alca(inicio);
                            const dentro = janela.temSel && m.x > antes.x && m.x < antes.x + antes.width && m.y > antes.y && m.y < antes.y + antes.height;
                            fazendo = a || (dentro ? "mover" : "novo");
                        } else {
                            fazendo = "";
                        }
                    }
                    onPositionChanged: m => {
                        const modo = raiz.controle.modo;
                        if (modo === "janela" && !janela.temSel) {
                            janela.sobJanela = janela.janelas().find(r => m.x >= r.x && m.x < r.x + r.width && m.y >= r.y && m.y < r.y + r.height) ?? Qt.rect(0, 0, 0, 0);
                            return;
                        }
                        if (!pressed || !fazendo)
                            return;
                        const p = Qt.point(m.x, m.y);
                        if (modo === "livre") {
                            janela.pontos = janela.pontos.concat([p]);
                            traco.requestPaint();
                        } else if (fazendo === "novo") {
                            janela.sel = retangulo(inicio, p);
                        } else if (fazendo === "mover") {
                            janela.sel = Qt.rect(Math.max(0, Math.min(width - antes.width, antes.x + p.x - inicio.x)), Math.max(0, Math.min(height - antes.height, antes.y + p.y - inicio.y)), antes.width, antes.height);
                        } else {
                            const x1 = fazendo.includes("e") ? p.x : antes.x, x2 = fazendo.includes("d") ? p.x : antes.x + antes.width;
                            const y1 = fazendo.includes("c") ? p.y : antes.y, y2 = fazendo.includes("b") ? p.y : antes.y + antes.height;
                            janela.sel = retangulo(Qt.point(x1, y1), Qt.point(x2, y2));
                        }
                    }
                    onReleased: {
                        const modo = raiz.controle.modo;
                        if (modo === "livre") {
                            const xs = janela.pontos.map(p => p.x), ys = janela.pontos.map(p => p.y);
                            janela.sel = retangulo(Qt.point(Math.min(...xs), Math.min(...ys)), Qt.point(Math.max(...xs), Math.max(...ys)));
                            if (!janela.temSel)
                                janela.limpar();
                        } else if (modo === "janela" && !janela.temSel && janela.sobJanela.width > 0) {
                            janela.sel = janela.sobJanela;
                            if (raiz.controle.finalidade === "foto")
                                janela.confirmar();
                        } else if (modo === "tela") {
                            if (raiz.controle.finalidade === "foto")
                                janela.confirmar();
                        } else if (modo === "retangulo" && !janela.temSel) {
                            janela.sel = Qt.rect(0, 0, 0, 0);
                        }
                        fazendo = "";
                    }
                    onDoubleClicked: m => {
                        if (janela.temSel && alca(Qt.point(m.x, m.y)) === "")
                            janela.confirmar();
                    }
                }

                // Alças de ajuste do retângulo.
                Repeater {
                    model: janela.temSel && raiz.controle.modo === "retangulo" ? [[0, 0], [0.5, 0], [1, 0], [0, 0.5], [1, 0.5], [0, 1], [0.5, 1], [1, 1]] : []

                    Rectangle {
                        required property var modelData

                        x: janela.sel.x + janela.sel.width * modelData[0] - 4
                        y: janela.sel.y + janela.sel.height * modelData[1] - 4
                        width: 8
                        height: 8
                        radius: 4
                        color: "white"
                        border.color: "#80000000"
                    }
                }

                // Medida em pixels da imagem.
                Rectangle {
                    visible: janela.marcado.width > 0
                    x: Math.max(4, Math.min(parent.width - width - 4, janela.marcado.x))
                    y: janela.marcado.y > 30 ? janela.marcado.y - 26 : janela.marcado.y + 6
                    width: medida.implicitWidth + 16
                    height: 22
                    radius: 6
                    color: "#cc000000"

                    Text {
                        id: medida

                        anchors.centerIn: parent
                        text: `${Math.round(janela.marcado.width * janela.escala)} × ${Math.round(janela.marcado.height * janela.escala)}`
                        color: "white"
                        font: Tema.fonte
                    }
                }

                // Confirmar ou descartar a seleção.
                Rectangle {
                    visible: janela.temSel && !toque.pressed
                    x: Math.max(4, Math.min(parent.width - width - 4, janela.sel.x + janela.sel.width - width))
                    y: janela.sel.y + janela.sel.height + 52 < parent.height ? janela.sel.y + janela.sel.height + 8 : janela.sel.y + janela.sel.height - 52
                    width: acoes.implicitWidth + 12
                    height: 44
                    radius: Tema.raioJanela
                    color: Tema.superficie
                    border.color: Tema.linha

                    Row {
                        id: acoes

                        anchors.centerIn: parent
                        spacing: 4

                        Botao {
                            simbolo: raiz.controle.finalidade === "video" ? "fiber_manual_record" : "check"
                            rotulo: raiz.controle.finalidade === "video" ? qsTr("Gravar (Enter)") : raiz.controle.finalidade === "texto" ? qsTr("Ler texto (Enter)") : qsTr("Capturar (Enter)")
                            onClicado: janela.confirmar()
                        }

                        Botao {
                            simbolo: "close"
                            nome: qsTr("Descartar a seleção")
                            onClicado: janela.limpar()
                        }
                    }
                }

                // Barra de modos, no alto do monitor em uso.
                Rectangle {
                    visible: janela.focada
                    anchors.top: parent.top
                    anchors.topMargin: 16
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: barra.implicitWidth + 12
                    height: 48
                    radius: Tema.raioDialogo
                    color: Tema.superficie
                    border.color: Tema.linha

                    MouseArea {
                        anchors.fill: parent // cliques na barra não começam uma seleção
                    }

                    Row {
                        id: barra

                        anchors.centerIn: parent
                        spacing: 4

                        Repeater {
                            model: raiz.modos

                            Botao {
                                required property string modelData

                                simbolo: raiz.dadosModos[modelData][0]
                                nome: raiz.dadosModos[modelData][1]
                                ativo: raiz.controle.modo === modelData
                                onClicado: raiz.controle.modo = modelData
                            }
                        }

                        Botao {
                            visible: raiz.controle.finalidade === "foto" && Quickshell.screens.length > 1
                            simbolo: "desktop_windows"
                            rotulo: qsTr("Todos os monitores")
                            onClicado: raiz.controle.todos()
                        }

                        Botao {
                            visible: raiz.controle.finalidade === "video"
                            simbolo: Preferencias.gravSistema ? "volume_up" : "volume_off"
                            rotulo: qsTr("Som do computador")
                            ativo: Preferencias.gravSistema
                            onClicado: Preferencias.gravSistema = !Preferencias.gravSistema
                        }

                        Botao {
                            visible: raiz.controle.finalidade === "video"
                            simbolo: Preferencias.gravMic ? "mic" : "mic_off"
                            rotulo: qsTr("Microfone")
                            ativo: Preferencias.gravMic
                            onClicado: Preferencias.gravMic = !Preferencias.gravMic
                        }

                        Botao {
                            simbolo: "close"
                            nome: qsTr("Cancelar (Esc)")
                            onClicado: raiz.controle.fechar()
                        }
                    }
                }
            }
        }
    }
}
