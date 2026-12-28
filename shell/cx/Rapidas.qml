// Configurações rápidas (Super+A ou clique na bandeja): blocos que ligam e desligam (a ordem é
// ajustável), volume, brilho, saída de som, bateria e o que está tocando.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.cx

LazyLoader {
    id: rapidas

    required property var ajustes

    function alternar() {
        active = !active;
    }

    PanelWindow {
        id: janela

        property bool organizando: false
        property int brilho: -1 // -1 = este computador não controla o brilho por aqui
        readonly property var som: Pipewire.defaultAudioSink?.audio ?? null
        readonly property var saidas: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
        readonly property var bateria: UPower.displayDevice
        readonly property var tocando: Mpris.players.values[0] ?? null
        readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
        readonly property var bluetooth: Bluetooth.defaultAdapter

        readonly property var blocos: ({
                "wifi": { nome: janela.wifi ? "Wi-Fi" : qsTr("Sem Wi-Fi"), simbolo: "wifi", ligado: janela.wifi !== null && Networking.wifiEnabled, pode: janela.wifi !== null, fazer: () => Networking.wifiEnabled = !Networking.wifiEnabled },
                "bluetooth": { nome: janela.bluetooth ? "Bluetooth" : qsTr("Sem Bluetooth"), simbolo: "bluetooth", ligado: janela.bluetooth?.enabled ?? false, pode: janela.bluetooth !== null, fazer: () => janela.bluetooth.enabled = !janela.bluetooth.enabled },
                "foco": { nome: qsTr("Não perturbe"), simbolo: "do_not_disturb_on", ligado: Preferencias.naoPerturbe, pode: true, fazer: () => Preferencias.naoPerturbe = !Preferencias.naoPerturbe },
                "economia": { nome: qsTr("Economia"), simbolo: "energy_savings_leaf", ligado: PowerProfiles.profile === PowerProfile.PowerSaver, pode: true, fazer: () => PowerProfiles.profile = PowerProfiles.profile === PowerProfile.PowerSaver ? PowerProfile.Balanced : PowerProfile.PowerSaver },
                "acordado": { nome: qsTr("Não suspender"), simbolo: "coffee", ligado: Preferencias.manterAcordado, pode: true, fazer: () => Preferencias.manterAcordado = !Preferencias.manterAcordado },
                "luz": { nome: qsTr("Luz noturna"), simbolo: "nightlight", ligado: Preferencias.luzNoturna, pode: true, fazer: () => { Preferencias.luzNoturna = !Preferencias.luzNoturna; Preferencias.aplicarLuz(); } }
            })
        // A ordem guardada, sem ids que não existem e com os que faltarem no fim.
        readonly property var ordem: Preferencias.blocos.filter(b => b in blocos).concat(Object.keys(blocos).filter(b => !Preferencias.blocos.includes(b)))

        function moverAntes(id) {
            const o = ordem.slice();
            const i = o.indexOf(id);
            o.splice(i, 1);
            o.splice(i === 0 ? o.length : i - 1, 0, id);
            Preferencias.blocos = o;
        }

        anchors {
            bottom: !Preferencias.barraTopo
            top: Preferencias.barraTopo
            right: true
        }
        margins {
            bottom: 12
            top: 12
            right: 12
        }
        implicitWidth: 360
        implicitHeight: coluna.implicitHeight + 32
        color: "transparent"
        WlrLayershell.namespace: "cxos-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        HyprlandFocusGrab {
            windows: [janela]
            active: true
            onCleared: rapidas.active = false
        }

        PwObjectTracker {
            objects: janela.saidas
        }

        Process {
            running: true
            command: ["brightnessctl", "-m", "-c", "backlight"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const p = text.split(",");
                    janela.brilho = p.length > 3 ? parseInt(p[3]) : -1;
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: Tema.raioDialogo
            color: Tema.vidro
            border.color: Tema.linha
            focus: true
            Keys.onEscapePressed: rapidas.active = false

            ColumnLayout {
                id: coluna

                x: 16
                y: 16
                width: parent.width - 32
                spacing: 12

                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    columnSpacing: 8
                    rowSpacing: 8

                    Repeater {
                        model: janela.ordem

                        Rectangle {
                            id: bloco

                            required property string modelData
                            readonly property var dados: janela.blocos[modelData]

                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            implicitHeight: 64 * Tema.densidade
                            radius: Tema.raio
                            color: dados.ligado ? Tema.destaque : Tema.cartao
                            // O foco tem de aparecer: no bloco ligado (claro) o anel é escuro.
                            border.color: activeFocus ? (dados.ligado ? Tema.destaqueContraste : Tema.foco) : janela.organizando ? Tema.destaque : Tema.linha

                            Accessible.role: Accessible.Button
                            Accessible.name: dados.nome
                            Accessible.checked: dados.ligado

                            // Também pelo teclado: Tab chega, Espaço ou Enter liga e desliga.
                            activeFocusOnTab: true
                            border.width: activeFocus ? 2 : 1
                            function acionar() {
                                if (janela.organizando)
                                    janela.moverAntes(modelData);
                                else if (dados.pode)
                                    dados.fazer();
                            }
                            Keys.onSpacePressed: acionar()
                            Keys.onReturnPressed: acionar()
                            Keys.onEnterPressed: acionar()

                            Column {
                                anchors.centerIn: parent
                                spacing: 2

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: janela.organizando ? "arrow_back" : bloco.dados.simbolo
                                    color: bloco.dados.ligado ? Tema.destaqueContraste : bloco.dados.pode ? Tema.texto : Tema.textoInativo
                                    font.family: Tema.simbolos
                                    font.variableAxes: Tema.eixosSimbolos
                                    font.pixelSize: 20
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: bloco.dados.nome
                                    color: bloco.dados.ligado ? Tema.destaqueContraste : bloco.dados.pode ? Tema.texto : Tema.textoInativo
                                    font.family: Tema.fonte.family
                                    font.pixelSize: 12
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: bloco.acionar()
                            }
                        }
                    }
                }

                RowLayout {
                    visible: janela.som !== null

                    Botao {
                        simbolo: janela.som?.muted ? "volume_off" : "volume_up"
                        Accessible.name: qsTr("Silenciar")
                        onClicado: janela.som.muted = !janela.som.muted
                    }

                    Deslizante {
                        Layout.fillWidth: true
                        value: janela.som?.volume ?? 0
                        onMoved: janela.som.volume = value
                        Accessible.name: qsTr("Volume")
                    }
                }

                RowLayout {
                    visible: janela.brilho >= 0

                    Botao {
                        simbolo: "brightness_6"
                        Accessible.name: qsTr("Brilho")
                    }

                    Deslizante {
                        Layout.fillWidth: true
                        from: 1
                        to: 100
                        value: janela.brilho
                        onMoved: {
                            janela.brilho = value;
                            Quickshell.execDetached(["brightnessctl", "-c", "backlight", "set", `${Math.round(value)}%`]);
                        }
                        Accessible.name: qsTr("Brilho")
                    }
                }

                Escolha {
                    Layout.fillWidth: true
                    visible: janela.saidas.length > 1
                    model: janela.saidas.map(n => n.description || n.name)
                    atual: janela.saidas.indexOf(Pipewire.defaultAudioSink)
                    onActivated: i => Pipewire.preferredDefaultAudioSink = janela.saidas[i]
                    Accessible.name: qsTr("Saída de som")
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: janela.tocando !== null

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: janela.tocando?.trackTitle || janela.tocando?.identity || ""
                            textFormat: Text.PlainText
                            color: Tema.texto
                            font: Tema.fonte
                        }

                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: janela.tocando?.trackArtist ?? ""
                            textFormat: Text.PlainText
                            color: Tema.textoFraco
                            font.family: Tema.fonte.family
                            font.pixelSize: 12
                        }
                    }

                    Botao {
                        visible: janela.tocando?.canGoPrevious ?? false
                        simbolo: "skip_previous"
                        Accessible.name: qsTr("Anterior")
                        onClicado: janela.tocando.previous()
                    }

                    Botao {
                        simbolo: janela.tocando?.isPlaying ? "pause" : "play_arrow"
                        Accessible.name: qsTr("Tocar ou pausar")
                        onClicado: janela.tocando.togglePlaying()
                    }

                    Botao {
                        visible: janela.tocando?.canGoNext ?? false
                        simbolo: "skip_next"
                        Accessible.name: qsTr("Próxima")
                        onClicado: janela.tocando.next()
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        visible: janela.bateria?.isLaptopBattery ?? false
                        text: qsTr("Bateria %1%").arg(Math.round((janela.bateria?.percentage ?? 0) * 100))
                        color: Tema.textoFraco
                        font: Tema.fonte
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Botao {
                        rotulo: janela.organizando ? qsTr("Pronto") : qsTr("Organizar")
                        onClicado: janela.organizando = !janela.organizando
                    }

                    Botao {
                        simbolo: "settings"
                        Accessible.name: qsTr("Ajustes")
                        onClicado: {
                            rapidas.active = false;
                            rapidas.ajustes.abrir("sistema");
                        }
                    }
                }
            }
        }
    }
}
