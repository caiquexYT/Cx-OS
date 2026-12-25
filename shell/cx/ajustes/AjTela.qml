import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.cx

Pagina {
    id: pagina

    property int brilho: -1 // sem controle de brilho (desktop ou VM)

    function salvar(nome, chave, valor) {
        const atual = Preferencias.telas[nome] ?? {};
        Preferencias.telas = Object.assign({}, Preferencias.telas, { [nome]: Object.assign({}, atual, { [chave]: valor }) });
        Preferencias.aplicarHyprland();
    }

    titulo: qsTr("Tela")
    Component.onCompleted: Hyprland.refreshMonitors()

    Process {
        running: true
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            onStreamFinished: {
                const campos = text.split("\n")[0].split(",");
                if (campos.length > 3)
                    pagina.brilho = parseInt(campos[3]);
            }
        }
    }

    Repeater {
        model: Hyprland.monitors

        Column {
            id: monitor

            required property var modelData
            readonly property var ipc: modelData.lastIpcObject
            readonly property var modos: [...new Set((ipc.availableModes ?? []).map(m => m.replace("Hz", "")))]
            readonly property var escalas: [1, 1.25, 1.5, 1.75, 2]

            Layout.fillWidth: true

            Linha {
                width: parent.width
                nome: qsTr("Resolução")
                detalhe: `${monitor.modelData.name} ${monitor.ipc.description ?? ""}`

                Escolha {
                    implicitWidth: 220
                    model: monitor.modos
                    currentIndex: monitor.modos.findIndex(m => m.startsWith(`${monitor.ipc.width}x${monitor.ipc.height}@${(monitor.ipc.refreshRate ?? 0).toFixed(2)}`))
                    onActivated: i => pagina.salvar(monitor.modelData.name, "modo", monitor.modos[i])
                }
            }

            Linha {
                width: parent.width
                nome: qsTr("Tamanho do texto e das janelas")

                Escolha {
                    implicitWidth: 220
                    model: monitor.escalas.map(e => `${Math.round(e * 100)}%`)
                    currentIndex: monitor.escalas.findIndex(e => Math.abs(e - (monitor.ipc.scale ?? 1)) < 0.01)
                    onActivated: i => pagina.salvar(monitor.modelData.name, "escala", monitor.escalas[i])
                }
            }

            Opcao {
                width: parent.width
                nome: qsTr("Orientação")
                valores: [0, 1, 2, 3]
                nomes: [qsTr("Paisagem"), qsTr("Retrato"), qsTr("Paisagem invertida"), qsTr("Retrato invertido")]
                valor: monitor.ipc.transform ?? 0
                onEscolhido: v => pagina.salvar(monitor.modelData.name, "giro", v)
            }
        }
    }

    Liga {
        nome: qsTr("Luz noturna")
        detalhe: qsTr("Cores mais quentes à noite.")
        ligado: Preferencias.luzNoturna
        onMudou: v => {
            Preferencias.luzNoturna = v;
            Preferencias.aplicarLuz();
        }
    }

    Opcao {
        visible: Preferencias.luzNoturna
        nome: qsTr("Intensidade da luz noturna")
        valores: [5000, 4500, 4000, 3300, 2700]
        nomes: [qsTr("Muito suave"), qsTr("Suave"), qsTr("Média"), qsTr("Forte"), qsTr("Muito forte")]
        valor: Preferencias.temperaturaNoturna
        onEscolhido: v => {
            Preferencias.temperaturaNoturna = v;
            Preferencias.aplicarLuz();
        }
    }

    Linha {
        visible: pagina.brilho >= 0
        nome: qsTr("Brilho")

        Deslizante {
            implicitWidth: 220
            from: 1
            to: 100
            value: pagina.brilho
            onPressedChanged: {
                if (!pressed)
                    Quickshell.execDetached(["brightnessctl", "-c", "backlight", "set", `${Math.round(value)}%`]);
            }
        }
    }
}
