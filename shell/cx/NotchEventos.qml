pragma Singleton

// O que o notch tem para mostrar: música (MPRIS), carregador (UPower), gravação (a do Cx, captura de
// tela de outro programa e microfone em uso) e notificações urgentes. Tudo chega por evento: em repouso
// nenhum relógio roda. Só lê o que já está no computador; nada é enviado nem baixado.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.cx
import "NotchEstado.js" as Estado
import "Regras.js" as Regras

Singleton {
    id: root

    property var captura: null // a Captura do cx.qml, dona do gravador de tela

    function dados() {
        return Array.from(Quickshell.screens, t => ({ name: t.name, x: t.x, y: t.y }));
    }

    readonly property var telas: Estado.comNotch(dados(), Preferencias.notchMonitor, Preferencias.notchOutros)
    property string abertoEm: "" // monitor onde foi aberto pelo teclado
    property string evento: "" // "midia" ou "bateria", enquanto o aviso está na tela

    function mostrar(tipo, segundos) {
        evento = tipo;
        fimEvento.interval = segundos * 1000;
        fimEvento.restart();
    }

    Timer {
        id: fimEvento

        onTriggered: root.evento = ""
    }

    function alternar() {
        if (telas.includes(abertoEm) || !(Preferencias.notch || gravacao)) {
            abertoEm = "";
            return;
        }
        const foco = Hyprland.focusedMonitor?.name ?? "";
        abertoEm = telas.includes(foco) ? foco : Estado.principal(dados(), Preferencias.notchMonitor);
    }

    // O notch é sempre escuro (texto claro), com um destaque que se lê sobre o fundo escolhido.
    readonly property color cor: ({ grafite: Tokens.escuro.fundo, cartao: Tokens.escuro.cartao })[Preferencias.notchCor] ?? "#000000"
    readonly property color texto: Tokens.escuro.texto
    readonly property color fraco: Tokens.escuro.textoFraco
    readonly property color realce: Tokens.escuro.fundoAlto
    readonly property color destaque: Regras.legivel(Tema.neutro ? Tokens.destaques[0][3] : Preferencias.destaque, `${cor}`, 4.5)

    // ---- Música e vídeo ----

    readonly property var musica: {
        if (!Preferencias.notch || !Preferencias.notchMidia)
            return null;
        const tocadores = Mpris.players.values;
        return tocadores.find(p => p.isPlaying) ?? tocadores[0] ?? null;
    }
    readonly property string faixa: musica?.isPlaying ? `${musica.dbusName}\n${musica.trackTitle}` : ""
    onFaixaChanged: if (faixa !== "") mostrar("midia", Preferencias.notchMidiaSegundos)

    // ---- Bateria ----

    readonly property var bateria: Preferencias.notch && Preferencias.notchBateria ? UPower.displayDevice : null
    readonly property bool temBateria: bateria?.isLaptopBattery ?? false

    Connections {
        target: root.temBateria ? UPower : null

        function onOnBatteryChanged() {
            root.mostrar("bateria", Preferencias.notchBateriaSegundos);
        }
    }

    // ---- Notificações urgentes ----

    readonly property var urgentes: Preferencias.notch && Preferencias.notchUrgente && !Preferencias.naoPerturbe
        ? Avisos.todas.filter(n => n.urgency === NotificationUrgency.Critical && !Avisos.ocultas[n.id]).reverse() : []
    readonly property int ultimoUrgente: urgentes[0]?.id ?? 0
    property int visto: 0
    property bool urgenteAberto: false

    onUltimoUrgenteChanged: {
        if (ultimoUrgente > visto) {
            visto = ultimoUrgente;
            urgenteAberto = true;
            if (Preferencias.notchUrgenteSegundos > 0)
                fimUrgente.restart();
            else
                fimUrgente.stop();
        } else if (ultimoUrgente === 0) {
            urgenteAberto = false;
            fimUrgente.stop();
        }
    }

    Timer {
        id: fimUrgente

        interval: Preferencias.notchUrgenteSegundos * 1000
        onTriggered: root.urgenteAberto = false
    }

    // ---- Gravação ----

    readonly property var gravador: captura?.gravador ?? null
    // Estes três são "var" e não "bool": ao fechar a interface o gravador já está sendo destruído e a
    // leitura volta vazia, o que num "bool" vira erro no registro.
    readonly property var gravandoCx: !!gravador && gravador.estado !== "parado"
    readonly property var segundoPlano: !!gravador && gravador.fundoLigado
    // Outro programa capturando a tela: o Hyprland avisa quando começa e quando para.
    property int capturasDeTela: 0
    readonly property bool outraTela: capturasDeTela > 0 && !gravandoCx && !segundoPlano

    Connections {
        target: Hyprland

        function onRawEvent(aviso) {
            if (aviso.name === "screencast")
                root.capturasDeTela = Math.max(0, root.capturasDeTela + (aviso.data.startsWith("1") ? 1 : -1));
        }
    }

    readonly property var fluxos: travado || Preferencias.notch && Preferencias.notchGravacao ? Pipewire.nodes.values.filter(n => n.isStream) : []
    readonly property var microfones: fluxos.filter(n => Estado.ouveMicrofone(n.properties ?? {}))

    PwObjectTracker {
        objects: root.fluxos
    }

    // Gravando uma área do alto da tela, o indicador vai para a pílula de baixo, fora do vídeo.
    readonly property var regiaoNoAlto: {
        const r = gravador?.regiao;
        if (!gravandoCx || !r || r.width <= 0)
            return false;
        const t = Array.from(Quickshell.screens).find(s => r.x >= s.x && r.x < s.x + s.width && r.y >= s.y && r.y < s.y + s.height);
        return r.y - (t?.y ?? 0) < 64;
    }

    readonly property bool gravandoAlgo: gravandoCx || segundoPlano || outraTela || microfones.length > 0
    // P-03: começou a gravar com o indicador no notch, ele fica até acabar, mesmo desligado nos Ajustes.
    property bool travado: false
    readonly property bool gravacao: gravandoAlgo && !regiaoNoAlto && (travado || Preferencias.notch && Preferencias.notchGravacao)

    onGravacaoChanged: if (gravacao) travado = true
    onGravandoAlgoChanged: if (!gravandoAlgo) travado = false

    // Por cima de janela em tela cheia: só quando é preciso ver (gravação ou urgência), ou se a pessoa pedir.
    readonly property bool acima: Preferencias.notchTelaCheia || gravacao || urgenteAberto

    // Para o teste (ci/notch.sh): o que cada tela mostra agora e quantos relógios estão rodando.
    property var vistas: ({})
    property int passos: 0 // quantas vezes a largura mudou: anima em vários passos, sem movimento em um só

    IpcHandler {
        target: "notch"

        function alternar(): void {
            root.alternar();
        }

        function estado(): string {
            const relogios = [fimEvento, fimUrgente].filter(t => t.running).length;
            return `telas=${root.telas.map(n => `${n}:${root.vistas[n] ?? "-"}`).join(",")} relogios=${relogios} urgentes=${root.urgentes.length} microfones=${root.microfones.length} capturas=${root.capturasDeTela} passos=${root.passos}`;
        }
    }
}
