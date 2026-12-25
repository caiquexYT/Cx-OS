import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.cx

Pagina {
    id: pagina

    readonly property var saidas: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var entradas: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)

    readonly property var tocando: Pipewire.nodes.values.filter(n => n.audio && n.isStream)

    titulo: qsTr("Som")

    PwObjectTracker {
        objects: pagina.saidas.concat(pagina.entradas, pagina.tocando)
    }

    Repeater {
        model: [
            { nome: qsTr("Saída"), volume: qsTr("Volume"), lista: pagina.saidas, atual: Pipewire.defaultAudioSink, chave: "preferredDefaultAudioSink" },
            { nome: qsTr("Microfone"), volume: qsTr("Volume do microfone"), lista: pagina.entradas, atual: Pipewire.defaultAudioSource, chave: "preferredDefaultAudioSource" }
        ]

        Column {
            id: grupo

            required property var modelData
            readonly property var som: modelData.atual?.audio ?? null

            Layout.fillWidth: true

            Linha {
                width: parent.width
                nome: grupo.modelData.nome
                detalhe: grupo.modelData.lista.length ? "" : qsTr("Nenhum dispositivo encontrado")

                Escolha {
                    visible: grupo.modelData.lista.length > 0
                    implicitWidth: 280
                    model: grupo.modelData.lista.map(n => n.description || n.name)
                    currentIndex: grupo.modelData.lista.indexOf(grupo.modelData.atual)
                    onActivated: i => Pipewire[grupo.modelData.chave] = grupo.modelData.lista[i]
                }
            }

            Linha {
                width: parent.width
                visible: grupo.som !== null
                nome: grupo.modelData.volume

                Deslizante {
                    implicitWidth: 220
                    value: grupo.som?.volume ?? 0
                    onMoved: grupo.som.volume = value
                }

                Chave {
                    text: qsTr("Ligado")
                    checked: !(grupo.som?.muted ?? false)
                    onToggled: grupo.som.muted = !checked
                }
            }
        }
    }

    Secao {
        visible: pagina.tocando.length > 0
        text: qsTr("Volume de cada app")
    }

    Repeater {
        model: pagina.tocando

        Linha {
            id: fluxo

            required property var modelData

            nome: modelData.properties["application.name"] || modelData.description || modelData.name

            Deslizante {
                implicitWidth: 220
                value: fluxo.modelData.audio?.volume ?? 0
                onMoved: fluxo.modelData.audio.volume = value
            }
        }
    }
}
