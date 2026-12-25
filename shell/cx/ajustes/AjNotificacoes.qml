import QtQuick
import Quickshell
import qs.cx

Pagina {
    titulo: qsTr("Notificações")

    Liga {
        nome: qsTr("Não incomodar")
        detalhe: qsTr("Os avisos chegam, mas não aparecem na tela.")
        ligado: Preferencias.naoPerturbe
        onMudou: v => Preferencias.naoPerturbe = v
    }

    Opcao {
        nome: qsTr("Tempo de cada aviso na tela")
        valores: [3, 6, 10, 20]
        nomes: valores.map(s => qsTr("%1 segundos").arg(s))
        valor: Preferencias.avisoSegundos
        onEscolhido: v => Preferencias.avisoSegundos = v
    }

    Linha {
        nome: qsTr("Aviso de teste")

        Acao {
            text: qsTr("Enviar")
            onClicked: Quickshell.execDetached(["notify-send", "Cx OS", qsTr("Este é um aviso de teste.")])
        }
    }
}
