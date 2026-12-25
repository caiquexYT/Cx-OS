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

    // Um ícone por app: os fixados primeiro e, depois, os outros que estiverem abertos.
    readonly property var grupos: {
        const tem = DesktopEntries.applications.values.length; // a lista de apps chega depois da barra
        const lista = [];
        for (const id of Preferencias.fixados) {
            const app = tem ? DesktopEntries.heuristicLookup(id) : null;
            if (app)
                lista.push({ chave: app.id, app: app, janelas: [] });
        }
        for (const t of Hyprland.toplevels.values) {
            if (!(Janelas.minimizada(t) || t.workspace === Hyprland.focusedWorkspace))
                continue;
            let classe = t.wayland?.appId ?? "";
            if (classe === "org.quickshell")
                classe = "cxos-ajustes"; // as janelas do próprio Cx OS
            const app = tem ? DesktopEntries.heuristicLookup(classe) : null;
            const chave = app?.id ?? classe;
            let grupo = lista.find(g => g.chave === chave);
            if (!grupo)
                lista.push(grupo = { chave: chave, app: app, janelas: [] });
            grupo.janelas.push(t);
        }
        return lista;
    }

    function clicar(grupo) {
        if (grupo.janelas.length === 0) {
            grupo.app.execute();
        } else if (grupo.janelas.length === 1) {
            Janelas.clicar(grupo.janelas[0]);
        } else {
            const proxima = grupo.janelas[(grupo.janelas.findIndex(t => t.activated) + 1) % grupo.janelas.length];
            if (Janelas.minimizada(proxima))
                Janelas.restaurar(proxima);
            else
                Janelas.focar(proxima);
        }
    }

    anchors {
        left: true
        right: true
        bottom: !Preferencias.barraTopo
        top: Preferencias.barraTopo
    }
    // Ocultar: a barra encolhe para uma tira e volta quando o mouse encosta embaixo.
    readonly property bool escondida: Preferencias.ocultarBarra && !sobre.hovered
    implicitHeight: escondida ? 2 : Math.round(48 * Tema.densidade)
    exclusionMode: Preferencias.ocultarBarra ? ExclusionMode.Ignore : ExclusionMode.Auto
    color: Tema.vidro
    WlrLayershell.namespace: "cxos-barra"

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

    Rectangle {
        y: Preferencias.barraTopo ? parent.height - 1 : 0
        width: parent.width
        height: 1
        color: Tema.linha
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        x: Preferencias.barraCentro ? (parent.width - width) / 2 : 8
        visible: !barra.escondida
        spacing: 4

        Botao {
            implicitWidth: 44
            implicitHeight: 40
            onClicado: barra.menu.alternar()

            Rectangle {
                anchors.centerIn: parent
                width: 24
                height: 24
                radius: 7
                color: Tema.destaque

                Text {
                    anchors.centerIn: parent
                    text: "Cx"
                    color: "#ffffff"
                    font.family: Tema.fonte.family
                    font.pixelSize: 13
                    font.weight: Font.Bold
                }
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
                font.family: "Material Symbols Outlined"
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
            model: barra.grupos

            Botao {
                id: entrada

                required property var modelData
                readonly property bool ativoAqui: modelData.janelas.some(t => t.activated)

                implicitWidth: 44
                implicitHeight: 40
                ativo: ativoAqui
                onClicado: {
                    miniaturas.esconder();
                    barra.clicar(modelData);
                }
                onMeio: modelData.app?.execute()
                // Botão direito: janelas do app e ações, como no Windows.
                onDireito: {
                    miniaturas.esconder();
                    menuApp.abrir(modelData, entrada);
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
                    implicitSize: 24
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
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        visible: !barra.escondida
        spacing: 2

        Repeater {
            model: SystemTray.items

            Botao {
                id: bandeja

                required property var modelData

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
            visible: barra.som !== null
            simbolo: barra.som?.muted ? "volume_off" : "volume_up"
            Accessible.name: qsTr("Som")
            onClicado: barra.rapidas.alternar()
            onMeio: barra.som.muted = !barra.som.muted
        }

        Botao {
            visible: barra.bateria?.isLaptopBattery ?? false
            simbolo: "battery_full"
            rotulo: `${Math.round((barra.bateria?.percentage ?? 0) * 100)}%`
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
                text: Qt.formatDateTime(relogio.date, "dd/MM/yyyy")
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

    MenuApp {
        id: menuApp
    }

    Miniaturas {
        id: miniaturas
    }

    // 300 ms parado sobre o app mostra as miniaturas; sair do ícone e delas esconde.
    Timer {
        id: espera

        property Item alvo

        interval: 300
        onTriggered: miniaturas.mostrar(alvo.modelData, alvo)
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
