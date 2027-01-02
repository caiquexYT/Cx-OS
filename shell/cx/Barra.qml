// Barra de tarefas no estilo do Windows 11: iniciar, pesquisa e apps no centro; bandeja, rede,
// som, relógio e "mostrar a área de trabalho" à direita.
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import Quickshell.Widgets
import qs.cx

PanelWindow {
    id: barra

    required property var menu
    required property var ajustes
    required property var rapidas
    required property var central
    readonly property string idioma: ({ "br": "PT", "pt": "PT", "us": "EN", "us:intl": "EN", "latam": "ES" })[Preferencias.teclado] ?? Preferencias.teclado.slice(0, 2).toUpperCase()
    readonly property var bateria: UPower.displayDevice
    readonly property var ligada: Networking.devices.values.find(d => d.connected) ?? null
    readonly property var som: Pipewire.defaultAudioSink?.audio ?? null

    readonly property int altura: ({ pequena: 40, normal: 48, grande: 58 })[Preferencias.barraAltura] ?? 48 // Tema.alturaBarra é esta, já com a densidade
    readonly property int botaoApp: altura - 8
    readonly property int icone: ({ pequeno: 20, normal: 24, grande: 30 })[Preferencias.iconeTamanho] ?? 24

    anchors {
        left: true
        right: true
        bottom: !Preferencias.barraTopo
        top: Preferencias.barraTopo
    }
    // Ocultar: a barra encolhe para uma tira e volta quando o mouse encosta embaixo.
    readonly property bool escondida: Preferencias.ocultarBarra && !sobre.hovered && !teclado
    implicitHeight: escondida ? 2 : Math.round(altura * Tema.densidade)
    exclusionMode: Preferencias.ocultarBarra ? ExclusionMode.Ignore : ExclusionMode.Auto
    color: Tema.vidro
    WlrLayershell.namespace: "cxos-barra"
    WlrLayershell.keyboardFocus: teclado ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Pelo teclado (Super+T e Super+B): setas ou Tab andam, Enter abre, Esc devolve o teclado.
    property bool teclado: false
    onTecladoChanged: if (!teclado && menuApp.peloTeclado) menuApp.visible = false

    function andar(linha, frente) {
        linha.Window.activeFocusItem?.nextItemInFocusChain(frente).forceActiveFocus();
    }

    function soltar(evento) {
        if (evento.key === Qt.Key_Return || evento.key === Qt.Key_Enter || evento.key === Qt.Key_Space)
            barra.teclado = false;
    }

    Connections {
        target: Janelas

        function onFocarBarra(bandeja) {
            if (Hyprland.focusedMonitor && barra.screen.name !== Hyprland.focusedMonitor.name)
                return;
            barra.teclado = !barra.teclado;
            if (barra.teclado)
                (bandeja ? direita : centro).nextItemInFocusChain(true).forceActiveFocus();
        }
    }

    HyprlandFocusGrab {
        windows: menuApp.visible ? [barra, menuApp] : [barra]
        // Só depois que a barra recebeu o teclado: pedido antes disso, o Hyprland solta na hora.
        active: barra.teclado && centro.Window.active
        onCleared: barra.teclado = false
    }

    SystemClock {
        id: relogio

        precision: Preferencias.segundos ? SystemClock.Seconds : SystemClock.Minutes
    }

    HoverHandler {
        id: sobre
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    // "Não suspender": enquanto ligado, a tela não apaga, não bloqueia nem suspende sozinha.
    IdleInhibitor {
        window: barra
        enabled: Preferencias.manterAcordado
    }

    Rectangle {
        y: Preferencias.barraTopo ? parent.height - 1 : 0
        width: parent.width
        height: 1
        color: Tema.linha
    }

    Row {
        id: centro

        anchors.verticalCenter: parent.verticalCenter
        x: Preferencias.barraCentro ? (parent.width - width) / 2 : 8
        visible: !barra.escondida
        spacing: 4
        Keys.onEscapePressed: barra.teclado = false
        Keys.onLeftPressed: barra.andar(centro, false)
        Keys.onRightPressed: barra.andar(centro, true)
        Keys.onReleased: evento => barra.soltar(evento)

        Botao {
            implicitWidth: barra.botaoApp + 4
            implicitHeight: barra.botaoApp
            nome: qsTr("Menu Cx")
            onClicado: barra.menu.alternar()

            Marca {
                anchors.centerIn: parent
                tamanho: barra.icone
            }
        }

        Rectangle {
            visible: Preferencias.mostrarPesquisa
            anchors.verticalCenter: parent.verticalCenter
            width: 220
            height: 36
            radius: 18
            color: Tema.cartao
            border.color: Tema.linha

            Text {
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                text: "search"
                color: Tema.textoFraco
                font.family: Tema.simbolos
                font.variableAxes: Tema.eixosSimbolos
                font.pixelSize: 18
            }

            Text {
                x: 40
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Pesquisar")
                color: Tema.textoFraco
                font: Tema.fonte
            }

            MouseArea {
                anchors.fill: parent
                onClicked: barra.menu.alternar()
            }
        }

        Repeater {
            model: Janelas.grupos

            Botao {
                id: entrada

                required property var modelData
                readonly property bool ativoAqui: modelData.janelas.some(t => t.activated)

                implicitWidth: barra.botaoApp + 4
                implicitHeight: barra.botaoApp
                ativo: ativoAqui
                nome: modelData.app?.name ?? ""
                onClicado: {
                    miniaturas.esconder();
                    Janelas.clicarGrupo(modelData);
                }
                onMeio: Janelas.abrirApp(modelData.app)
                // Botão direito: janelas do app e ações, como no Windows.
                onDireito: {
                    miniaturas.esconder();
                    menuApp.abrir(modelData, entrada, barra.teclado);
                    if (barra.teclado)
                        teclasMenu.forceActiveFocus();
                }
                onSobreChanged: {
                    if (sobre && modelData.janelas.length > 0 && !menuApp.visible) {
                        espera.alvo = entrada;
                        espera.restart();
                    } else {
                        espera.stop();
                        sumir.restart();
                    }
                }

                IconImage {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -2
                    implicitSize: barra.icone
                    source: Quickshell.iconPath(entrada.modelData.app?.icon ?? "", "application-x-executable")
                }

                // Aberto: traço curto; em uso: traço largo na cor de destaque.
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    visible: entrada.modelData.janelas.length > 0
                    width: entrada.ativoAqui ? 18 : 7
                    height: 3
                    radius: 2
                    color: entrada.ativoAqui ? Tema.destaque : Tema.textoFraco
                }
            }
        }
    }

    Row {
        id: direita

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        visible: !barra.escondida
        spacing: 2
        Keys.onEscapePressed: barra.teclado = false
        Keys.onLeftPressed: barra.andar(direita, false)
        Keys.onRightPressed: barra.andar(direita, true)
        Keys.onReleased: evento => barra.soltar(evento)

        // Componentes de outras pessoas que foram ligados em Ajustes > Componentes.
        Repeater {
            model: Preferencias.componentes

            ComponenteBarra {
                required property string modelData

                anchors.verticalCenter: parent.verticalCenter
                ident: modelData
                barra: barra
            }
        }

        // M-18: o programa que está abrindo.
        Text {
            anchors.verticalCenter: parent.verticalCenter
            rightPadding: 8
            visible: Janelas.abrindo !== ""
            text: qsTr("Abrindo %1…").arg(Janelas.abrindo)
            textFormat: Text.PlainText
            color: Tema.textoFraco
            font: Tema.fonte
        }

        Botao {
            visible: Atualizador.emAndamento
            simbolo: "sync"
            rotulo: qsTr("Atualizando")
            nome: qsTr("Atualização em andamento, não desligue o computador")
            onClicado: barra.ajustes.abrir("atualizacoes")
        }

        // Há versão nova, ou falta reiniciar: um sinal discreto, sem abrir nada sozinho.
        Botao {
            readonly property bool reiniciar: Atualizador.reinicio !== "nao" || Atualizador.voltado

            visible: !Atualizador.emAndamento && (reiniciar || Atualizador.avisar)
            simbolo: reiniciar ? "restart_alt" : "update"
            nome: reiniciar ? qsTr("Reinicie para terminar a atualização") : qsTr("Há atualizações do Cx OS")
            onClicado: barra.ajustes.abrir("atualizacoes")
        }

        // Modo avião: o mesmo que o interruptor de Ajustes > Rede desliga.
        Botao {
            visible: !Networking.wifiEnabled
            simbolo: "flight"
            nome: qsTr("Modo avião")
            onClicado: barra.ajustes.abrir("rede")
        }

        Repeater {
            model: SystemTray.items

            Botao {
                id: bandeja

                required property var modelData

                nome: modelData.title || modelData.id
                onClicado: modelData.activate()

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 18
                    source: bandeja.modelData.icon
                }
            }
        }

        Botao {
            simbolo: !barra.ligada ? "wifi_off" : barra.ligada.type === DeviceType.Wifi ? "wifi" : "lan"
            Accessible.name: qsTr("Configurações rápidas")
            onClicado: barra.rapidas.alternar()
        }

        Botao {
            visible: Bluetooth.defaultAdapter?.enabled ?? false
            simbolo: "bluetooth"
            Accessible.name: "Bluetooth"
            onClicado: barra.rapidas.alternar()
        }

        // Clique abre as configurações rápidas; o botão do meio silencia.
        Botao {
            simbolo: !barra.som || barra.som.muted ? "volume_off" : "volume_up"
            Accessible.name: !barra.som || barra.som.muted ? qsTr("Sem som") : qsTr("Som")
            onClicado: barra.rapidas.alternar()
            onMeio: if (barra.som) barra.som.muted = !barra.som.muted
        }

        Botao {
            visible: barra.bateria?.isLaptopBattery ?? false
            // O desenho acompanha a carga e mostra quando está carregando.
            simbolo: {
                const p = barra.bateria?.percentage ?? 1;
                if (!UPower.onBattery)
                    return "battery_charging_full";
                return p <= 0.15 ? "battery_alert" : p <= 0.35 ? "battery_2_bar" : p <= 0.65 ? "battery_4_bar" : p <= 0.9 ? "battery_5_bar" : "battery_full";
            }
            rotulo: `${Math.round((barra.bateria?.percentage ?? 0) * 100)}%`
            nome: qsTr("Bateria %1").arg(rotulo)
            onClicado: barra.rapidas.alternar()
        }

        Botao {
            rotulo: barra.idioma
            Accessible.name: qsTr("Teclado")
            onClicado: barra.ajustes.abrir("teclado")
        }

        Item {
            width: 8
            height: 1
        }

        // Data e hora: abrem a central de notificações.
        Column {
            anchors.verticalCenter: parent.verticalCenter

            TapHandler {
                onTapped: barra.central.alternar()
            }

            Text {
                anchors.right: parent.right
                text: Qt.formatDateTime(relogio.date, Preferencias.relogio12h ? (Preferencias.segundos ? "h:mm:ss AP" : "h:mm AP") : (Preferencias.segundos ? "HH:mm:ss" : "HH:mm"))
                color: Tema.texto
                font: Tema.fonte
            }

            Text {
                visible: Preferencias.mostrarData
                anchors.right: parent.right
                text: Qt.formatDateTime(relogio.date, Qt.locale().dateFormat(Locale.ShortFormat).replace(/y+/, "yyyy"))
                color: Tema.texto
                font.family: Tema.fonte.family
                font.pixelSize: 12
            }
        }

        Item {
            width: 10
            height: 1
        }

        Rectangle {
            width: 8
            height: barra.height
            color: canto.containsMouse ? Tema.linha : "transparent"

            MouseArea {
                id: canto

                anchors.fill: parent
                hoverEnabled: true
                onClicked: Janelas.mostrarAreaDeTrabalho()
            }
        }
    }

    // O menu de um app aberto pelo teclado é comandado daqui.
    Item {
        id: teclasMenu

        Keys.onUpPressed: menuApp.andar(-1)
        Keys.onDownPressed: menuApp.andar(1)
        Keys.onReturnPressed: menuApp.acionar()
        Keys.onEnterPressed: menuApp.acionar()
        Keys.onSpacePressed: menuApp.acionar()
        Keys.onEscapePressed: menuApp.visible = false
    }

    MenuApp {
        id: menuApp

        // Escolhida a opção (ou Esc), o teclado volta para as janelas.
        onVisibleChanged: if (!visible) barra.teclado = false
    }

    Miniaturas {
        id: miniaturas
    }

    // 300 ms parado sobre o app mostra as miniaturas; sair do ícone e delas esconde.
    Timer {
        id: espera

        property Item alvo

        interval: 300
        onTriggered: if (alvo) miniaturas.mostrar(alvo.modelData, alvo) // o ícone pode sumir antes (programa fechado)
    }

    Timer {
        id: sumir

        interval: 250
        onTriggered: {
            if (!miniaturas.sobre && !(miniaturas.alvo?.sobre ?? false))
                miniaturas.esconder();
            else
                restart();
        }
    }
}
