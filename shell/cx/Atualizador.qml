pragma Singleton
// M-18: a instalação de atualizações mora aqui, e não na página dos Ajustes. Fechar a janela não pode
// cortar o pacman no meio, e a barra mostra que ela está em andamento.
// shortcut: se a interface reiniciar durante a instalação, ela termina, mas o sinal na barra some.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: raiz

    readonly property bool emAndamento: atualizar.running
    property string oQue // "sistema" ou "nvidia"
    property string registro
    property string resultado
    property bool terminou: false // deu certo
    readonly property string arquivo: `${Quickshell.env("HOME")}/.local/state/cxos/atualizacao.log`

    function resumo(n, seguranca) {
        const total = n === 1 ? qsTr("Há 1 atualização para instalar.") : qsTr("Há %1 atualizações para instalar.").arg(n);
        return seguranca === 0 ? total : total + " " + (seguranca === 1 ? qsTr("1 corrige falha de segurança.") : qsTr("%1 corrigem falhas de segurança.").arg(seguranca));
    }

    function limpar() {
        if (emAndamento)
            return;
        registro = "";
        resultado = "";
        terminou = false;
    }

    function instalar(comando, nome) {
        if (emAndamento)
            return;
        limpar();
        oQue = nome;
        // A saída vai para um arquivo, e não para um cano da interface: se a interface cair ou reiniciar,
        // o pacman continua e termina. O "tail" do fim só entrega o registro depois de ele acabar.
        atualizar.command = ["sh", "-c", "f=$0; mkdir -p \"${f%/*}\"; setsid -f -w \"$@\" >\"$f\" 2>&1; c=$?; tail -n 200 \"$f\"; exit $c", arquivo].concat(comando);
        atualizar.running = true;
    }

    function sistema() {
        instalar(["pkexec", "/usr/lib/cxos/pacman", "-Syu", "--noconfirm", "--noprogressbar"], "sistema");
    }

    Process {
        id: atualizar

        stdout: StdioCollector {
            id: saida
        }
        onExited: codigo => {
            raiz.registro = saida.text;
            raiz.terminou = codigo === 0;
            raiz.resultado = codigo === 0 ? qsTr("Atualizado. Reinicie para usar as novidades.") : codigo === 126 || codigo === 127 ? qsTr("Atualização cancelada.") : /'hyprland=[^\n]*cxos-desktop/.test(raiz.registro) ? qsTr("A base lançou uma versão nova que o Cx OS ainda está preparando. Nada foi alterado; tente de novo amanhã.") : qsTr("A atualização falhou. Nada deve ser desligado agora; veja os detalhes em Ajustes > Atualizações.");
            Quickshell.execDetached(["notify-send", "-a", "Cx OS", qsTr("Atualizações"), raiz.resultado]);
        }
    }

    // Aviso opcional: ligado, procura uma vez por dia (checkupdates, sem senha) e só avisa; nunca instala.
    Timer {
        interval: 60000 // a rede já subiu depois da entrada; em seguida, olha a cada hora se passou um dia
        repeat: true
        running: Preferencias.avisarAtualizacoes
        onRunningChanged: if (!running) interval = 60000
        onTriggered: {
            interval = 3600000;
            if (Date.now() - Preferencias.ultimaProcura >= 86400000)
                diaria.running = true;
        }
    }

    Process {
        id: diaria

        command: ["/usr/lib/cxos/procurar"]
        stdout: StdioCollector {
            id: achadas
        }
        onExited: codigo => {
            if (codigo !== 0 && codigo !== 2)
                return; // sem internet: tenta de novo em uma hora
            Preferencias.ultimaProcura = Date.now();
            if (codigo !== 0)
                return;
            const linhas = achadas.text.trim().split("\n");
            const seguranca = linhas.filter(l => l.startsWith("SEGURANCA ")).length;
            Quickshell.execDetached(["notify-send", "-a", "Cx OS", "-u", seguranca ? "critical" : "normal", qsTr("Atualizações"), raiz.resumo(linhas.length - seguranca, seguranca) + " " + qsTr("Abra Ajustes > Atualizações.")]);
        }
    }

    // O registro ao vivo, para a página.
    Process {
        id: espiar

        command: ["tail", "-n", "200", raiz.arquivo]
        stdout: StdioCollector {
            onStreamFinished: if (raiz.emAndamento) raiz.registro = text
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: raiz.emAndamento
        onTriggered: espiar.running = true
    }

    IpcHandler {
        function instalar(): void {
            raiz.sistema();
        }

        target: "atualizacoes"
    }
}
