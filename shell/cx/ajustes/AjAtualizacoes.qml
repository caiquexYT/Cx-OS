// Atualizações sem terminal: o aviso com as quatro escolhas, o reinício, as falhas e a checagem diária.
// A senha é pedida pelo diálogo de autorização.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx
import "../Atualizacao.js" as Regra

Pagina {
    id: pagina

    property string registroFirmware
    property bool firmwareNovo: false
    property string mensagemFirmware: qsTr("Dock, SSD, sensores e outras peças que o fabricante publica.")
    property bool temRelatorio: false
    property bool verMudancas: Atualizador.terminou && Atualizador.oQue === "sistema"
    readonly property string relatorio: `${Quickshell.env("HOME")}/.local/state/cxos/migracao.txt`
    readonly property var partes: ({ nucleo: qsTr("o núcleo do sistema"), video: qsTr("o driver de vídeo"), firmware: qsTr("o firmware das peças"), janelas: qsTr("o programa das janelas"), base: qsTr("peças básicas do sistema") })
    readonly property string estadoBusca: Atualizador.busca === "ha" ? (Atualizador.lista.length === 1 ? qsTr("Há 1 atualização para instalar.") : qsTr("Há %1 atualizações para instalar.").arg(Atualizador.lista.length))
        : Atualizador.busca === "em-dia" ? qsTr("O sistema está em dia.") : Atualizador.busca === "erro" ? qsTr("Não foi possível procurar. Verifique a internet.") : qsTr("Clique em Procurar para ver o que há de novo.")

    function anotar(linha) {
        registroFirmware = (registroFirmware + linha + "\n").split("\n").slice(-200).join("\n");
    }

    titulo: qsTr("Atualizações")

    // Reinício: só quando a pessoa escolhe.
    Linha {
        visible: Atualizador.pendente !== null || Atualizador.voltado
        alerta: Atualizador.reinicio === "vencido"
        nome: Atualizador.voltado ? qsTr("Reinicie para terminar de voltar") : qsTr("Reinicie para terminar a atualização")
        detalhe: Atualizador.voltado ? qsTr("Até reiniciar, não instale nem atualize nada.")
            : qsTr("Só depois de reiniciar vale: %1. Nada reinicia sem você escolher.").arg(Atualizador.grupos.map(g => pagina.partes[g]).join(", "))
    }

    Flow {
        Layout.fillWidth: true
        Layout.topMargin: 8
        visible: Atualizador.pendente !== null || Atualizador.voltado
        spacing: 8

        Acao {
            highlighted: true
            text: qsTr("Reiniciar agora")
            onClicked: Atualizador.reiniciarAgora()
        }

        Acao {
            text: qsTr("À noite (23h)")
            visible: !Atualizador.voltado
            onClicked: Atualizador.reiniciarNoite()
        }

        Acao {
            text: qsTr("Quando eu desligar")
            visible: !Atualizador.voltado
            onClicked: Atualizador.aoDesligar()
        }
    }

    Linha {
        visible: Atualizador.interrompida && !Atualizador.emAndamento
        alerta: true
        nome: qsTr("A última atualização foi interrompida")
        detalhe: qsTr("O computador desligou no meio. Termine agora ou volte a uma cópia de antes, logo abaixo.")

        Acao {
            text: qsTr("Terminar a atualização")
            onClicked: Atualizador.sistema(false)
        }
    }

    Linha {
        visible: (Atualizador.estado.falha ?? "") !== "" && !Atualizador.emAndamento && !Atualizador.voltado
        alerta: true
        nome: qsTr("A última atualização não foi feita")
        detalhe: Atualizador.mensagem(Atualizador.estado.falha ?? "")

        Acao {
            text: qsTr("Tentar de novo")
            onClicked: Atualizador.sistema(false)
        }
    }

    // Versão nova do Cx OS: o aviso pergunta. A versão recusada não é perguntada de novo.
    readonly property bool perguntar: Atualizador.versao !== "" && Atualizador.versao !== Atualizador.estado.ignorada && !Atualizador.emAndamento

    Linha {
        visible: pagina.perguntar
        nome: qsTr("Há atualizações do Cx OS")
        detalhe: qsTr("Versão %1. Quer atualizar agora, mais tarde ou nunca?").arg(Atualizador.versao)
    }

    Flow {
        Layout.fillWidth: true
        Layout.topMargin: 8
        visible: pagina.perguntar
        spacing: 8

        Acao {
            highlighted: true
            text: qsTr("Atualizar agora")
            onClicked: Atualizador.sistema(false)
        }

        Acao {
            text: qsTr("Lembrar amanhã")
            onClicked: Atualizador.responder("amanha")
        }

        Acao {
            text: qsTr("Ver o que muda")
            onClicked: Atualizador.verNotas()
        }

        Acao {
            text: qsTr("Não atualizar")
            onClicked: Atualizador.responder("nao")
        }
    }

    Text {
        Layout.fillWidth: true
        Layout.topMargin: 12
        visible: Atualizador.notas !== ""
        text: Atualizador.notas
        Accessible.role: Accessible.StaticText // o leitor de tela lê as notas
        Accessible.name: text
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        color: Tema.texto
        font: Tema.fonte
    }

    Linha {
        nome: Atualizador.emAndamento ? qsTr("Atualizando… não desligue o computador.") : Atualizador.procurando ? qsTr("Procurando…") : (Atualizador.estado.falha ? "" : Atualizador.resultado) || pagina.estadoBusca // a falha já tem a sua linha

        Acao {
            enabled: !Atualizador.procurando && !Atualizador.emAndamento
            text: qsTr("Procurar")
            onClicked: {
                Atualizador.limpar();
                Atualizador.buscar(false);
            }
        }

        Acao {
            visible: Atualizador.lista.length > 0 && !pagina.perguntar
            enabled: !Atualizador.emAndamento
            text: qsTr("Atualizar agora")
            onClicked: Atualizador.sistema(false)
        }

        // Sem cópia (disco sem btrfs): só com a pessoa dizendo que aceita.
        Acao {
            visible: Atualizador.codigo === "sem-copia"
            text: qsTr("Atualizar mesmo assim")
            onClicked: Atualizador.sistema(true)
        }
    }

    Liga {
        nome: qsTr("Procurar atualizações todo dia")
        detalhe: qsTr("Desligado, o computador só procura quando você pede. Ligado, procura na hora escolhida e pergunta o que fazer.")
        ligado: Preferencias.atualizacaoDiaria
        onMudou: v => Preferencias.atualizacaoDiaria = v
    }

    Opcao {
        visible: Preferencias.atualizacaoDiaria
        nome: qsTr("Hora de procurar")
        valores: Array.from({ length: 24 }, (_, h) => h)
        nomes: Array.from({ length: 24 }, (_, h) => `${h}:00`)
        valor: Preferencias.atualizacaoHora
        onEscolhido: h => Preferencias.atualizacaoHora = h
    }

    // O que a última atualização trouxe.
    Linha {
        visible: Atualizador.mudou.trim() !== ""
        nome: qsTr("O que mudou na última atualização")

        Acao {
            text: pagina.verMudancas ? qsTr("Esconder") : qsTr("Ver")
            onClicked: pagina.verMudancas = !pagina.verMudancas
        }
    }

    FileView {
        id: notasInstaladas

        path: "/usr/share/cxos/notas.txt"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
    }

    Text {
        Layout.fillWidth: true
        Layout.topMargin: 8
        visible: pagina.verMudancas && Atualizador.mudou.trim() !== ""
        text: [Regra.semRevisao(notasInstaladas.text()), Atualizador.mudou.trim()].filter(t => t).join("\n\n")
        Accessible.role: Accessible.StaticText
        Accessible.name: text
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        color: Tema.textoFraco
        font: Tema.fonte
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
        nome: qsTr("Firmware das peças")
        detalhe: firmware.running ? qsTr("Aguarde, sem desligar o computador…") : pagina.mensagemFirmware

        Acao {
            enabled: !firmware.running
            text: qsTr("Procurar firmware")
            onClicked: {
                pagina.registroFirmware = "";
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
        text: Atualizador.emAndamento ? Atualizador.registro : pagina.registroFirmware || Atualizador.registro || Atualizador.lista.join("\n")
        textFormat: Text.PlainText
        wrapMode: Text.WrapAnywhere
        color: Tema.textoFraco
        font.family: "monospace"
        font.pixelSize: 11
    }
}
