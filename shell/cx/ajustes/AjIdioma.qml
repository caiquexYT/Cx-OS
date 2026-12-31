import QtQuick
import Quickshell
import qs.cx

Pagina {
    id: pagina

    readonly property var idiomas: instalados.texto.split("\n").filter(l => l && l !== "C.UTF-8")
    readonly property var nomes: ({ "pt_BR.UTF-8": "Português (Brasil)", "en_US.UTF-8": "English (US)", "es_ES.UTF-8": "Español (España)" })

    titulo: qsTr("Idioma e região")

    Comando {
        id: instalados

        command: ["localectl", "list-locales"]
    }

    Comando {
        id: atual

        command: ["sh", "-c", "sed -n 's/^LANG=//p' /etc/locale.conf"]
    }

    Acionar {
        id: acao

        onFeito: atual.repetir()
    }

    Opcao {
        nome: qsTr("Idioma e formatos")
        detalhe: acao.resultado || qsTr("Vale para os apps depois de sair e entrar. As telas do Cx OS existem em português, inglês e espanhol.")
        alerta: acao.falhou
        valores: pagina.idiomas
        nomes: pagina.idiomas.map(i => pagina.nomes[i] ?? i)
        valor: atual.texto
        onEscolhido: v => acao.rodar(["localectl", "set-locale", `LANG=${v}`])
    }
}
