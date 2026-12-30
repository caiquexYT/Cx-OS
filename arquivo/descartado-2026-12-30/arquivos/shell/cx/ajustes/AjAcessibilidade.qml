import QtQuick
import Quickshell
import qs.cx

Pagina {
    titulo: qsTr("Acessibilidade")

    Opcao {
        nome: qsTr("Tamanho do texto nos apps")
        detalhe: qsTr("Para aumentar tudo, use o tamanho em Tela.")
        valores: [1, 1.25, 1.5, 1.75, 2]
        nomes: ["100%", "125%", "150%", "175%", "200%"]
        valor: Preferencias.textoEscala
        onEscolhido: v => {
            Preferencias.textoEscala = v;
            Preferencias.aplicarAcessibilidade();
        }
    }

    Opcao {
        nome: qsTr("Tamanho do ponteiro")
        valores: [24, 32, 48, 64]
        nomes: [qsTr("Normal"), qsTr("Médio"), qsTr("Grande"), qsTr("Muito grande")]
        valor: Preferencias.cursorTamanho
        onEscolhido: v => {
            Preferencias.cursorTamanho = v;
            Preferencias.aplicarAcessibilidade();
            Preferencias.aplicarHyprland();
        }
    }

    Liga {
        nome: qsTr("Alto contraste")
        ligado: Preferencias.altoContraste
        onMudou: v => {
            Preferencias.altoContraste = v;
            Preferencias.aplicarAcessibilidade();
        }
    }

    Liga {
        nome: qsTr("Reduzir movimento")
        ligado: Preferencias.reduzirMovimento
        onMudou: v => {
            Preferencias.movimento = v ? "reduzido" : "normal";
        }
    }

    Linha {
        nome: qsTr("Leitor de tela")
        detalhe: qsTr("Fala o que está na tela (Orca), Super + Alt + S. Com ele ligado, Super + Alt + O lê o texto de uma janela que ele não alcança.")

        Acao {
            text: qsTr("Ligar ou desligar")
            onClicked: Quickshell.execDetached(["cxos-leitor"])
        }
    }

    Linha {
        nome: qsTr("Lupa")
        detalhe: qsTr("Super com = aumenta, Super com - diminui e Super com Esc volta ao normal.")
    }

    Linha {
        nome: qsTr("Restaurar a acessibilidade")

        Acao {
            text: qsTr("Desfazer")
            enabled: Preferencias.anterior !== null
            onClicked: Preferencias.desfazer()
        }

        Acao {
            text: qsTr("Restaurar")
            onClicked: {
                Preferencias.anterior = Preferencias.atuais(Preferencias.acessibilidade);
                for (const c of Preferencias.acessibilidade)
                    Preferencias[c] = Preferencias.fabrica[c];
                Preferencias.aplicarAcessibilidade();
            }
        }
    }
}
