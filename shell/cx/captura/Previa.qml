// Pré-visualização das gravações: tocar, linha do tempo, volume, renomear, excluir, exportar.
import QtMultimedia
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

LazyLoader {
    id: previa

    property string arquivo

    function abrir(novo) {
        active = false;
        arquivo = novo;
        active = true;
    }

    FloatingWindow {
        id: janela

        property string atual: previa.arquivo
        property string mensagem
        property bool confirmarExclusao: false
        readonly property string nome: atual.split("/").pop()

        function tempo(ms) {
            const s = Math.floor(ms / 1000);
            return `${String(Math.floor(s / 60)).padStart(2, "0")}:${String(s % 60).padStart(2, "0")}`;
        }

        // Renomear sem sobrescrever outro arquivo.
        function renomear(texto) {
            const base = texto.replace(/[\/\n]/g, " ").trim();
            if (!base)
                return;
            const destino = atual.slice(0, atual.lastIndexOf("/") + 1) + base + atual.slice(atual.lastIndexOf("."));
            if (destino === atual)
                return;
            trabalho.rodar(["sh", "-c", "[ ! -e \"$1\" ] && mv -n \"$0\" \"$1\"", atual, destino], () => {
                janela.atual = destino;
                janela.mensagem = qsTr("Renomeada");
            }, qsTr("Já existe um arquivo com esse nome"));
        }

        function exportar(formato) {
            const destino = atual.replace(/\.\w+$/, formato === "gif" ? ".gif" : " (menor).mp4");
            const filtro = formato === "gif" ? ["-vf", "fps=12,scale=640:-2:flags=lanczos", "-loop", "0"] : ["-vf", "scale=-2:'min(720,ih)'", "-c:v", "libx264", "-crf", "28", "-preset", "veryfast", "-c:a", "aac"];
            mensagem = qsTr("Exportando…");
            trabalho.rodar(["ffmpeg", "-loglevel", "error", "-nostdin", "-n", "-i", atual].concat(filtro, [destino]), () => janela.mensagem = qsTr("Exportada: %1").arg(destino.split("/").pop()), qsTr("Não deu para exportar (o arquivo já existe?)"));
        }

        title: nome
        implicitWidth: 860
        implicitHeight: 620
        color: Tema.fundo
        onVisibleChanged: {
            if (!visible)
                previa.active = false;
        }

        Process {
            id: trabalho

            property var depois
            property string falha

            function rodar(comando, ao, mensagemDeFalha) {
                if (running)
                    return;
                depois = ao;
                falha = mensagemDeFalha;
                command = comando;
                running = true;
            }

            onExited: codigo => codigo === 0 ? depois?.() : janela.mensagem = falha
        }

        MediaPlayer {
            id: video

            source: janela.atual ? `file://${janela.atual.split("/").map(encodeURIComponent).join("/")}` : ""
            videoOutput: saida
            audioOutput: AudioOutput {
                volume: volume.value
            }
            autoPlay: true
            // No fim, volta ao primeiro quadro parado (sem isto a prévia fica preta).
            onMediaStatusChanged: if (mediaStatus === MediaPlayer.EndOfMedia) {
                video.pause();
                video.position = 0;
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Tema.raioJanela
                color: "black"

                VideoOutput {
                    id: saida

                    anchors.fill: parent
                    anchors.margins: 1
                }

                Text {
                    anchors.centerIn: parent
                    visible: video.error !== MediaPlayer.NoError
                    text: qsTr("Não deu para reproduzir aqui. Use \"Abrir em outro app\".")
                    color: "white"
                    font: Tema.fonte
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: video.playing ? video.pause() : video.play()
                }
            }

            RowLayout {
                spacing: 6

                Botao {
                    simbolo: video.playing ? "pause" : "play_arrow"
                    nome: video.playing ? qsTr("Pausar") : qsTr("Reproduzir")
                    onClicado: video.playing ? video.pause() : video.play()
                }

                Botao {
                    simbolo: "replay_5"
                    nome: qsTr("Voltar 5 segundos")
                    onClicado: video.position = Math.max(0, video.position - 5000)
                }

                Botao {
                    simbolo: "forward_5"
                    nome: qsTr("Avançar 5 segundos")
                    onClicado: video.position = Math.min(video.duration, video.position + 5000)
                }

                Deslizante {
                    Layout.fillWidth: true
                    from: 0
                    to: Math.max(1, video.duration)
                    value: video.position
                    Accessible.name: qsTr("Linha do tempo")
                    onMoved: video.position = value
                }

                Text {
                    text: `${janela.tempo(video.position)} / ${janela.tempo(video.duration)}`
                    color: Tema.texto
                    font: Tema.fonte
                }

                Text {
                    text: volume.value === 0 ? "volume_off" : "volume_up"
                    color: Tema.textoFraco
                    font.family: Tema.simbolos
                    font.variableAxes: Tema.eixosSimbolos
                    font.pixelSize: 20
                }

                Deslizante {
                    id: volume

                    Layout.preferredWidth: 90
                    from: 0
                    to: 1
                    value: 1
                    Accessible.name: qsTr("Volume")
                }
            }

            RowLayout {
                Campo {
                    id: campoNome

                    Layout.fillWidth: true
                    text: janela.nome.replace(/\.\w+$/, "")
                    Accessible.name: qsTr("Nome do arquivo")
                    onAccepted: janela.renomear(text)
                }

                Acao {
                    text: qsTr("Renomear")
                    onClicked: janela.renomear(campoNome.text)
                }

                Acao {
                    text: qsTr("Salvar cópia")
                    onClicked: trabalho.rodar(["sh", "-c", "d=\"$(xdg-user-dir DOCUMENTS 2>/dev/null || echo \"$HOME\")\"; cp -n \"$0\" \"$d/\"", janela.atual], () => janela.mensagem = qsTr("Cópia em Documentos"), qsTr("Não deu para copiar"))
                }
            }

            RowLayout {
                Acao {
                    text: qsTr("Mostrar na pasta")
                    onClicked: Quickshell.execDetached(["gio", "open", janela.atual.slice(0, janela.atual.lastIndexOf("/"))])
                }

                Acao {
                    text: qsTr("Abrir em outro app")
                    onClicked: Quickshell.execDetached(["gio", "open", janela.atual])
                }

                Acao {
                    text: qsTr("Exportar menor")
                    onClicked: janela.exportar("mp4")
                }

                Acao {
                    text: qsTr("Exportar GIF")
                    onClicked: janela.exportar("gif")
                }

                Item {
                    Layout.fillWidth: true
                }

                // Vai para a lixeira: dá para recuperar.
                Acao {
                    text: janela.confirmarExclusao ? qsTr("Confirmar: mover para a lixeira") : qsTr("Excluir")
                    onClicked: {
                        if (!janela.confirmarExclusao) {
                            janela.confirmarExclusao = true;
                            return;
                        }
                        video.stop();
                        trabalho.rodar(["gio", "trash", janela.atual], () => previa.active = false, qsTr("Não deu para excluir"));
                    }
                }
            }

            Text {
                visible: text !== ""
                text: janela.mensagem
                color: Tema.textoFraco
                font: Tema.fonte
            }
        }
    }
}
