//@ pragma Env QS_CRASHREPORT_URL=https://github.com/caiquexYT/Cx-OS/issues/new
//@ pragma DefaultEnv QS_NO_RELOAD_POPUP=1
//@ pragma DefaultEnv QS_DROP_EXPENSIVE_FONTS=1
//@ pragma IconTheme Adwaita

// Interface leve do Cx OS (D24): papel de parede, barra de tarefas, menu de apps,
// notificações e bloqueio de tela.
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
            Barra { screen: tela.modelData; menu: menu }
        }
    }

    Menu { id: menu; bloqueio: telaBloqueio }
    Bloqueio { id: telaBloqueio }
    Avisos {}
    Alternador { id: alternador }
    Atalhos { menu: menu; bloqueio: telaBloqueio; alternador: alternador }
}
