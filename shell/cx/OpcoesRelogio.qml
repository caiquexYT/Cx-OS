// Todas as opções do dia e hora da área de trabalho: o mesmo quadro no botão direito e nos Ajustes.
import QtQuick
import QtQuick.Layouts
import qs.cx
import qs.cx.ajustes

ColumnLayout {
    id: opcoes

    spacing: 0

    signal ocultado

    // Nome em cima e botões embaixo, para caber no painel estreito.
    component Botoes: ColumnLayout {
        id: botoes

        property string nome
        property var valores
        property var nomes
        property string valor
        signal escolhido(string v)

        Layout.fillWidth: true
        Layout.topMargin: 8
        spacing: 6

        Text {
            text: botoes.nome
            color: Tema.texto
            font: Tema.fonte
        }

        Flow {
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: botoes.valores

                Acao {
                    required property string modelData
                    required property int index

                    text: botoes.nomes[index]
                    highlighted: botoes.valor === modelData
                    onClicked: botoes.escolhido(modelData)
                }
            }
        }
    }

    component Faixa: Linha {
        id: faixa

        property real de
        property real ate
        property real valor
        signal mudou(real v)

        Deslizante {
            implicitWidth: 180
            from: faixa.de
            to: faixa.ate
            value: faixa.valor
            stepSize: 0.05
            onMoved: faixa.mudou(value)
            Accessible.name: faixa.nome
        }
    }

    Secao {
        Layout.topMargin: 0
        text: qsTr("Mostrar")
    }

    // Botões que ligam e desligam: cabem em duas linhas e o painel aparece inteiro.
    Flow {
        Layout.fillWidth: true
        spacing: 6

        Repeater {
            model: [["relogioDia", qsTr("Dia da semana")], ["relogioData", qsTr("Data")], ["relogioHora", qsTr("Hora")], ["relogioSegundos", qsTr("Segundos")]]

            Acao {
                required property var modelData

                text: modelData[1]
                highlighted: Preferencias[modelData[0]]
                onClicked: Preferencias[modelData[0]] = !highlighted
                Accessible.checkable: true
                Accessible.checked: highlighted
            }
        }
    }

    Botoes {
        nome: qsTr("Formato da hora")
        valores: ["24", "12"]
        nomes: [qsTr("24 horas"), qsTr("12 horas")]
        valor: Preferencias.relogio12h ? "12" : "24"
        onEscolhido: v => Preferencias.relogio12h = v === "12"
    }

    Secao {
        text: qsTr("Aparência")
    }

    Botoes {
        nome: qsTr("Letras")
        valores: ["tracado", "fina", "forte", "mono"]
        nomes: [qsTr("Traçadas"), qsTr("Finas"), qsTr("Fortes"), qsTr("De máquina")]
        valor: Preferencias.relogioEstilo
        onEscolhido: v => Preferencias.relogioEstilo = v
    }

    Faixa {
        nome: qsTr("Tamanho")
        de: 0.6
        ate: 1.8
        valor: Preferencias.relogioTamanho
        onMudou: v => Preferencias.relogioTamanho = v
    }

    Faixa {
        nome: qsTr("Opacidade")
        de: 0.25
        ate: 1
        valor: Preferencias.relogioOpacidade
        onMudou: v => Preferencias.relogioOpacidade = v
    }

    Liga {
        nome: qsTr("Sombra")
        ligado: Preferencias.relogioSombra
        onMudou: v => Preferencias.relogioSombra = v
    }

    Text {
        Layout.topMargin: 8
        Layout.bottomMargin: 6
        text: qsTr("Cor")
        color: Tema.texto
        font: Tema.fonte
    }

    EscolhaDeCor {
        Layout.alignment: Qt.AlignRight
        valor: Preferencias.corTexto
        opcoes: [["#ffffff", qsTr("Branco")], ["#111216", qsTr("Preto")]].concat(Preferencias.destaques.slice(1, 5).map(d => [d[0], d[2]]))
        onEscolhido: cor => Preferencias.corTexto = cor
    }

    Secao {
        text: qsTr("Posição")
    }

    Liga {
        nome: qsTr("Travar no lugar")
        detalhe: qsTr("Destravado, arraste com o botão esquerdo.")
        ligado: Preferencias.relogioTravado
        onMudou: v => Preferencias.relogioTravado = v
    }

    Flow {
        Layout.fillWidth: true
        Layout.topMargin: 10
        spacing: 8

        Acao {
            text: qsTr("Centralizar")
            onClicked: {
                Preferencias.relogioX = 0.5;
                Preferencias.relogioY = 0.37;
            }
        }

        Acao {
            text: qsTr("Voltar ao padrão")
            onClicked: Preferencias.restaurarRelogio()
        }

        Acao {
            flat: true
            text: qsTr("Ocultar")
            onClicked: {
                Preferencias.mostrarDiaHora = false;
                opcoes.ocultado();
            }
        }
    }

    Text {
        Layout.fillWidth: true
        Layout.topMargin: 8
        text: qsTr("Se ocultar, volte em Ajustes > Aparência.")
        wrapMode: Text.Wrap
        color: Tema.textoFraco
        font.family: Tema.fonte.family
        font.pixelSize: 12
    }
}
