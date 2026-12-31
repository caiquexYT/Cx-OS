// Liga os atalhos do Hyprland (distro/hypr/hyprland.lua) e o comando `cxos` à interface.
import QtQuick
import QtQml.Models
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import qs.cx
import "Regras.js" as Regras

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
    required property var menuRapido
    required property var modelos
    required property var captura
    readonly property var musica: Mpris.players.values[0] ?? null

    // Super+1 a 0 e Super+Shift+1 a 0.
    Instantiator {
        model: 10

        GlobalShortcut {
            required property int index

            appid: "cxos"
            name: "app" + (index + 1)
            description: qsTr("Abrir o app %1 da barra").arg(index + 1)
            onPressed: Janelas.abrirPosicao(index, false)
        }
    }

    Instantiator {
        model: 10

        GlobalShortcut {
            required property int index

            appid: "cxos"
            name: "novo" + (index + 1)
            description: qsTr("Abrir outra janela do app %1 da barra").arg(index + 1)
            onPressed: Janelas.abrirPosicao(index, true)
        }
    }

    GlobalShortcut {
        appid: "cxos"
        name: "pesquisar"
        description: qsTr("Pesquisar")
        onPressed: root.menu.alternar()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "rapido"
        description: qsTr("Menu rápido: sair, desligar e ferramentas")
        onPressed: root.menuRapido.alternar()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "barra"
        description: qsTr("Andar pela barra com o teclado")
        onPressed: Janelas.focarBarra(false)
    }

    GlobalShortcut {
        appid: "cxos"
        name: "bandeja"
        description: qsTr("Andar pelos ícones perto do relógio")
        onPressed: Janelas.focarBarra(true)
    }

    // Captura e gravação (os nomes são os mesmos dos atalhos trocáveis em Ajustes).
    Instantiator {
        model: [["captura", qsTr("Capturar a tela"), () => root.captura.abrir("foto", "")], ["capturaPrint", qsTr("Capturar a tela (PrtScn)"), () => root.captura.abrir("foto", "")], ["telaInteira", qsTr("Salvar a tela inteira"), () => root.captura.tela()], ["janelaAtiva", qsTr("Capturar a janela em uso"), () => root.captura.janela()], ["janelaEscolher", qsTr("Escolher uma janela para capturar"), () => root.captura.abrir("foto", "janela")], ["gravarArea", qsTr("Gravar uma área"), () => root.captura.abrir("video", "")], ["painelGravacao", qsTr("Painel de gravação"), () => root.captura.painelGravacao.alternar()], ["gravacaoRapida", qsTr("Começar ou encerrar a gravação"), () => root.captura.gravacaoRapida()], ["microfoneGravacao", qsTr("Microfone da gravação"), () => root.captura.gravador.alternarMicrofone()], ["ultimosMomentos", qsTr("Salvar os últimos momentos"), () => root.captura.gravador.salvarUltimos()], ["textoImagem", qsTr("Copiar texto da tela"), () => root.captura.abrir("texto", "")]]

        GlobalShortcut {
            required property var modelData

            appid: "cxos"
            name: modelData[0]
            description: modelData[1]
            onPressed: modelData[2]()
        }
    }

    GlobalShortcut {
        appid: "cxos"
        name: "modelos"
        description: qsTr("Modelos visuais")
        onPressed: root.modelos.alternar()
    }

    IpcHandler {
        function abrir(): void {
            root.modelos.abrir();
        }

        function editar(aba: string): void {
            root.modelos.verAba(aba);
        }

        target: "modelos"
    }

    IpcHandler {
        function mudar(chave: string, valor: string): void {
            let v;
            try {
                v = JSON.parse(valor);
            } catch (e) {
                return;
            }
            Preferencias.definir(chave, v);
        }

        // O valor em uso, para conferir de fora (testes e diagnóstico).
        function valor(chave: string): string {
            return Preferencias.chaves.includes(chave) ? JSON.stringify(Preferencias[chave]) : "";
        }

        // O tema.json de um pacote já lido e, se houver, a imagem já guardada. Devolve o erro ou "".
        function tema(dados: string, papel: string): string {
            let t;
            try {
                t = Preferencias.analisarTema(JSON.parse(dados));
            } catch (e) {
                return "não é um JSON";
            }
            if (t.erro)
                return t.erro;
            Preferencias.aplicarTemaDeArquivo(Object.assign(t.aparencia, papel.trim() ? { papel: papel.trim() } : {}), t.arquivo, t.ficha.nome);
            return "";
        }

        function restaurar(parte: string): void {
            Preferencias.restaurarParte(parte);
        }

        function desfazer(): void {
            Preferencias.desfazer();
        }

        target: "aparencia"
    }

    // API pública 1.0 para scripts ("cxos api", docs/API.md). O resto do "qs ipc" é interno.
    IpcHandler {
        function publica(chave: string): bool {
            return Preferencias.chaves.includes(chave) && !Regras.DADOS.includes(chave);
        }

        function ler(chave: string): string {
            return publica(chave) ? JSON.stringify(Preferencias[chave]) : "";
        }

        function listar(): string {
            const r = {};
            for (const c of Preferencias.chaves.filter(c => publica(c)))
                r[c] = { nome: Preferencias.nomeDe(c), valor: Preferencias[c] };
            return JSON.stringify(r);
        }

        // Devolve "" ou o motivo da recusa. Mesma conferência da tela, com o contraste.
        function mudar(chave: string, valor: string): string {
            let v;
            try {
                v = JSON.parse(valor);
            } catch (e) {
                v = valor.trim();
            }
            if (!publica(chave))
                return "não conheço esse ajuste: " + chave;
            const mudanca = {};
            mudanca[chave] = v;
            const motivo = Preferencias.conferir(mudanca);
            if (!motivo)
                Preferencias.definir(chave, v);
            return motivo;
        }

        // "completo", "leve" ou "maximo" (Ajustes > Desempenho).
        function nivel(nome: string): string {
            if (!(nome in Preferencias.niveis))
                return "não conheço esse nível: " + nome;
            Preferencias.aplicarNivel(nome);
            return "";
        }

        function restaurar(chave: string): string {
            if (!publica(chave))
                return "não conheço esse ajuste: " + chave;
            Preferencias.restaurarItem(chave);
            return "";
        }

        target: "api"
    }

    GlobalShortcut {
        appid: "cxos"
        name: "energia"
        description: qsTr("Trocar o modo de energia")
        onPressed: {
            const modos = PowerProfiles.hasPerformanceProfile ? [PowerProfile.Balanced, PowerProfile.Performance, PowerProfile.PowerSaver] : [PowerProfile.Balanced, PowerProfile.PowerSaver];
            const novo = modos[(modos.indexOf(PowerProfiles.profile) + 1) % modos.length];
            PowerProfiles.profile = novo;
            const nome = novo === PowerProfile.PowerSaver ? qsTr("Economia de energia") : novo === PowerProfile.Performance ? qsTr("Desempenho") : qsTr("Equilibrado");
            Quickshell.execDetached(["notify-send", "-a", "Cx OS", "-h", "string:x-canonical-private-synchronous:energia", qsTr("Modo de energia: %1").arg(nome)]);
        }
    }

    GlobalShortcut {
        appid: "cxos"
        name: "diaHora"
        description: qsTr("Mostrar ou ocultar o dia e a hora")
        onPressed: Preferencias.mostrarDiaHora = !Preferencias.mostrarDiaHora
    }

    GlobalShortcut {
        appid: "cxos"
        name: "tocar"
        description: qsTr("Tocar ou pausar")
        onPressed: root.musica?.togglePlaying()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "proxima"
        description: qsTr("Próxima música")
        onPressed: root.musica?.next()
    }

    GlobalShortcut {
        appid: "cxos"
        name: "anterior"
        description: qsTr("Música anterior")
        onPressed: root.musica?.previous()
    }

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

        function atual(): string {
            return root.ajustes.secao;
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
        onPressed: {
            if (root.alternador.active) {
                root.alternador.active = false;
            } else {
                Hyprland.dispatch("hl.dsp.window.cycle_next()");
                Hyprland.dispatch("hl.dsp.window.bring_to_top()");
            }
        }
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
        name: "notch"
        description: qsTr("Abrir ou fechar o notch")
        onPressed: NotchEventos.alternar()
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

        function travado(): bool {
            return root.bloqueio.travado();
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
