// O notch: uma pílula no alto da tela. Em repouso é uma tira fina; abre quando algo acontece, com o
// mouse em cima ou pelo teclado (Super+J). A altura da tira é reservada: janela maximizada não fica
// embaixo. Aberto, ele passa por cima da janela. Em tela cheia a janela o cobre, a não ser que haja
// gravação ou notificação urgente.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.cx
import "NotchEstado.js" as Estado

Scope {
    id: notch

    required property ShellScreen monitor
    readonly property string nome: monitor?.name ?? "" // a tela desligada some antes do notch dela
    readonly property bool recorte: Estado.recorte(Preferencias.notchLayout, nome)
    readonly property real escala: ({ pequeno: 0.85, grande: 1.2 }[Preferencias.notchTamanho] ?? 1) * Preferencias.textoEscala
    readonly property int folga: recorte ? 0 : 2
    readonly property int repousoL: recorte ? Preferencias.notchRecorteLargura : Math.round(120 * escala)
    readonly property int repousoA: recorte ? Preferencias.notchRecorteAltura : Math.round(6 * escala)
    readonly property bool aberto: NotchEventos.abertoEm === nome
    property bool sobre: false

    readonly property var estado: Estado.ver({
        ligado: Preferencias.notch, gravacao: NotchEventos.gravacao, evento: NotchEventos.evento, sobre: sobre, aberto: aberto,
        midia: Preferencias.notchMidia, temMidia: !!NotchEventos.musica, bateria: Preferencias.notchBateria, temBateria: NotchEventos.temBateria,
        urgente: Preferencias.notchUrgente, urgentes: NotchEventos.urgentes.length, urgenteAberto: NotchEventos.urgenteAberto
    })
    // Texto, para as partes só serem refeitas quando a lista muda de verdade (o foco do teclado fica).
    readonly property string secoes: estado.secoes.join(",")
    readonly property string resumo: `${estado.modo}[${secoes}]`

    property string publicado: ""

    function publicar(valor) {
        if (nome)
            publicado = nome;
        NotchEventos.vistas = Object.assign({}, NotchEventos.vistas, { [publicado]: valor });
    }

    function focar() {
        conteudo.nextItemInFocusChain(true).forceActiveFocus();
    }

    onResumoChanged: publicar(resumo)
    Component.onCompleted: publicar(resumo)
    Component.onDestruction: publicar(undefined)

    // As partes são refeitas quando a lista muda: o foco volta ao primeiro botão.
    // Fechado pelo teclado, fecha mesmo: sem isto o "mouse em cima" podia ficar preso até o mouse se mexer.
    onAbertoChanged: {
        if (aberto) {
            Qt.callLater(focar);
        } else {
            saiu.stop();
            sobre = false;
        }
    }
    onSecoesChanged: if (aberto) Qt.callLater(focar)

    Timer {
        id: saiu

        interval: 300
        onTriggered: notch.sobre = false
    }

    // A faixa reservada é uma superfície à parte: a do notch muda de camada sem mexer nas janelas.
    PanelWindow {
        screen: notch.monitor
        anchors.top: true
        implicitWidth: 1
        implicitHeight: notch.repousoA + notch.folga
        exclusiveZone: notch.repousoA + notch.folga
        visible: Preferencias.notch && !(notch.recorte && Preferencias.barraTopo)
        color: "transparent"
        mask: Region {}
        WlrLayershell.namespace: "cxos-notch-faixa"
        WlrLayershell.layer: WlrLayer.Top
    }

    PanelWindow {
        id: janela

        screen: notch.monitor
        anchors.top: true
        // Com a barra em cima ele fica logo abaixo dela; no recorte, é sempre o alto da tela.
        margins.top: Preferencias.barraTopo && !Preferencias.ocultarBarra && !notch.recorte ? Tema.alturaBarra : 0
        exclusionMode: ExclusionMode.Ignore
        // Crescendo, a janela já nasce do tamanho final (senão os cantos saem cortados durante a animação).
        implicitWidth: Math.max(1, Math.ceil(Math.max(fundo.width, fundo.alvoL)))
        implicitHeight: Math.max(1, Math.ceil(fundo.y + Math.max(fundo.height, fundo.alvoA)))
        visible: notch.estado.modo !== "oculto"
        color: "transparent"
        WlrLayershell.namespace: "cxos-notch"
        WlrLayershell.layer: NotchEventos.acima ? WlrLayer.Overlay : WlrLayer.Top
        WlrLayershell.keyboardFocus: notch.aberto ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        // Na janela, e não no botão em uso: o botão pode sumir (microfone cortado) e o Esc continua valendo.
        Shortcut {
            sequence: "Escape"
            onActivated: NotchEventos.abertoEm = ""
        }

        HoverHandler {
            onHoveredChanged: {
                console.log("notch hover", hovered, Math.round(point.position.x), Math.round(point.position.y), janela.width, janela.height);
                if (hovered) {
                    saiu.stop();
                    notch.sobre = true;
                } else {
                    saiu.restart();
                }
            }
        }

        HyprlandFocusGrab {
            windows: [janela]
            // Só depois que o notch recebeu o teclado: pedido antes disso, o Hyprland solta na hora.
            active: notch.aberto && conteudo.Window.active
            onCleared: NotchEventos.abertoEm = ""
        }

        Rectangle {
            id: fundo

            readonly property bool expandido: notch.estado.modo === "expandido"
            readonly property bool compacto: notch.estado.modo === "atividade"
            readonly property int alto: notch.recorte ? notch.repousoA : 0 // o conteúdo vem abaixo do recorte
            readonly property real alvoL: expandido ? Math.max(360 * notch.escala, notch.repousoL) : compacto ? Math.max((coluna.implicitWidth + 16) * notch.escala, notch.repousoL) : notch.repousoL
            readonly property real alvoA: expandido ? alto + (coluna.implicitHeight + 24) * notch.escala : compacto ? alto + (coluna.implicitHeight + 4) * notch.escala : notch.repousoA
            // Cantos concêntricos: o de fora é o de dentro mais a margem.
            readonly property real canto: expandido ? (Tema.raioJanela + 12) * notch.escala : Math.min(height / 2, notch.recorte ? 12 : 18)

            x: (parent.width - width) / 2
            y: notch.folga
            width: alvoL
            height: alvoA
            onWidthChanged: NotchEventos.passos++
            color: NotchEventos.cor
            radius: canto
            topLeftRadius: notch.recorte ? 0 : canto
            topRightRadius: notch.recorte ? 0 : canto
            border.width: Preferencias.altoContraste ? 1 : 0
            border.color: NotchEventos.texto
            clip: true
            Accessible.role: Accessible.Pane
            Accessible.name: "Notch"

            // Curto e sem rebote; com movimento reduzido, nada se desloca nem muda de tamanho.
            Behavior on width {
                enabled: !Preferencias.reduzirMovimento
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }
            Behavior on height {
                enabled: !Preferencias.reduzirMovimento
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            Item {
                id: conteudo

                function andar(frente) {
                    (conteudo.Window.activeFocusItem ?? conteudo).nextItemInFocusChain(frente).forceActiveFocus();
                }

                y: fundo.alto
                width: fundo.width / notch.escala
                height: (fundo.height - fundo.alto) / notch.escala
                scale: notch.escala
                transformOrigin: Item.TopLeft
                visible: fundo.expandido || fundo.compacto
                focus: true
                Keys.onLeftPressed: andar(false)
                Keys.onUpPressed: andar(false)
                Keys.onRightPressed: andar(true)
                Keys.onDownPressed: andar(true)

                ColumnLayout {
                    id: coluna

                    x: fundo.expandido ? 12 : 8
                    y: fundo.expandido ? 12 : 2
                    width: fundo.expandido ? Math.max(360, notch.repousoL / notch.escala) - 24 : implicitWidth
                    spacing: 10

                    Repeater {
                        model: notch.secoes === "" ? [] : notch.secoes.split(",")

                        Loader {
                            required property string modelData

                            Layout.fillWidth: true
                            sourceComponent: ({ gravacao: parteGravacao, urgente: parteUrgente, midia: parteMidia, bateria: parteBateria, vazio: parteVazio })[modelData]
                        }
                    }
                }
            }
        }
    }

    component Rotulo: Text {
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: NotchEventos.texto
        font.family: Tema.fonte.family
        font.pixelSize: 13
    }

    component Tecla: Botao {
        cor: NotchEventos.texto
        realce: NotchEventos.realce
        foco: NotchEventos.destaque
    }

    component Simbolo: Text {
        color: NotchEventos.texto
        font.family: Tema.simbolos
        font.variableAxes: Tema.eixosSimbolos
        font.pixelSize: 20
    }

    // Uma captura que não é a do gravador do Cx: o que é, e o botão que a encerra.
    component OutraCaptura: RowLayout {
        id: captura

        property string texto
        property string acao
        property string descricao: acao // lida pelo leitor de tela
        property bool compacto: false

        signal parar

        spacing: 8

        Rectangle {
            implicitWidth: 10
            implicitHeight: 10
            radius: 5
            color: Tokens.escuro.perigo
        }

        Rotulo {
            Layout.fillWidth: true
            Layout.maximumWidth: captura.compacto ? 180 : -1
            text: captura.texto
        }

        Tecla {
            implicitHeight: captura.compacto ? 24 : 36
            simbolo: "stop"
            rotulo: captura.compacto ? "" : captura.acao
            nome: captura.descricao
            onClicado: captura.parar()
        }
    }

    Component {
        id: parteGravacao

        ColumnLayout {
            id: gravacoes

            readonly property bool compacto: notch.estado.modo === "atividade"
            readonly property var microfones: NotchEventos.microfones

            function nomeDe(no) {
                const p = no.properties ?? {};
                return p["application.name"] ?? p["media.name"] ?? no.name;
            }

            spacing: 4

            Loader {
                active: NotchEventos.gravandoCx
                visible: active
                Layout.alignment: Qt.AlignHCenter
                sourceComponent: ControlesGravacao {
                    gravador: NotchEventos.gravador
                    compacto: gravacoes.compacto
                    cor: NotchEventos.texto
                    fraco: NotchEventos.fraco
                    perigo: Tokens.escuro.perigo
                    realce: NotchEventos.realce
                    foco: NotchEventos.destaque
                }
            }

            // Em repouso cabe uma linha só: a primeira que houver.
            OutraCaptura {
                visible: NotchEventos.segundoPlano && !(gravacoes.compacto && NotchEventos.gravandoCx)
                compacto: gravacoes.compacto
                texto: qsTr("Guardando os últimos momentos")
                acao: qsTr("Desligar")
                onParar: {
                    Preferencias.fundoLigado = false;
                    NotchEventos.gravador.ajustarFundo(NotchEventos.captura.monitorAtual());
                }
            }

            OutraCaptura {
                visible: NotchEventos.outraTela
                compacto: gravacoes.compacto
                texto: qsTr("Tela sendo compartilhada")
                acao: qsTr("Parar")
                descricao: qsTr("Parar compartilhamento")
                // Encerra o intermediário por onde os programas compartilham a tela; ele volta sozinho quando pedirem de novo.
                onParar: Quickshell.execDetached(["pkill", "-f", "/usr/lib/xdg-desktop-portal-hyprland"])
            }

            Repeater {
                model: !gravacoes.compacto ? gravacoes.microfones
                    : NotchEventos.gravandoCx || NotchEventos.segundoPlano || NotchEventos.outraTela ? [] : gravacoes.microfones.slice(0, 1)

                OutraCaptura {
                    required property var modelData

                    compacto: gravacoes.compacto
                    texto: qsTr("Microfone em uso por %1").arg(gravacoes.nomeDe(modelData))
                    acao: qsTr("Cortar")
                    descricao: qsTr("Cortar o microfone")
                    onParar: Quickshell.execDetached(["pw-cli", "destroy", `${modelData.id}`])
                }
            }
        }
    }

    Component {
        id: parteUrgente

        ColumnLayout {
            id: urgente

            readonly property var aviso: NotchEventos.urgentes[0] ?? null

            spacing: 4

            RowLayout {
                spacing: 8

                Simbolo {
                    text: "warning"
                    color: Tokens.escuro.aviso
                }

                Rotulo {
                    Layout.fillWidth: true
                    text: urgente.aviso?.appName || qsTr("Urgente")
                    color: NotchEventos.fraco
                }

                Rotulo {
                    visible: NotchEventos.urgentes.length > 1
                    text: `+${NotchEventos.urgentes.length - 1}`
                    color: NotchEventos.fraco
                }

                Tecla {
                    simbolo: "close"
                    nome: qsTr("Dispensar")
                    onClicado: Avisos.ocultar(urgente.aviso)
                }
            }

            Tecla {
                Layout.fillWidth: true
                esquerda: true
                larguraRotulo: 312
                rotulo: urgente.aviso?.summary || qsTr("Urgente")
                onClicado: Avisos.abrir(urgente.aviso)
            }

            RowLayout {
                spacing: 8

                Repeater {
                    model: urgente.aviso?.actions.filter(a => a.identifier !== "default").slice(0, 3) ?? []

                    Tecla {
                        required property var modelData

                        ativo: true
                        rotulo: modelData.text
                        larguraRotulo: 96
                        onClicado: modelData.invoke()
                    }
                }
            }
        }
    }

    Component {
        id: parteMidia

        RowLayout {
            id: midia

            readonly property var musica: NotchEventos.musica
            // Só capa que já está no computador: nada é baixado.
            readonly property string capa: /^(file:|data:image\/)/.test(musica?.trackArtUrl ?? "") ? musica.trackArtUrl : ""

            spacing: 8

            Item {
                implicitWidth: 48
                implicitHeight: 48
                clip: true

                Rectangle {
                    anchors.fill: parent
                    color: NotchEventos.realce

                    Simbolo {
                        anchors.centerIn: parent
                        text: "volume_up"
                    }
                }

                Image {
                    anchors.fill: parent
                    source: midia.capa
                    sourceSize: Qt.size(96, 96)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                // Canto arredondado sem efeito de placa de vídeo: uma moldura na cor do fundo por cima.
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -Tema.raioJanela
                    radius: 2 * Tema.raioJanela
                    color: "transparent"
                    border.width: Tema.raioJanela
                    border.color: NotchEventos.cor
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Rotulo {
                    Layout.fillWidth: true
                    text: midia.musica?.trackTitle || midia.musica?.identity || ""
                    font.weight: Font.DemiBold
                }

                Rotulo {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: midia.musica?.trackArtist ?? ""
                    color: NotchEventos.fraco
                }
            }

            Tecla {
                simbolo: "skip_previous"
                nome: qsTr("Música anterior")
                enabled: midia.musica?.canGoPrevious ?? false
                apagado: !enabled
                onClicado: midia.musica.previous()
            }

            Tecla {
                simbolo: midia.musica?.isPlaying ? "pause" : "play_arrow"
                nome: qsTr("Tocar ou pausar")
                enabled: midia.musica?.canTogglePlaying ?? false
                apagado: !enabled
                onClicado: midia.musica.togglePlaying()
            }

            Tecla {
                simbolo: "skip_next"
                nome: qsTr("Próxima música")
                enabled: midia.musica?.canGoNext ?? false
                apagado: !enabled
                onClicado: midia.musica.next()
            }
        }
    }

    Component {
        id: parteBateria

        ColumnLayout {
            id: carga

            readonly property real nivel: NotchEventos.bateria?.percentage ?? 0
            readonly property bool naTomada: !UPower.onBattery
            readonly property string situacao: NotchEventos.bateria?.state === UPowerDeviceState.FullyCharged ? qsTr("Bateria cheia") : naTomada ? qsTr("Carregando") : qsTr("Na bateria")

            spacing: 6

            RowLayout {
                spacing: 8

                Simbolo {
                    text: carga.naTomada ? "battery_charging_full" : "battery_full"
                    color: carga.naTomada ? NotchEventos.destaque : NotchEventos.texto
                }

                Rotulo {
                    Layout.fillWidth: true
                    text: carga.situacao
                }

                Rotulo {
                    text: `${Math.round(carga.nivel * 100)}%`
                    font.weight: Font.DemiBold
                    Accessible.role: Accessible.StaticText
                    Accessible.name: qsTr("%1: %2").arg(carga.situacao).arg(text)
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 4
                radius: 2
                color: NotchEventos.realce

                Rectangle {
                    width: parent.width * carga.nivel
                    height: parent.height
                    radius: 2
                    color: NotchEventos.destaque
                }
            }
        }
    }

    Component {
        id: parteVazio

        Rotulo {
            text: qsTr("Nada por aqui agora")
            color: NotchEventos.fraco
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
