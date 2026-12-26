// Procurar e instalar atualizações sem terminal. A senha é pedida pelo diálogo de autorização.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

Pagina {
    id: pagina

    property var lista: []
    property string mensagem: qsTr("Clique em Procurar para ver o que há de novo.")
    property string registro
    property bool temRelatorio: false
    readonly property string relatorio: `${Quickshell.env("HOME")}/.local/state/cxos/migracao.txt`

    function anotar(linha) {
        registro = (registro + linha + "\n").split("\n").slice(-200).join("\n");
    }

    titulo: qsTr("Atualizações")

    Process {
        id: procurar

        command: ["checkupdates", "--nocolor"]
        stdout: StdioCollector {
            id: saida
        }
        onExited: codigo => {
            pagina.lista = codigo === 0 ? saida.text.trim().split("\n") : [];
            pagina.mensagem = codigo === 0 ? qsTr("%1 pacotes para atualizar.").arg(pagina.lista.length) : codigo === 2 ? qsTr("O sistema está em dia.") : qsTr("Não foi possível procurar. Verifique a internet.");
        }
    }

    Process {
        id: atualizar

        command: ["pkexec", "pacman", "-Syu", "--noconfirm", "--noprogressbar"]
        stdout: SplitParser {
            onRead: linha => pagina.anotar(linha)
        }
        stderr: SplitParser {
            onRead: linha => pagina.anotar(linha)
        }
        onExited: codigo => {
            pagina.mensagem = codigo === 0 ? qsTr("Atualizado. Reinicie para usar as novidades.") : codigo === 126 || codigo === 127 ? qsTr("Atualização cancelada.") : /'hyprland=[^\n]*cxos-desktop/.test(pagina.registro) ? qsTr("A base lançou uma versão nova que o Cx OS ainda está preparando. Nada foi alterado; tente de novo amanhã.") : qsTr("A atualização falhou. Nada deve ser desligado agora; veja os detalhes abaixo.");
            if (codigo === 0)
                pagina.lista = [];
        }
    }

    Linha {
        nome: atualizar.running ? qsTr("Atualizando… não desligue o computador.") : procurar.running ? qsTr("Procurando…") : pagina.mensagem

        Acao {
            enabled: !procurar.running && !atualizar.running
            text: qsTr("Procurar")
            onClicked: procurar.running = true
        }

        Acao {
            visible: pagina.lista.length > 0
            enabled: !atualizar.running
            text: qsTr("Atualizar agora")
            onClicked: {
                pagina.registro = "";
                atualizar.running = true;
            }
        }
    }

    FileView {
        path: pagina.relatorio
        printErrors: false
        onLoaded: pagina.temRelatorio = true
    }

    Linha {
        visible: pagina.temRelatorio
        nome: qsTr("O que a última atualização mudou na sua configuração")

        Acao {
            text: qsTr("Abrir relatório")
            onClicked: Quickshell.execDetached(["xdg-open", pagina.relatorio])
        }
    }

    Copias {}

    Text {
        Layout.fillWidth: true
        Layout.topMargin: 12
        text: pagina.registro || pagina.lista.join("\n")
        textFormat: Text.PlainText
        wrapMode: Text.WrapAnywhere
        color: Tema.textoFraco
        font.family: "monospace"
        font.pixelSize: 11
    }
}
