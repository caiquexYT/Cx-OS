//@ pragma Env QS_CRASHREPORT_URL=https://github.com/caiquexYT/Cx-OS/issues/new
//@ pragma DefaultEnv QS_NO_RELOAD_POPUP=1
//@ pragma DefaultEnv QS_DROP_EXPENSIVE_FONTS=1
//@ pragma IconTheme Papirus

// Interface leve do Cx OS (D24): papel de parede, barra de tarefas, menu de apps, troca de
// janelas, notificações, bloqueio de tela, ajustes, autorização e boas-vindas.
// Substitui aos poucos a interface herdada (shell.qml).
import QtQuick
import Quickshell
import qs.cx

ShellRoot {
    Variants {
        model: Quickshell.screens

        Scope {
            id: tela

            required property ShellScreen modelData

            Papel { screen: tela.modelData }
            Barra { screen: tela.modelData; menu: menuApps; ajustes: janelaAjustes }
        }
    }

    Menu { id: menuApps; bloqueio: telaBloqueio }
    Bloqueio { id: telaBloqueio }
    Avisos {}
    Alternador { id: trocador }
    Ajustes { id: janelaAjustes }
    Autorizacao {}
    BoasVindas { id: primeiraVez }
    Atalhos { menu: menuApps; bloqueio: telaBloqueio; alternador: trocador; ajustes: janelaAjustes; boasVindas: primeiraVez }
}
