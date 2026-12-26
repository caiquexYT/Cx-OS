// Painel de gravação (Super+G), como a Barra de Jogo: gravar, som, microfone, últimos momentos,
// ajustes rápidos e o histórico de gravações e capturas.
import Qt.labs.folderlistmodel
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.cx

LazyLoader {
    id: painel

    required property var controle // Captura.qml

    function alternar() {
        active = !active;
    }

    PanelWindow {
        id: janela

        readonly property var gravador: painel.controle.gravador
        property string pasta
        property string pastaFotos
        property bool verFotos: false // histórico: gravações ou capturas

        implicitWidth: 440
        implicitHeight: conteudo.implicitHeight + 32
        color: "transparent"
        WlrLayershell.namespace: "cxos-menu"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        HyprlandFocusGrab {
            windows: [janela]
            active: true
            onCleared: painel.active = false
        }

        Process {
            running: true
            command: [janela.gravador.programa, "pasta"]
            environment: janela.gravador.ambiente()
            stdout: StdioCollector {
                onStreamFinished: janela.pasta = text.trim()
            }
        }

        Process {
            running: true
            command: ["cxos-captura", "pasta"]
            environment: painel.controle.ambiente()
            stdout: StdioCollector {
                onStreamFinished: janela.pastaFotos = text.trim()
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: Tema.raioDialogo
            color: Tema.superficie
            border.color: Tema.linha
            focus: true
            Keys.onEscapePressed: painel.active = false

            ColumnLayout {
                id: conteudo

                x: 16
                y: 16
                width: parent.width - 32
                spacing: 8

                RowLayout {
                    Text {
                        Layout.fillWidth: true
                        text: qsTr("Gravação")
                        color: Tema.texto
                        font.family: Tema.fonte.family
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: janela.gravador.estado === "gravando" ? qsTr("Gravando %1").arg(janela.gravador.relogio(janela.gravador.segundos)) : janela.gravador.estado === "pausado" ? qsTr("Pausada %1").arg(janela.gravador.relogio(janela.gravador.segundos)) : qsTr("Parada")
                        color: janela.gravador.estado === "gravando" ? Tema.perigo : Tema.textoFraco
                        font: Tema.fonte
                    }
                }

                RowLayout {
                    spacing: 8

                    Acao {
                        highlighted: true
                        text: janela.gravador.ativo ? qsTr("Parar") : qsTr("Gravar a tela")
                        onClicked: {
                            painel.active = false;
                            painel.controle.gravacaoRapida();
                        }
                    }

                    Acao {
                        visible: !janela.gravador.ativo
                        text: qsTr("Gravar uma área")
                        onClicked: {
                            painel.active = false;
                            painel.controle.abrir("video", "");
                        }
                    }

                    Acao {
                        visible: janela.gravador.ativo
                        text: janela.gravador.estado === "pausado" ? qsTr("Continuar") : qsTr("Pausar")
                        onClicked: janela.gravador.pausarOuContinuar()
                    }
                }

                Chave {
                    text: qsTr("Som do computador")
                    checked: Preferencias.gravSistema
                    enabled: !janela.gravador.ativo
                    onToggled: Preferencias.gravSistema = checked
                }

                Chave {
                    text: qsTr("Microfone")
                    checked: janela.gravador.ativo ? janela.gravador.microfone : Preferencias.gravMic
                    onToggled: janela.gravador.alternarMicrofone()
                }

                Repeater {
                    model: janela.gravador.ativo && janela.gravador.temSom ? [["sistema", qsTr("Volume do computador")], ["mic", qsTr("Volume do microfone")]] : []

                    RowLayout {
                        id: volume

                        required property var modelData

                        Text {
                            Layout.preferredWidth: 160
                            text: volume.modelData[1]
                            color: Tema.textoFraco
                            font: Tema.fonte
                        }

                        Deslizante {
                            Layout.fillWidth: true
                            from: 0
                            to: 150
                            value: 100
                            Accessible.name: volume.modelData[1]
                            onPressedChanged: {
                                if (!pressed)
                                    janela.gravador.volume(volume.modelData[0], value);
                            }
                        }
                    }
                }

                RowLayout {
                    Chave {
                        Layout.fillWidth: true
                        text: qsTr("Guardar os últimos momentos")
                        checked: Preferencias.fundoLigado
                        onToggled: {
                            Preferencias.fundoLigado = checked;
                            janela.gravador.ajustarFundo(painel.controle.monitorAtual());
                        }
                    }

                    Acao {
                        visible: janela.gravador.fundoLigado
                        text: qsTr("Salvar agora")
                        onClicked: janela.gravador.salvarUltimos()
                    }
                }

                RowLayout {
                    spacing: 8

                    Escolha {
                        implicitWidth: 130
                        model: [qsTr("30 quadros/s"), qsTr("60 quadros/s")]
                        atual: Preferencias.gravFps === 60 ? 1 : 0
                        Accessible.name: qsTr("Quadros por segundo")
                        onActivated: i => Preferencias.gravFps = i ? 60 : 30
                    }

                    Escolha {
                        implicitWidth: 170
                        model: [qsTr("Qualidade alta"), qsTr("Qualidade média"), qsTr("Arquivo menor")]
                        atual: ["alta", "media", "baixa"].indexOf(Preferencias.gravQualidade)
                        Accessible.name: qsTr("Qualidade")
                        onActivated: i => Preferencias.gravQualidade = ["alta", "media", "baixa"][i]
                    }

                    Acao {
                        text: qsTr("Mais")
                        onClicked: {
                            painel.active = false;
                            Quickshell.execDetached(["sh", "-c", `${Preferencias.comando} ajustes abrir captura`]);
                        }
                    }
                }

                Row {
                    spacing: 4

                    Botao {
                        rotulo: qsTr("Gravações")
                        ativo: !janela.verFotos
                        onClicado: janela.verFotos = false
                    }

                    Botao {
                        rotulo: qsTr("Capturas")
                        ativo: janela.verFotos
                        onClicado: janela.verFotos = true
                    }
                }

                Text {
                    visible: gravacoes.count === 0
                    text: qsTr("Nenhuma ainda")
                    color: Tema.textoFraco
                    font: Tema.fonte
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(160, contentHeight)
                    clip: true
                    spacing: 4
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.vertical: ScrollBar {}

                    model: FolderListModel {
                        id: gravacoes

                        readonly property string aqui: janela.verFotos ? janela.pastaFotos : janela.pasta
                        folder: aqui ? `file://${aqui}` : ""
                        nameFilters: janela.verFotos ? ["*.png", "*.jpg"] : ["*.mp4", "*.mkv", "*.gif"]
                        showDirs: false
                        sortField: FolderListModel.Time
                    }

                    delegate: Botao {
                        required property string fileName
                        required property string filePath

                        width: ListView.view.width
                        esquerda: true
                        larguraRotulo: 320
                        simbolo: janela.verFotos ? "image" : "movie"
                        rotulo: fileName.replace(/^(Gravação|Captura) de tela /, "")
                        nome: fileName
                        onClicado: {
                            painel.active = false;
                            (janela.verFotos ? painel.controle.editor : painel.controle.previa).abrir(filePath);
                        }
                    }
                }

                Acao {
                    flat: true
                    text: qsTr("Abrir a pasta")
                    onClicked: {
                        painel.active = false;
                        Quickshell.execDetached(["sh", "-c", "mkdir -p \"$0\" && gio open \"$0\"", janela.verFotos ? janela.pastaFotos : janela.pasta]);
                    }
                }
            }
        }
    }
}
