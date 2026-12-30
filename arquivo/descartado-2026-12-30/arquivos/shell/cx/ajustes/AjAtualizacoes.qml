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
    property bool firmwareNovo: false
    property string mensagemFirmware: qsTr("Dock, SSD, sensores e outras peças que o fabricante publica.")
    property bool temRelatorio: false
    readonly property string relatorio: `${Quickshell.env("HOME")}/.local/state/cxos/migracao.txt`

    function anotar(linha) {
        registro = (registro + linha + "\n").split("\n").slice(-200).join("\n");
    }

    titulo: qsTr("Atualizações")

    Process {
        id: procurar

        command: ["/usr/lib/cxos/procurar"]
        stdout: StdioCollector {
            id: saida
        }
        onExited: codigo => {
            const linhas = codigo === 0 ? saida.text.trim().split("\n") : [];
            const seguranca = linhas.filter(l => l.startsWith("SEGURANCA "));
            pagina.lista = linhas.filter(l => !l.startsWith("SEGURANCA "));
            pagina.mensagem = codigo === 0 ? Atualizador.resumo(pagina.lista.length, seguranca.length) : codigo === 2 ? qsTr("O sistema está em dia.") : qsTr("Não foi possível procurar. Verifique a internet.");
        }
    }

    // Firmware de dock, SSD e sensores pelo serviço fwupd (catálogo dos fabricantes, o LVFS).
    Process {
        id: firmware

        property bool aplicar: false

        command: ["sh", "-c", aplicar ? "fwupdmgr update -y --no-reboot-check 2>&1" : "fwupdmgr refresh >/dev/null 2>&1; fwupdmgr get-updates --no-unreported-check 2>&1"]
        stdout: SplitParser {
            onRead: linha => pagina.anotar(linha)
        }
        onExited: codigo => {
            pagina.firmwareNovo = !aplicar && codigo === 0;
            pagina.mensagemFirmware = aplicar ? (codigo === 0 ? qsTr("Firmware atualizado. Reinicie para aplicar.") : qsTr("Não deu para atualizar o firmware."))
                : codigo === 0 ? qsTr("Há firmware novo. Veja os detalhes abaixo.") : codigo === 2 ? qsTr("Nenhuma atualização de firmware para este computador.") : qsTr("Não foi possível procurar. Verifique a internet.");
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
                pagina.registro = "";
                Atualizador.sistema();
            }
        }
    }

    Liga {
        nome: qsTr("Avisar quando houver atualização")
        detalhe: qsTr("Procura uma vez por dia e avisa. Não instala nada sozinho.")
        ligado: Preferencias.avisarAtualizacoes
        onMudou: valor => Preferencias.avisarAtualizacoes = valor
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

    Linha {
        nome: qsTr("Firmware das peças")
        detalhe: firmware.running ? qsTr("Aguarde, sem desligar o computador…") : pagina.mensagemFirmware

        Acao {
            enabled: !firmware.running
            text: qsTr("Procurar firmware")
            onClicked: {
                pagina.registro = "";
                firmware.aplicar = false;
                firmware.running = true;
            }
        }

        Acao {
            visible: pagina.firmwareNovo
            enabled: !firmware.running
            text: qsTr("Atualizar firmware")
            onClicked: {
                firmware.aplicar = true;
                firmware.running = true;
            }
        }
    }

    Copias {}

    Text {
        Layout.fillWidth: true
        Layout.topMargin: 12
        text: Atualizador.emAndamento ? Atualizador.registro : pagina.registro || Atualizador.registro || pagina.lista.join("\n")
        textFormat: Text.PlainText
        wrapMode: Text.WrapAnywhere
        color: Tema.textoFraco
        font.family: "monospace"
        font.pixelSize: 11
    }
}
