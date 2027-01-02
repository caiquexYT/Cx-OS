//@ pragma Env QS_CRASHREPORT_URL=https://github.com/caiquexYT/Cx-OS/issues/new
//@ pragma DefaultEnv QS_NO_RELOAD_POPUP=1
//@ pragma DefaultEnv QS_DROP_EXPENSIVE_FONTS=1
//@ pragma DefaultEnv QS_ICON_THEME=Papirus

// Interface leve do Cx OS (D24): papel de parede, barra de tarefas, menu de apps, troca de
// janelas, notificações, bloqueio de tela, ajustes, autorização e boas-vindas.
// Substitui aos poucos a interface herdada (shell.qml).
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import CxIdioma // traduções (distro/idioma)
import qs.cx
import qs.cx.captura

ShellRoot {
    // A cópia do sistema nunca se recarrega sozinha: uma atualização troca os arquivos no meio, e a interface
    // recarregava no meio dela e perdia o resultado (quem reabre é o reabrirInterface, no fim). A cópia da
    // pessoa (modo desenvolvedor) continua recarregando ao salvar.
    settings.watchFiles: !Quickshell.shellPath("cx.qml").startsWith("/etc/")

    Variants {
        model: Quickshell.screens

        Scope {
            id: tela

            required property ShellScreen modelData

            Papel { screen: tela.modelData; menuRelogio: menuDoRelogio; menu: menuApps }
            Barra { screen: tela.modelData; menu: menuApps; ajustes: janelaAjustes; rapidas: painelRapido; central: centralAvisos }
            // Depois da barra: com ela em cima, a faixa do notch fica logo abaixo.
            LazyLoader {
                active: NotchEventos.telas.includes(tela.modelData?.name ?? "") && (Preferencias.notch || NotchEventos.gravacao)

                Notch { monitor: tela.modelData }
            }
        }
    }

    Component.onCompleted: Som.entrada()

    // Avisa o /usr/lib/cxos/iniciar que a interface abriu com os ajustes aplicados. Sem este aviso
    // (ela travou ou fechou) ele tenta de novo e, na terceira vez, usa o modo seguro.
    Timer {
        interval: 1500
        running: Preferencias.pronto
        onTriggered: Quickshell.execDetached(["sh", "-c", "touch \"${XDG_RUNTIME_DIR:-/tmp}/cxos-pronto\""])
    }

    // Fechada, a Loja continua na memória; quando a janela dela some, pede para encerrar.
    readonly property bool lojaAberta: Hyprland.toplevels.values.some(t => t.wayland?.appId === "org.gnome.Software")
    onLojaAbertaChanged: {
        if (!lojaAberta)
            Quickshell.execDetached(["cxos", "loja-encerrar"]);
    }

    // Uma vez por sessão: a Loja passa a ver o Flathub e abrem os apps marcados em Ajustes > Ao ligar.
    Process {
        running: true
        command: ["sh", "-c", "m=\"$XDG_RUNTIME_DIR/cxos-inicio\"; [ -e \"$m\" ] && exit 1; touch \"$m\""]
        onExited: codigo => {
            if (codigo === 0)
                aoLigar.start();
        }
    }
    Timer {
        id: aoLigar

        interval: 4000
        onTriggered: {
            Quickshell.execDetached(["flatpak", "remote-add", "--user", "--if-not-exists", "flathub", "https://dl.flathub.org/repo/flathub.flatpakrepo"]);
            // M-18: disco quase cheio ou com defeito, conferido uma vez ao entrar.
            Quickshell.execDetached(["/usr/lib/cxos/disco"]);
            for (const id of Preferencias.inicio)
                DesktopEntries.byId(id)?.execute();
        }
    }

    Captura {
        id: capturaDeTela
        Component.onCompleted: NotchEventos.captura = { gravador: capturaDeTela.gravador, monitorAtual: () => capturaDeTela.monitorAtual() }
    }
    MenuRelogio { id: menuDoRelogio }
    Modelos { id: modelosVisuais; ajustes: janelaAjustes }
    MenuRapido { id: menuRapido; bloqueio: telaBloqueio; ajustes: janelaAjustes }
    Menu { id: menuApps; bloqueio: telaBloqueio; ajustes: janelaAjustes }

    // Histórico da área de transferência (Super+V): só quando a pessoa liga; fica neste computador.
    Process {
        running: Preferencias.historicoCopia
        command: ["wl-paste", "--watch", "cliphist", "-max-items", "30", "store"]
    }
    Bloqueio { id: telaBloqueio }

    // Atualização: "Ver o que muda" abre a página; a interface nova entra no lugar da antiga quando a
    // tela estiver destravada e sem gravação, e reabre a página que estava aberta.
    Connections {
        target: Atualizador

        function onAbrirPagina() {
            janelaAjustes.abrir("atualizacoes");
        }
    }
    Timer {
        interval: 3000
        repeat: true
        running: Atualizador.reabrirInterface
        onTriggered: {
            if (telaBloqueio.travado() || NotchEventos.gravandoAlgo)
                return;
            Atualizador.reabrirInterface = false;
            Quickshell.execDetached(["setsid", "-f", "sh", "-c", "[ \"$1\" != sim ] || touch \"$XDG_RUNTIME_DIR/cxos-reabrir-atualizacoes\"; sleep 1; hyprctl reload >/dev/null 2>&1; pkill -f \"qs -p $(cat \"$HOME/.local/state/cxos/interface\")\"; sleep 1; exec /usr/lib/cxos/iniciar", "sh", janelaAjustes.active ? "sim" : "nao"]);
        }
    }
    Process {
        running: true
        command: ["sh", "-c", "m=\"$XDG_RUNTIME_DIR/cxos-reabrir-atualizacoes\"; [ -e \"$m\" ] && rm -f \"$m\""]
        onExited: saiu => {
            if (saiu !== 0)
                return;
            Atualizador.oQue = "sistema";
            Atualizador.codigo = "ok";
            Atualizador.resultado = Atualizador.mensagem("ok");
            janelaAjustes.abrir("atualizacoes");
        }
    }
    Cantos {}
    Central { id: centralAvisos }
    Rapidas { id: painelRapido; ajustes: janelaAjustes }
    Copiados { id: historico }
    Alternador { id: trocador }
    Ajustes { id: janelaAjustes }
    Autorizacao {}
    ModoSeguro {}
    BoasVindas { id: primeiraVez }
    Compatibilidade { id: esteComputador }
    ProgramaWindows { id: programaDoWindows }
    Atalhos { menu: menuApps; bloqueio: telaBloqueio; alternador: trocador; ajustes: janelaAjustes; boasVindas: primeiraVez; compatibilidade: esteComputador; programaWindows: programaDoWindows; rapidas: painelRapido; central: centralAvisos; copiados: historico; menuRapido: menuRapido; modelos: modelosVisuais; captura: capturaDeTela }
}
