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
    property bool temRelatorio: false
    readonly property string relatorio: `${Quickshell.env("HOME")}/.local/state/cxos/migracao.txt`

    titulo: qsTr("Atualizações")

    Process {
        id: procurar

        command: ["checkupdates", "--nocolor"]
        stdout: StdioCollector {
            id: saida
        }
        onExited: codigo => {
            pagina.lista = codigo === 0 ? saida.text.trim().split("\n") : [];
            pagina.mensagem = codigo === 0 ? (pagina.lista.length === 1 ? qsTr("Há 1 atualização para instalar.") : qsTr("Há %1 atualizações para instalar.").arg(pagina.lista.length)) : codigo === 2 ? qsTr("O sistema está em dia.") : qsTr("Não foi possível procurar. Verifique a internet.");
        }
    }

    Linha {
        nome: Atualizador.emAndamento ? qsTr("Atualizando… não desligue o computador.") : procurar.running ? qsTr("Procurando…") : Atualizador.resultado || pagina.mensagem

        Acao {
            enabled: !procurar.running && !Atualizador.emAndamento
            text: qsTr("Procurar")
            onClicked: {
                Atualizador.limpar();
                procurar.running = true;
            }
        }

        Acao {
            visible: pagina.lista.length > 0 && !Atualizador.terminou
            enabled: !Atualizador.emAndamento
            text: qsTr("Atualizar agora")
            onClicked: {
                Atualizador.sistema();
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
        text: Atualizador.emAndamento ? Atualizador.registro : Atualizador.registro || pagina.lista.join("\n")
        textFormat: Text.PlainText
        wrapMode: Text.WrapAnywhere
        color: Tema.textoFraco
        font.family: "monospace"
        font.pixelSize: 11
    }
}
