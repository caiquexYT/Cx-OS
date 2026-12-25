import QtQuick
import qs.cx

Pagina {
    id: pagina

    function valor(chave, padrao) {
        return Preferencias.entrada[chave] ?? padrao;
    }

    titulo: qsTr("Mouse e touchpad")

    Linha {
        nome: qsTr("Velocidade do ponteiro")

        Deslizante {
            implicitWidth: 240
            from: -1
            to: 1
            value: pagina.valor("sensibilidade", 0)
            // Só aplica ao soltar, para não recarregar a configuração a cada movimento.
            onPressedChanged: {
                if (!pressed)
                    Preferencias.mudarEntrada({ sensibilidade: Math.round(value * 100) / 100 });
            }
        }
    }

    Liga {
        nome: qsTr("Melhorar a precisão do ponteiro")
        detalhe: qsTr("Movimentos rápidos levam o ponteiro mais longe.")
        ligado: pagina.valor("precisao", true)
        onMudou: v => Preferencias.mudarEntrada({ precisao: v })
    }

    Liga {
        nome: qsTr("Botão principal à direita (canhoto)")
        ligado: pagina.valor("canhoto", false)
        onMudou: v => Preferencias.mudarEntrada({ canhoto: v })
    }

    Liga {
        nome: qsTr("Inverter a rolagem da roda")
        ligado: pagina.valor("rolagemNatural", false)
        onMudou: v => Preferencias.mudarEntrada({ rolagemNatural: v })
    }

    Opcao {
        nome: qsTr("Velocidade da rolagem")
        valores: [0.5, 1, 1.5, 2, 3]
        nomes: [qsTr("Lenta"), qsTr("Normal"), qsTr("Um pouco rápida"), qsTr("Rápida"), qsTr("Muito rápida")]
        valor: pagina.valor("velocidadeRolagem", 1)
        onEscolhido: v => Preferencias.mudarEntrada({ velocidadeRolagem: v })
    }

    Secao {
        text: qsTr("Touchpad (notebooks)")
    }

    Liga {
        nome: qsTr("Tocar para clicar")
        ligado: pagina.valor("tocar", true)
        onMudou: v => Preferencias.mudarEntrada({ tocar: v })
    }

    Liga {
        nome: qsTr("Rolagem natural com dois dedos")
        detalhe: qsTr("O conteúdo acompanha os dedos.")
        ligado: pagina.valor("toqueNatural", true)
        onMudou: v => Preferencias.mudarEntrada({ toqueNatural: v })
    }

    Liga {
        nome: qsTr("Ignorar o touchpad enquanto digito")
        ligado: pagina.valor("semDigitar", true)
        onMudou: v => Preferencias.mudarEntrada({ semDigitar: v })
    }
}
