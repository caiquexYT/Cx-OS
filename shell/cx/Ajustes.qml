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
            { id: "sistema", icone: "computer", cor: "#5b6472", nome: qsTr("Sistema"), pagina: sistema },
            { id: "tela", icone: "desktop_windows", cor: "#2f6bd8", nome: qsTr("Tela"), pagina: tela },
            { id: "som", icone: "volume_up", cor: "#d4546a", nome: qsTr("Som"), pagina: som },
            { id: "rede", icone: "wifi", cor: "#1d9a8a", nome: qsTr("Rede"), pagina: rede },
            { id: "bluetooth", icone: "bluetooth", cor: "#3b7ddd", nome: qsTr("Bluetooth"), pagina: bluetooth },
            { id: "energia", icone: "battery_full", cor: "#3f9d4c", nome: qsTr("Energia"), pagina: energia },
            { id: "aparencia", icone: "palette", cor: "#8a5bd1", nome: qsTr("Aparência"), pagina: aparencia },
            { id: "atalhos", icone: "keyboard", cor: "#6b7280", nome: qsTr("Atalhos"), pagina: atalhos },
            { id: "apps", icone: "apps", cor: "#d98a2b", nome: qsTr("Apps padrão"), pagina: apps },
            { id: "atualizacoes", icone: "update", cor: "#2b8fb8", nome: qsTr("Atualizações"), pagina: atualizacoes },
            { id: "sobre", icone: "info", cor: "#64748b", nome: qsTr("Sobre"), pagina: sobre }
        ]

        title: qsTr("Ajustes")
        implicitWidth: 960
        implicitHeight: 660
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

                Rectangle {
                    Layout.preferredWidth: 240
                    Layout.fillHeight: true
                    color: Tema.lateral

                    Campo {
                        id: busca

                        x: 12
                        y: 12
                        width: parent.width - 24
                        placeholderText: qsTr("Procurar um ajuste")
                        onAccepted: {
                            if (lista.model.length > 0)
                                ajustes.secao = lista.model[0].id;
                        }
                    }

                    ListView {
                        id: lista

                        // Sem acentos: "aparencia" acha "Aparência".
                        function simples(texto) {
                            return texto.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
                        }

                        anchors.fill: parent
                        anchors.margins: 8
                        anchors.topMargin: 58
                        clip: true
                        spacing: 2
                        model: janela.secoes.filter(s => simples(s.nome).includes(simples(busca.text)))
                        boundsBehavior: Flickable.StopAtBounds

                        delegate: Rectangle {
                            id: item

                            required property var modelData

                            width: ListView.view.width
                            height: 38
                            radius: Tema.raio
                            color: ajustes.secao === modelData.id ? Tema.selecao : toque.containsMouse ? Tema.fundoAlto : "transparent"

                            Rectangle {
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: 24
                                height: 24
                                radius: 6
                                color: item.modelData.cor

                                Text {
                                    anchors.centerIn: parent
                                    text: item.modelData.icone
                                    color: "#ffffff"
                                    font.family: "Material Symbols Outlined"
                                    font.pixelSize: 16
                                }
                            }

                            Text {
                                x: 46
                                anchors.verticalCenter: parent.verticalCenter
                                text: item.modelData.nome
                                color: Tema.texto
                                font.family: Tema.fonte.family
                                font.pixelSize: 13
                                font.weight: ajustes.secao === item.modelData.id ? Font.DemiBold : Font.Normal
                            }

                            MouseArea {
                                id: toque

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: ajustes.secao = item.modelData.id
                            }
                        }
                    }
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
