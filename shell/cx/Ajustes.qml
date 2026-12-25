// A janela de Ajustes. Só existe enquanto está aberta.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import qs.cx
import qs.cx.ajustes

LazyLoader {
    id: ajustes

    property string secao: "sistema"

    function abrir(nome) {
        if (nome)
            secao = nome;
        active = true;
    }

    FloatingWindow {
        id: janela

        readonly property var secoes: [
            { id: "sistema", nome: qsTr("Sistema"), pagina: sistema },
            { id: "tela", nome: qsTr("Tela"), pagina: tela },
            { id: "som", nome: qsTr("Som"), pagina: som },
            { id: "rede", nome: qsTr("Rede"), pagina: rede },
            { id: "bluetooth", nome: qsTr("Bluetooth"), pagina: bluetooth },
            { id: "energia", nome: qsTr("Energia"), pagina: energia },
            { id: "aparencia", nome: qsTr("Aparência"), pagina: aparencia },
            { id: "atalhos", nome: qsTr("Atalhos"), pagina: atalhos },
            { id: "apps", nome: qsTr("Apps padrão"), pagina: apps },
            { id: "atualizacoes", nome: qsTr("Atualizações"), pagina: atualizacoes },
            { id: "sobre", nome: qsTr("Sobre"), pagina: sobre }
        ]

        title: qsTr("Ajustes")
        implicitWidth: 900
        implicitHeight: 620
        color: Tema.fundo
        onVisibleChanged: {
            if (!visible)
                ajustes.active = false;
        }

        Component { id: sistema; AjSistema {} }
        Component { id: tela; AjTela {} }
        Component { id: som; AjSom {} }
        Component { id: rede; AjRede {} }
        Component { id: bluetooth; AjBluetooth {} }
        Component { id: energia; AjEnergia {} }
        Component { id: aparencia; AjAparencia {} }
        Component { id: atalhos; AjAtalhos {} }
        Component { id: apps; AjApps {} }
        Component { id: atualizacoes; AjAtualizacoes {} }
        Component { id: sobre; AjSobre {} }

        Paleta {
            anchors.fill: parent

            RowLayout {
                anchors.fill: parent
                spacing: 0

                ListView {
                    Layout.preferredWidth: 200
                    Layout.fillHeight: true
                    Layout.margins: 8
                    model: janela.secoes
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Rectangle {
                        id: item

                        required property var modelData

                        width: ListView.view.width
                        height: 36
                        radius: Tema.raio
                        color: ajustes.secao === modelData.id || toque.containsMouse ? Tema.fundoAlto : "transparent"

                        Text {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: item.modelData.nome
                            color: Tema.texto
                            font: Tema.fonte
                        }

                        MouseArea {
                            id: toque

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: ajustes.secao = item.modelData.id
                        }
                    }
                }

                Rectangle {
                    Layout.fillHeight: true
                    implicitWidth: 1
                    color: Tema.linha
                }

                Loader {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    sourceComponent: (janela.secoes.find(s => s.id === ajustes.secao) ?? janela.secoes[0]).pagina
                }
            }
        }
    }
}
