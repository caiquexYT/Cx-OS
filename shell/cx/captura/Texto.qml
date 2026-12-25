// Texto de uma imagem (Super+Shift+T): reconhecido neste computador (Tesseract), nada é enviado.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

LazyLoader {
    id: janelaTexto

    required property var controle
    property string foto
    property var recorte: []

    function reconhecer(arquivo, px) {
        active = false;
        foto = arquivo;
        recorte = px;
        active = true;
    }

    FloatingWindow {
        id: janela

        property var idiomas: []
        property string estado: qsTr("Lendo…")

        function ler() {
            estado = qsTr("Lendo…");
            leitor.running = false;
            leitor.running = true;
        }

        title: qsTr("Texto da imagem")
        implicitWidth: 640
        implicitHeight: 460
        color: Tema.fundo
        onVisibleChanged: {
            if (!visible)
                janelaTexto.active = false;
        }

        // A foto é apagada a cada nova captura: guarda uma cópia do recorte enquanto a janela está aberta.
        readonly property string copia: `${Quickshell.env("XDG_RUNTIME_DIR")}/cxos-captura/texto.png`

        Process {
            running: true
            command: ["cxos-captura", "recorte", janelaTexto.foto].concat(janelaTexto.recorte, [janela.copia])
            onExited: codigo => codigo === 0 ? janela.ler() : janela.estado = qsTr("Não deu para ler a imagem")
        }

        Process {
            id: leitor

            command: ["cxos-captura", "texto", janela.copia]
            environment: janelaTexto.controle.ambiente()
            stdout: StdioCollector {
                onStreamFinished: {
                    texto.text = text.trim();
                    janela.estado = texto.text ? qsTr("Selecione o que quiser copiar") : qsTr("Nenhum texto encontrado");
                }
            }
            onExited: codigo => {
                if (codigo !== 0)
                    janela.estado = qsTr("Não deu para ler o texto");
            }
        }

        Process {
            running: true
            command: ["tesseract", "--list-langs"]
            stdout: StdioCollector {
                onStreamFinished: janela.idiomas = text.split("\n").slice(1).map(l => l.trim()).filter(l => l && l !== "osd")
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8

            RowLayout {
                Text {
                    Layout.fillWidth: true
                    text: janela.estado
                    color: Tema.textoFraco
                    font: Tema.fonte
                }

                Escolha {
                    readonly property var valores: ["por+eng"].concat(janela.idiomas)

                    implicitWidth: 220
                    model: valores.map(v => ({ "por+eng": qsTr("Português e inglês"), por: qsTr("Português"), eng: qsTr("Inglês") })[v] ?? v)
                    atual: valores.indexOf(Preferencias.textoIdioma)
                    Accessible.name: qsTr("Idioma do texto")
                    onActivated: i => {
                        Preferencias.textoIdioma = valores[i];
                        janela.ler();
                    }
                }
            }

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true

                TextArea {
                    id: texto

                    wrapMode: TextEdit.Wrap
                    selectByMouse: true
                    color: Tema.texto
                    selectionColor: Tema.selecao
                    selectedTextColor: Tema.texto
                    font: Tema.fonte
                    Accessible.name: qsTr("Texto reconhecido")

                    background: Rectangle {
                        radius: Tema.raioJanela
                        color: Tema.cartao
                        border.color: Tema.linha
                    }
                }
            }

            RowLayout {
                Item {
                    Layout.fillWidth: true
                }

                Acao {
                    text: qsTr("Copiar seleção")
                    enabled: texto.selectedText !== ""
                    onClicked: texto.copy()
                }

                Acao {
                    highlighted: true
                    text: qsTr("Copiar tudo")
                    enabled: texto.text !== ""
                    onClicked: {
                        texto.selectAll();
                        texto.copy();
                        janela.estado = qsTr("Copiado");
                    }
                }
            }
        }
    }
}
