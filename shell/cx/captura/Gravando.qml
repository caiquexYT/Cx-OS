// Indicador que fica na tela enquanto grava: ponto vermelho, cronômetro e os controles.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.cx

LazyLoader {
    id: indicador

    required property var gravador

    active: gravador.estado !== "parado"

    PanelWindow {
        // Embaixo quando a região gravada ocupa o alto da tela, para não entrar no vídeo.
        readonly property bool embaixo: indicador.gravador.regiao.width > 0 && indicador.gravador.regiao.y - (screen?.y ?? 0) < 64

        anchors {
            top: !embaixo
            bottom: embaixo
        }
        margins {
            top: 8
            bottom: 64
        }
        exclusiveZone: 0
        implicitWidth: linha.implicitWidth + 20
        implicitHeight: 44
        color: "transparent"
        WlrLayershell.namespace: "cxos-gravando"
        WlrLayershell.layer: WlrLayer.Overlay

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Tema.superficie
            border.color: Tema.linha

            Row {
                id: linha

                anchors.centerIn: parent
                spacing: 6

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 10
                    height: 10
                    radius: 5
                    color: indicador.gravador.estado === "pausado" ? Tema.textoFraco : Tema.perigo
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: indicador.gravador.estado === "salvando" ? qsTr("Salvando…") : indicador.gravador.estado === "iniciando" ? qsTr("Começando…") : indicador.gravador.relogio(indicador.gravador.segundos)
                    color: Tema.texto
                    font.family: Tema.fonte.family
                    font.pixelSize: 14
                    font.features: ({ "tnum": 1 })
                    Accessible.role: Accessible.StaticText
                    Accessible.name: qsTr("Gravando há %1").arg(text)
                }

                Botao {
                    visible: indicador.gravador.ativo
                    simbolo: indicador.gravador.estado === "pausado" ? "play_arrow" : "pause"
                    nome: indicador.gravador.estado === "pausado" ? qsTr("Continuar") : qsTr("Pausar")
                    onClicado: indicador.gravador.pausarOuContinuar()
                }

                Botao {
                    visible: indicador.gravador.ativo
                    simbolo: "stop"
                    rotulo: qsTr("Parar")
                    onClicado: indicador.gravador.parar()
                }

                Botao {
                    visible: indicador.gravador.ativo && indicador.gravador.temSom
                    simbolo: indicador.gravador.microfone ? "mic" : "mic_off"
                    nome: indicador.gravador.microfone ? qsTr("Desligar o microfone") : qsTr("Ligar o microfone")
                    onClicado: indicador.gravador.alternarMicrofone()
                }

                Botao {
                    visible: indicador.gravador.ativo
                    simbolo: "delete"
                    nome: qsTr("Cancelar e apagar")
                    onClicado: indicador.gravador.cancelar()
                }
            }
        }
    }
}
