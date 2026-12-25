// Liga os atalhos do Hyprland (distro/hypr/hyprland.lua) e o comando `cxos` à interface.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.cx

Scope {
    id: root

    required property var menu
    required property var bloqueio
    required property var alternador
    required property var ajustes
    required property var boasVindas
    required property var compatibilidade
    required property var programaWindows
    required property var rapidas
    required property var central
    required property var copiados

    GlobalShortcut {
        appid: "cxos"
        name: "rapidas"
        description: qsTr("Configurações rápidas")
        onPressed: root.rapidas.alternar()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "central"
        description: qsTr("Central de notificações")
        onPressed: root.central.alternar()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "copiados"
        description: qsTr("Histórico da área de transferência")
        onPressed: root.copiados.alternar()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "ajustes"
        description: qsTr("Abrir os Ajustes")
        onPressed: root.ajustes.abrir()
    }

    IpcHandler {
        function abrir(secao: string): void {
            root.ajustes.abrir(secao);
        }

        target: "ajustes"
    }

    IpcHandler {
        function abrir(): void {
            root.boasVindas.abrir();
        }

        target: "boasvindas"
    }

    IpcHandler {
        function abrir(): void {
            root.compatibilidade.abrir();
        }

        target: "compatibilidade"
    }

    IpcHandler {
        function abrir(caminho: string): void {
            root.programaWindows.abrir(caminho);
        }

        target: "windows"
    }

    GlobalShortcut {
        appid: "cxos"
        name: "alternar"
        description: qsTr("Trocar de janela")
        onPressed: root.alternador.avancar(1)
    }

    GlobalShortcut {
        appid: "cxos"
        name: "alternarVoltar"
        description: qsTr("Trocar de janela, na ordem inversa")
        onPressed: root.alternador.avancar(-1)
    }

    GlobalShortcut {
        appid: "cxos"
        name: "alternarCancelar"
        description: qsTr("Fechar a troca de janelas")
        onPressed: root.alternador.active = false
    }

    GlobalShortcut {
        appid: "cxos"
        name: "alternarFim"
        description: qsTr("Escolher a janela ao soltar o Alt")
        onReleased: root.alternador.soltouAlt()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "visaoGeral"
        description: qsTr("Ver todas as janelas e áreas de trabalho")
        onPressed: root.alternador.visaoGeral()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "launcher"
        description: qsTr("Abrir o menu de apps")
        onReleased: root.menu.alternar()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "mostrarArea"
        description: qsTr("Mostrar a área de trabalho")
        onPressed: Janelas.mostrarAreaDeTrabalho()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "bloquear"
        description: qsTr("Bloquear a tela")
        onPressed: root.bloqueio.bloquear()
    }

    IpcHandler {
        function lock(): void {
            root.bloqueio.bloquear();
        }

        target: "lock"
    }

    IpcHandler {
        function toggle(nome: string): void {
            if (nome === "launcher")
                root.menu.alternar();
        }

        target: "drawers"
    }
}
