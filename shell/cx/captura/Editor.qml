// Editor de capturas: cortar, girar, redimensionar, caneta, marca-texto, borracha, linha, seta,
// retângulo, elipse e texto; desfazer e refazer; copiar e salvar como PNG ou JPEG.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

LazyLoader {
    id: editor

    required property var controle // Captura.qml
    property string arquivo

    function abrir(novo) {
        active = false;
        arquivo = novo;
        active = true;
    }

    FloatingWindow {
        id: janela

        // Cada passo é uma imagem de fundo e os traços por cima; desfazer volta um passo.
        property var passos: [{ base: editor.arquivo, tracos: [] }]
        property int passo: 0
        readonly property var atual: passos[passo]
        property string ferramenta: "caneta"
        property string cor: "#ff3b30"
        property int espessura: 4
        property var emCurso: null
        property rect corte: Qt.rect(0, 0, 0, 0)
        property string mensagem
        property point ondeTexto
        property int seq: 0
        readonly property string pastaTmp: `${Quickshell.env("XDG_RUNTIME_DIR")}/cxos-captura/editor`
        readonly property var ferramentas: [["cortar", "crop", qsTr("Cortar")], ["caneta", "edit", qsTr("Caneta")], ["marca", "ink_highlighter", qsTr("Marca-texto")], ["borracha", "ink_eraser", qsTr("Borracha")], ["linha", "horizontal_rule", qsTr("Linha")], ["seta", "arrow_outward", qsTr("Seta")], ["ret", "rectangle", qsTr("Retângulo")], ["elipse", "circle", qsTr("Elipse")], ["texto", "title", qsTr("Texto")]]

        function novoPasso(p) {
            passos = passos.slice(0, passo + 1).concat([p]);
            passo = passos.length - 1;
        }

        function acrescentar(t) {
            novoPasso({ base: atual.base, tracos: atual.tracos.concat([t]) });
        }

        function temporario(ext) {
            seq++;
            return `${pastaTmp}/${Date.now()}-${seq}.${ext || "png"}`;
        }

        // Junta a imagem com os traços, no tamanho original, num arquivo.
        function achatar(depois) {
            const destino = temporario();
            quadro.grabToImage(resultado => {
                if (resultado.saveToFile(destino))
                    depois(destino);
                else
                    janela.mensagem = qsTr("Não deu para gravar a imagem");
            }, Qt.size(quadro.width, quadro.height));
        }

        // Achata, passa por um comando e abre o resultado como novo passo.
        function transformar(comando) {
            achatar(origem => {
                const saida = temporario();
                trabalho.rodar(comando(origem, saida), () => janela.novoPasso({ base: saida, tracos: [] }), qsTr("Não deu para alterar a imagem"));
            });
        }

        function girar() {
            transformar((a, b) => ["ffmpeg", "-loglevel", "error", "-nostdin", "-y", "-i", a, "-vf", "transpose=1", "-frames:v", "1", b]);
        }

        function redimensionar(fator) {
            const w = Math.max(1, Math.round(quadro.width * fator)), h = Math.max(1, Math.round(quadro.height * fator));
            transformar((a, b) => ["ffmpeg", "-loglevel", "error", "-nostdin", "-y", "-i", a, "-vf", `scale=${w}:${h}:flags=lanczos`, "-frames:v", "1", b]);
        }

        function cortar() {
            const r = corte;
            if (r.width < 2 || r.height < 2)
                return;
            corte = Qt.rect(0, 0, 0, 0);
            transformar((a, b) => ["cxos-captura", "recorte", a, `${Math.round(r.x)}`, `${Math.round(r.y)}`, `${Math.round(r.width)}`, `${Math.round(r.height)}`, b]);
        }

        function copiar() {
            achatar(a => trabalho.rodar(["sh", "-c", "wl-copy --type image/png <\"$0\" >/dev/null 2>&1", a], () => janela.mensagem = qsTr("Copiada"), qsTr("Não deu para copiar")));
        }

        // Nunca sobrescreve: se o nome já existir, ganha um número.
        function salvarComo(nome, formato) {
            const base = nome.replace(/[\/\n]/g, " ").trim();
            if (!base)
                return;
            const pasta = editor.arquivo.slice(0, editor.arquivo.lastIndexOf("/"));
            const destino = pasta.startsWith("/run/") ? "" : pasta;
            achatar(a => trabalho.rodar(["sh", "-c", "d=$1; [ -n \"$d\" ] || d=$(cxos-captura pasta); mkdir -p \"$d\"; f=\"$d/$2.$3\"; n=2; while [ -e \"$f\" ]; do f=\"$d/$2 ($n).$3\"; n=$((n+1)); done; if [ \"$3\" = jpg ]; then ffmpeg -loglevel error -nostdin -i \"$0\" -q:v 2 \"$f\"; else cp -n \"$0\" \"$f\"; fi && printf '%s' \"$f\"", a, destino, base, formato], saida => janela.mensagem = qsTr("Salva: %1").arg(saida), qsTr("Não deu para salvar")));
        }

        title: qsTr("Editar captura")
        implicitWidth: 1100
        implicitHeight: 760
        color: Tema.fundo
        onVisibleChanged: {
            if (!visible)
                editor.active = false;
        }

        Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", pastaTmp])
        onAtualChanged: tela.requestPaint()
        onEmCursoChanged: tela.requestPaint()

        Process {
            id: trabalho

            property var depois
            property string falha

            function rodar(comando, ao, mensagemDeFalha) {
                if (running) {
                    janela.mensagem = qsTr("Aguarde um instante");
                    return;
                }
                depois = ao;
                falha = mensagemDeFalha;
                command = comando;
                running = true;
            }

            stdout: StdioCollector {
                id: saidaTrabalho
            }
            onExited: codigo => codigo === 0 ? depois?.(saidaTrabalho.text.trim()) : janela.mensagem = falha
        }

        Item {
            anchors.fill: parent
            focus: true
            Keys.onPressed: e => {
                const ctrl = e.modifiers & Qt.ControlModifier;
                if (ctrl && (e.key === Qt.Key_Y || (e.key === Qt.Key_Z && e.modifiers & Qt.ShiftModifier)))
                    janela.passo = Math.min(janela.passos.length - 1, janela.passo + 1);
                else if (ctrl && e.key === Qt.Key_Z)
                    janela.passo = Math.max(0, janela.passo - 1);
                else if (ctrl && e.key === Qt.Key_C)
                    janela.copiar();
                else if (ctrl && e.key === Qt.Key_S)
                    janela.salvarComo(campoNome.text, formato.currentIndex ? "jpg" : "png");
                else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && janela.ferramenta === "cortar")
                    janela.cortar();
                else if (e.key === Qt.Key_Escape)
                    janela.corte = Qt.rect(0, 0, 0, 0);
                else
                    return;
                e.accepted = true;
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8

                Flow {
                    Layout.fillWidth: true
                    spacing: 4

                    Repeater {
                        model: janela.ferramentas

                        Botao {
                            required property var modelData

                            simbolo: modelData[1]
                            nome: modelData[2]
                            ativo: janela.ferramenta === modelData[0]
                            onClicado: {
                                janela.ferramenta = modelData[0];
                                janela.corte = Qt.rect(0, 0, 0, 0);
                            }
                        }
                    }

                    Repeater {
                        model: ["#ff3b30", "#ff9500", "#ffcc00", "#34c759", "#007aff", "#af52de", "#000000", "#ffffff"]

                        Rectangle {
                            required property string modelData

                            width: 24
                            height: 24
                            radius: 12
                            y: 6
                            color: modelData
                            border.width: janela.cor === modelData ? 3 : 1
                            border.color: janela.cor === modelData ? Tema.texto : Tema.linha
                            activeFocusOnTab: true
                            Accessible.role: Accessible.Button
                            Accessible.name: qsTr("Cor %1").arg(modelData)
                            Keys.onSpacePressed: janela.cor = modelData

                            MouseArea {
                                anchors.fill: parent
                                onClicked: janela.cor = parent.modelData
                            }
                        }
                    }

                    Deslizante {
                        width: 130
                        height: 36
                        from: 2
                        to: 30
                        stepSize: 1
                        value: janela.espessura
                        Accessible.name: qsTr("Espessura")
                        onMoved: janela.espessura = value
                    }

                    Botao {
                        simbolo: "undo"
                        nome: qsTr("Desfazer (Ctrl+Z)")
                        apagado: janela.passo === 0
                        onClicado: janela.passo = Math.max(0, janela.passo - 1)
                    }

                    Botao {
                        simbolo: "redo"
                        nome: qsTr("Refazer (Ctrl+Y)")
                        apagado: janela.passo === janela.passos.length - 1
                        onClicado: janela.passo = Math.min(janela.passos.length - 1, janela.passo + 1)
                    }

                    Botao {
                        simbolo: "rotate_90_degrees_cw"
                        nome: qsTr("Girar")
                        onClicado: janela.girar()
                    }

                    Escolha {
                        implicitWidth: 150
                        model: [qsTr("Redimensionar"), "25%", "50%", "75%", "150%", "200%"]
                        atual: 0
                        Accessible.name: qsTr("Redimensionar")
                        onActivated: i => {
                            if (i > 0)
                                janela.redimensionar([0.25, 0.5, 0.75, 1.5, 2][i - 1]);
                            currentIndex = 0;
                        }
                    }

                    Acao {
                        visible: janela.ferramenta === "cortar" && janela.corte.width > 1
                        highlighted: true
                        text: qsTr("Aplicar corte (Enter)")
                        onClicked: janela.cortar()
                    }
                }

                Item {
                    id: area

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    Item {
                        id: quadro

                        readonly property real ajuste: Math.min(1, area.width / Math.max(1, width), area.height / Math.max(1, height))

                        width: Math.max(1, fundo.implicitWidth)
                        height: Math.max(1, fundo.implicitHeight)
                        scale: ajuste
                        x: (area.width - width) / 2
                        y: (area.height - height) / 2

                        Image {
                            id: fundo

                            source: janela.atual.base ? `file://${janela.atual.base.split("/").map(encodeURIComponent).join("/")}` : ""
                            cache: false
                        }

                        Canvas {
                            id: tela

                            function desenhar(c, o) {
                                const marca = o.t === "marca", borracha = o.t === "borracha";
                                c.globalCompositeOperation = borracha ? "destination-out" : "source-over";
                                c.globalAlpha = marca ? 0.4 : 1;
                                c.strokeStyle = borracha ? "black" : o.cor;
                                c.fillStyle = o.cor;
                                c.lineWidth = marca || borracha ? o.esp * 4 : o.esp;
                                c.lineCap = marca ? "butt" : "round";
                                c.lineJoin = "round";
                                if (o.t === "texto") {
                                    c.font = `600 ${o.esp * 4 + 12}px sans-serif`;
                                    c.textBaseline = "top";
                                    c.fillText(o.texto, o.a.x, o.a.y);
                                    return;
                                }
                                c.beginPath();
                                if (o.pts) {
                                    o.pts.forEach((p, i) => i ? c.lineTo(p.x, p.y) : c.moveTo(p.x, p.y));
                                    if (o.pts.length === 1)
                                        c.lineTo(o.pts[0].x + 0.1, o.pts[0].y);
                                } else if (o.t === "ret") {
                                    c.rect(Math.min(o.a.x, o.b.x), Math.min(o.a.y, o.b.y), Math.abs(o.b.x - o.a.x), Math.abs(o.b.y - o.a.y));
                                } else if (o.t === "elipse") {
                                    c.ellipse(Math.min(o.a.x, o.b.x), Math.min(o.a.y, o.b.y), Math.abs(o.b.x - o.a.x), Math.abs(o.b.y - o.a.y));
                                } else {
                                    c.moveTo(o.a.x, o.a.y);
                                    c.lineTo(o.b.x, o.b.y);
                                }
                                c.stroke();
                                if (o.t === "seta") {
                                    const ang = Math.atan2(o.b.y - o.a.y, o.b.x - o.a.x), n = o.esp * 3 + 8;
                                    c.beginPath();
                                    c.moveTo(o.b.x + Math.cos(ang) * o.esp, o.b.y + Math.sin(ang) * o.esp);
                                    c.lineTo(o.b.x - n * Math.cos(ang - 0.5), o.b.y - n * Math.sin(ang - 0.5));
                                    c.lineTo(o.b.x - n * Math.cos(ang + 0.5), o.b.y - n * Math.sin(ang + 0.5));
                                    c.closePath();
                                    c.fill();
                                }
                            }

                            anchors.fill: fundo
                            renderStrategy: Canvas.Immediate
                            onWidthChanged: requestPaint()
                            onHeightChanged: requestPaint()
                            onPaint: {
                                const c = getContext("2d");
                                c.reset();
                                for (const o of janela.atual.tracos)
                                    desenhar(c, o);
                                if (janela.emCurso)
                                    desenhar(c, janela.emCurso);
                            }
                        }

                        Rectangle {
                            visible: janela.corte.width > 1
                            x: janela.corte.x
                            y: janela.corte.y
                            width: janela.corte.width
                            height: janela.corte.height
                            color: "transparent"
                            border.width: 2 / quadro.ajuste
                            border.color: Tema.destaque
                        }

                        MouseArea {
                            id: pincel

                            property point inicio

                            function ponto(m) {
                                return Qt.point(Math.max(0, Math.min(width, m.x)), Math.max(0, Math.min(height, m.y)));
                            }

                            anchors.fill: fundo
                            cursorShape: janela.ferramenta === "texto" ? Qt.IBeamCursor : Qt.CrossCursor
                            onPressed: m => {
                                inicio = ponto(m);
                                const f = janela.ferramenta;
                                if (f === "texto") {
                                    janela.ondeTexto = inicio;
                                    entrada.text = "";
                                    entrada.visible = true;
                                    entrada.forceActiveFocus();
                                } else if (f === "cortar") {
                                    janela.corte = Qt.rect(inicio.x, inicio.y, 0, 0);
                                } else {
                                    const livre = f === "caneta" || f === "marca" || f === "borracha";
                                    janela.emCurso = livre ? { t: f, cor: janela.cor, esp: janela.espessura, pts: [inicio] } : { t: f, cor: janela.cor, esp: janela.espessura, a: inicio, b: inicio };
                                }
                            }
                            onPositionChanged: m => {
                                const p = ponto(m);
                                if (janela.ferramenta === "cortar") {
                                    janela.corte = Qt.rect(Math.min(inicio.x, p.x), Math.min(inicio.y, p.y), Math.abs(p.x - inicio.x), Math.abs(p.y - inicio.y));
                                } else if (janela.emCurso) {
                                    const o = janela.emCurso;
                                    janela.emCurso = o.pts ? { t: o.t, cor: o.cor, esp: o.esp, pts: o.pts.concat([p]) } : { t: o.t, cor: o.cor, esp: o.esp, a: o.a, b: p };
                                }
                            }
                            onReleased: {
                                if (janela.emCurso) {
                                    janela.acrescentar(janela.emCurso);
                                    janela.emCurso = null;
                                }
                            }
                        }
                    }

                    Campo {
                        id: entrada

                        visible: false
                        width: 260
                        x: quadro.x + quadro.width / 2 * (1 - quadro.scale) + janela.ondeTexto.x * quadro.scale
                        y: quadro.y + quadro.height / 2 * (1 - quadro.scale) + janela.ondeTexto.y * quadro.scale
                        placeholderText: qsTr("Escreva e aperte Enter")
                        onAccepted: {
                            if (text)
                                janela.acrescentar({ t: "texto", cor: janela.cor, esp: janela.espessura, a: janela.ondeTexto, texto: text });
                            visible = false;
                        }
                        Keys.onEscapePressed: visible = false
                    }
                }

                RowLayout {
                    Campo {
                        id: campoNome

                        Layout.fillWidth: true
                        text: editor.arquivo.split("/").pop().replace(/\.\w+$/, "") + qsTr(" (editada)")
                        Accessible.name: qsTr("Nome do arquivo")
                    }

                    Escolha {
                        id: formato

                        implicitWidth: 100
                        model: ["PNG", "JPEG"]
                        atual: 0
                        Accessible.name: qsTr("Formato")
                    }

                    Acao {
                        text: qsTr("Salvar como (Ctrl+S)")
                        onClicked: janela.salvarComo(campoNome.text, formato.currentIndex ? "jpg" : "png")
                    }

                    Acao {
                        highlighted: true
                        text: qsTr("Copiar (Ctrl+C)")
                        onClicked: janela.copiar()
                    }
                }

                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideMiddle
                    text: janela.mensagem || `${Math.round(quadro.width)} × ${Math.round(quadro.height)}`
                    color: Tema.textoFraco
                    font: Tema.fonte
                }
            }
        }
    }
}
