import QtQuick
import qs.cx

Pagina {
    id: pagina

    readonly property var layouts: ["br", "us:intl", "us", "pt", "latam", "es", "fr", "de", "gb", "it", "ca", "ch", "be", "pl", "se", "no", "dk", "fi", "tr"]

    titulo: qsTr("Teclado")

    Acionar {
        id: sistema
    }

    Opcao {
        nome: qsTr("Layout do teclado")
        valores: pagina.layouts
        nomes: [qsTr("Português (Brasil, ABNT2)"), qsTr("Inglês internacional (acentos)"), qsTr("Inglês (EUA)"), qsTr("Português (Portugal)"), qsTr("Espanhol (América Latina)"), qsTr("Espanhol (Espanha)"), qsTr("Francês"), qsTr("Alemão"), qsTr("Inglês (Reino Unido)"), qsTr("Italiano"), qsTr("Canadense"), qsTr("Suíço"), qsTr("Belga"), qsTr("Polonês"), qsTr("Sueco"), qsTr("Norueguês"), qsTr("Dinamarquês"), qsTr("Finlandês"), qsTr("Turco")]
        valor: Preferencias.teclado
        onEscolhido: v => {
            Preferencias.teclado = v;
            Preferencias.aplicarHyprland();
        }
    }

    Linha {
        nome: qsTr("Usar este layout também na tela de entrada")
        detalhe: sistema.resultado
        alerta: sistema.falhou

        Acao {
            text: qsTr("Aplicar")
            onClicked: {
                const [layout, variante] = Preferencias.teclado.split(":");
                sistema.rodar(["localectl", "set-x11-keymap", layout, "", variante ?? ""]);
            }
        }
    }

    Opcao {
        nome: qsTr("Demora para repetir a tecla")
        valores: [250, 400, 600, 900]
        nomes: [qsTr("Curta"), qsTr("Média"), qsTr("Normal"), qsTr("Longa")]
        valor: Preferencias.entrada.repetirAtraso ?? 600
        onEscolhido: v => Preferencias.mudarEntrada({ repetirAtraso: v })
    }

    Opcao {
        nome: qsTr("Velocidade da repetição")
        valores: [15, 25, 35, 50]
        nomes: [qsTr("Lenta"), qsTr("Normal"), qsTr("Rápida"), qsTr("Muito rápida")]
        valor: Preferencias.entrada.repetirTaxa ?? 25
        onEscolhido: v => Preferencias.mudarEntrada({ repetirTaxa: v })
    }

    Liga {
        nome: qsTr("Num Lock ligado ao entrar")
        ligado: Preferencias.entrada.numlock ?? false
        onMudou: v => Preferencias.mudarEntrada({ numlock: v })
    }

    Linha {
        nome: qsTr("Teste aqui")

        Campo {
            implicitWidth: 240
            placeholderText: qsTr("Digite para conferir o teclado")
        }
    }
}
