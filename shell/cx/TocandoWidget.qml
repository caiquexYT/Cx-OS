// O que está tocando (qualquer programa que fale MPRIS: navegador, player de música ou vídeo).
import QtQuick
import Quickshell.Services.Mpris
import qs.cx

Widget {
    id: cartao

    readonly property var musica: Mpris.players.values[0] ?? null
    // Só capa que já está no computador: nada é baixado.
    readonly property string capa: (musica?.trackArtUrl ?? "").startsWith("file://") ? musica.trackArtUrl : ""

    titulo: qsTr("Tocando agora")
    posX: Preferencias.musicaX
    posY: Preferencias.musicaY
    onSolto: (x, y) => {
        Preferencias.musicaX = x;
        Preferencias.musicaY = y;
    }

    Column {
        width: parent.width
        spacing: 8

        Row {
            spacing: 10

            Image {
                visible: cartao.capa !== ""
                source: cartao.capa
                width: 48
                height: 48
                sourceSize: Qt.size(96, 96)
                fillMode: Image.PreserveAspectCrop
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: cartao.width - 28 - (cartao.capa !== "" ? 58 : 0)
                spacing: 2

                Text {
                    width: parent.width
                    text: cartao.musica ? (cartao.musica.trackTitle || cartao.musica.identity) : qsTr("Nada tocando")
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: cartao.musica ? Tema.texto : Tema.textoFraco
                    font: Tema.fonte
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    text: cartao.musica?.trackArtist ?? ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Tema.textoFraco
                    font: Tema.fonte
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8

            Botao {
                simbolo: "skip_previous"
                nome: qsTr("Música anterior")
                enabled: cartao.musica?.canGoPrevious ?? false
                apagado: !enabled
                onClicado: cartao.musica.previous()
            }

            Botao {
                simbolo: cartao.musica?.isPlaying ? "pause" : "play_arrow"
                nome: qsTr("Tocar ou pausar")
                enabled: cartao.musica?.canTogglePlaying ?? false
                apagado: !enabled
                onClicado: cartao.musica.togglePlaying()
            }

            Botao {
                simbolo: "skip_next"
                nome: qsTr("Próxima música")
                enabled: cartao.musica?.canGoNext ?? false
                apagado: !enabled
                onClicado: cartao.musica.next()
            }
        }
    }
}
