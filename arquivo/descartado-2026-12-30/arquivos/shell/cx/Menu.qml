// Menu iniciar no estilo do Windows 11: pesquisa, apps fixados, arquivos recentes e, embaixo,
// a pessoa e os botões de bloquear, sair, reiniciar e desligar. Só existe enquanto está aberto.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.cx

LazyLoader {
    id: menu

    required property var bloqueio
    required property var ajustes

    property string inicial // o que foi digitado na área de trabalho, para já começar a busca

    function alternar() {
        active = !active;
    }

    function digitar(texto) {
        inicial += texto; // teclas rápidas chegam à área de trabalho antes de o menu pegar o teclado
        active = true;
    }

    function fechar() {
        active = false;
    }

    PanelWindow {
        id: janela

        // Ferramentas que vêm junto de outros pacotes e só confundem quem usa.
        readonly property var ocultos: ["qv4l2", "qvidcap", "xfce4-about", "footclient", "foot-server"]
        readonly property var idsSugeridos: ["org.gnome.Nautilus", "firefox", "libreoffice-writer", "libreoffice-calc", "libreoffice-impress", "org.gnome.TextEditor", "org.gnome.Loupe", "mpv", "org.gnome.Papers", "org.gnome.Calculator", "org.gnome.Software", "cxos-ajustes"]
        // Os fixados pela pessoa primeiro; o resto da grade é completado com os sugeridos.
        readonly property var idsFixados: [...new Set(Preferencias.fixados.concat(idsSugeridos))].slice(0, 18)
        readonly property var fixados: DesktopEntries.applications.values.length ? idsFixados.map(id => DesktopEntries.heuristicLookup(id)).filter(a => a) : []
        property bool todos: false
        readonly property bool listando: todos || busca.text !== ""
        property var recentes: []
        // Sem acentos e sem maiúsculas; vale o nome, a descrição, as palavras-chave e o id ("calc" acha a calculadora).
        readonly property var apps: {
            const q = simples(busca.text);
            const comeca = a => simples(a.name).startsWith(q) || simples(a.id).split(".").pop().startsWith(q) ? 0 : 1;
            return DesktopEntries.applications.values.filter(a => !a.noDisplay && !ocultos.includes(a.id) && simples(`${a.name} ${a.genericName} ${a.comment} ${a.id} ${a.keywords.join(" ")}`).includes(q)).sort((a, b) => comeca(a) - comeca(b) || a.name.localeCompare(b.name));
        }

        // Busca: conta, apps, ajustes e arquivos da pasta pessoal (sem indexador: procura na hora).
        property var arquivos: []
        readonly property var resultados: {
            const q = simples(busca.text).trim();
            if (q === "")
                return apps;
            const conta = calcular(busca.text);
            const contas = conta === "" ? [] : [{ id: "", name: `= ${conta}`, icon: "accessories-calculator", dica: qsTr("Copiar resultado"), execute: () => Quickshell.execDetached(["wl-copy", conta]) }];
            const achados = q.length < 2 ? [] : (menu.ajustes?.indice ?? []).filter(s => simples(`${s.nome} ${s.termos}`).includes(q)).slice(0, 4)
                .map(s => ({ id: "", name: s.nome, icon: "preferences-system", dica: qsTr("Ajustes"), execute: () => menu.ajustes.abrir(s.id) }));
            return [...contas, ...apps, ...achados, ...arquivos];
        }

        // Só números e + - * / ( ): no Brasil "1.500" é mil e quinhentos e a vírgula é o decimal.
        function calcular(texto) {
            const conta = texto.replace(/(\d)\.(?=\d{3}(\D|$))/g, "$1").replace(/,/g, ".").replace(/x/g, "*").trim();
            if (!/^[\d\s.()+*\/-]+$/.test(conta) || !/[\d)]\s*[+*\/-]\s*[\d(-]/.test(conta) || /\/\/|\/\*|\*\*/.test(conta))
                return "";
            try {
                const r = Number(Function(`return (${conta});`)());
                return Number.isFinite(r) ? String(Math.round(r * 1e10) / 1e10).replace(".", ",") : "";
            } catch (e) {
                return "";
            }
        }

        Timer {
            id: esperaBusca

            interval: 300
            onTriggered: {
                const q = busca.text.trim().replace(/[\\*?\[\]]/g, "\\$&");
                procurarArquivos.running = false;
                if (q.length < 3)
                    return;
                const casa = Quickshell.env("HOME");
                procurarArquivos.command = ["find", casa, "-mindepth", "1", "-maxdepth", "4", "-name", ".*", "-prune", "-o", "-iname", `*${q}*`, "-print"];
                procurarArquivos.running = true;
            }
        }

        Process {
            id: procurarArquivos

            stdout: StdioCollector {
                onStreamFinished: janela.arquivos = text.split("\n").filter(c => c).slice(0, 6).map(c => ({ id: "", name: c.split("/").pop(), icon: "text-x-generic", dica: c.replace(Quickshell.env("HOME"), "~"), execute: () => Quickshell.execDetached(["xdg-open", c]) }))
            }
        }

        function simples(texto) {
            return texto.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
        }

        function abrir(app) {
            if (!app)
                return;
            Janelas.abrirApp(app);
            menu.fechar();
        }

        function abrirArquivo(caminho) {
            Quickshell.execDetached(["xdg-open", caminho]);
            menu.fechar();
        }

        // Os recentes que os apps GTK gravam (padrão freedesktop).
        function lerRecentes(xbel) {
            const itens = [];
            const re = /<bookmark href="file:\/\/([^"]+)"[^>]*?modified="([^"]+)"[\s\S]*?<\/bookmark>/g;
            let m; // o JavaScript do Qt não tem matchAll
            while ((m = re.exec(xbel)) !== null) {
                const tipo = m[0].match(/mime-type type="([^"]+)"/)?.[1] ?? "text/plain";
                let caminho = m[1].replace(/&amp;/g, "&").replace(/&apos;/g, "'");
                try {
                    caminho = decodeURIComponent(caminho);
                } catch (e) {}
                itens.push({ caminho: caminho, nome: caminho.split("/").pop(), tipo: tipo, quando: new Date(m[2]) });
            }
            return itens.sort((a, b) => b.quando - a.quando).slice(0, 6);
        }

        function quandoFoi(data) {
            const min = Math.floor((Date.now() - data) / 60000);
            if (min < 1)
                return qsTr("agora");
            if (min < 60)
                return qsTr("há %1 min").arg(min);
            if (min < 24 * 60)
                return qsTr("há %1 h").arg(Math.floor(min / 60));
            return Qt.formatDateTime(data, "dd/MM");
        }

        anchors {
            bottom: !Preferencias.barraTopo
            top: Preferencias.barraTopo
        }
        margins {
            bottom: 12
            top: 12
        }
        implicitWidth: 640
        implicitHeight: Math.min(700, (screen?.height ?? 800) - 80)
        exclusionMode: ExclusionMode.Normal
        color: "transparent"
        WlrLayershell.namespace: "cxos-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        FileView {
            path: `${Quickshell.env("HOME")}/.local/share/recently-used.xbel`
            printErrors: false
            onLoaded: janela.recentes = janela.lerRecentes(text())
        }

        HyprlandFocusGrab {
            windows: [janela]
            active: true
            onCleared: menu.fechar()
        }

        Rectangle {
            anchors.fill: parent
            radius: 14 * Tema.fator
            color: Tema.vidro
            border.color: Tema.linha
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 12

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 40
                radius: 20
                color: Tema.cartao
                border.color: busca.activeFocus ? Tema.destaque : Tema.linha

                Text {
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: "search"
                    color: Tema.textoFraco
                    font.family: Tema.simbolos
                    font.variableAxes: Tema.eixosSimbolos
                    font.pixelSize: 18
                }

                TextInput {
                    id: busca

                    anchors.fill: parent
                    anchors.leftMargin: 42
                    anchors.rightMargin: 16
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    focus: true
                    color: Tema.texto
                    font.family: Tema.fonte.family
                    font.pixelSize: 14
                    onTextChanged: {
                        lista.currentIndex = 0;
                        janela.arquivos = [];
                        esperaBusca.restart();
                    }
                    onAccepted: {
                        if (janela.listando)
                            janela.abrir(janela.resultados[lista.currentIndex]);
                    }
                    Keys.onEscapePressed: menu.fechar()
                    Keys.onDownPressed: lista.incrementCurrentIndex()
                    Keys.onUpPressed: lista.decrementCurrentIndex()
                    Component.onCompleted: {
                        forceActiveFocus();
                        text = menu.inicial; // digitado na área de trabalho, antes de o menu abrir
                        menu.inicial = "";
                    }

                    Connections {
                        target: menu

                        function onInicialChanged() {
                            if (menu.inicial === "")
                                return;
                            busca.text += menu.inicial;
                            menu.inicial = "";
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: busca.text === ""
                        text: qsTr("Pesquisar apps, arquivos, ajustes ou contas")
                        color: Tema.textoFraco
                        font: busca.font
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 12

                Text {
                    Layout.fillWidth: true
                    text: busca.text !== "" ? qsTr("Resultados") : janela.todos ? qsTr("Todos os apps") : qsTr("Fixados")
                    color: Tema.texto
                    font.family: Tema.fonte.family
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                Botao {
                    visible: busca.text === ""
                    rotulo: janela.todos ? qsTr("‹  Voltar") : qsTr("Todos os apps  ›")
                    onClicado: janela.todos = !janela.todos
                }
            }

            ListView {
                id: lista

                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: janela.listando
                clip: true
                model: janela.resultados
                keyNavigationWraps: true

                delegate: Rectangle {
                    id: linha

                    required property var modelData
                    required property int index

                    width: ListView.view.width
                    height: 40 * Tema.densidade
                    radius: Tema.raio
                    color: ListView.isCurrentItem || toque.containsMouse ? Tema.cartao : "transparent"

                    IconImage {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 24
                        source: Quickshell.iconPath(linha.modelData.icon, "application-x-executable")
                    }

                    Text {
                        x: 48
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width / 2 - 56
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: linha.modelData.name
                        color: Tema.texto
                        font: Tema.fonte
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, parent.width / 2)
                        visible: linha.modelData.id === ""
                        text: linha.modelData.dica ?? ""
                        textFormat: Text.PlainText
                        elide: Text.ElideMiddle
                        color: Tema.textoFraco
                        font.family: Tema.fonte.family
                        font.pixelSize: 11
                    }

                    // Alfinete: este app está fixado na barra (botão direito muda).
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Preferencias.fixado(linha.modelData.id)
                        text: "keep"
                        color: Tema.textoFraco
                        font.family: Tema.simbolos
                        font.variableAxes: Tema.eixosSimbolos
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: toque

                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: event => {
                            if (event.button === Qt.RightButton && linha.modelData.id !== "")
                                Preferencias.fixar(linha.modelData.id, !Preferencias.fixado(linha.modelData.id));
                            else
                                janela.abrir(linha.modelData);
                        }
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                visible: !janela.listando
                columns: 6
                columnSpacing: 0
                rowSpacing: 4

                Repeater {
                    model: janela.fixados

                    Rectangle {
                        id: fixado

                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        implicitHeight: 100
                        radius: Tema.raio
                        color: area.containsMouse || activeFocus ? Tema.cartao : "transparent"
                        border.width: activeFocus ? 2 : 0
                        border.color: Tema.foco
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData.name
                        Accessible.onPressAction: janela.abrir(modelData)
                        Keys.onReturnPressed: janela.abrir(modelData)
                        Keys.onEnterPressed: janela.abrir(modelData)
                        Keys.onSpacePressed: janela.abrir(modelData)
                        Keys.onEscapePressed: menu.fechar()

                        IconImage {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 12
                            implicitSize: 44
                            source: Quickshell.iconPath(fixado.modelData.icon, "application-x-executable")
                        }

                        Text {
                            x: 4
                            y: 64
                            width: parent.width - 8
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            text: fixado.modelData.name
                            color: Tema.texto
                            font.family: Tema.fonte.family
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: area

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: janela.abrir(fixado.modelData)
                        }
                    }
                }
            }

            Text {
                Layout.leftMargin: 12
                Layout.topMargin: 8
                visible: !janela.listando && Preferencias.mostrarRecentes && janela.recentes.length > 0
                text: qsTr("Recentes")
                color: Tema.texto
                font.family: Tema.fonte.family
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            GridLayout {
                Layout.fillWidth: true
                visible: !janela.listando && Preferencias.mostrarRecentes
                columns: 2
                columnSpacing: 8
                rowSpacing: 4

                Repeater {
                    model: janela.recentes

                    Rectangle {
                        id: recente

                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        implicitHeight: 48
                        radius: Tema.raio
                        color: sobre.containsMouse || activeFocus ? Tema.cartao : "transparent"
                        border.width: activeFocus ? 2 : 0
                        border.color: Tema.foco
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData.nome
                        Accessible.onPressAction: janela.abrirArquivo(modelData.caminho)
                        Keys.onReturnPressed: janela.abrirArquivo(modelData.caminho)
                        Keys.onEnterPressed: janela.abrirArquivo(modelData.caminho)
                        Keys.onSpacePressed: janela.abrirArquivo(modelData.caminho)
                        Keys.onEscapePressed: menu.fechar()

                        IconImage {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            implicitSize: 32
                            source: Quickshell.iconPath(recente.modelData.tipo.replace("/", "-"), "text-x-generic")
                        }

                        Text {
                            x: 52
                            y: 7
                            width: parent.width - 60
                            elide: Text.ElideMiddle
                            text: recente.modelData.nome
                            textFormat: Text.PlainText
                            color: Tema.texto
                            font: Tema.fonte
                        }

                        Text {
                            x: 52
                            y: 27
                            text: janela.quandoFoi(recente.modelData.quando)
                            color: Tema.textoFraco
                            font.family: Tema.fonte.family
                            font.pixelSize: 11
                        }

                        MouseArea {
                            id: sobre

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: janela.abrirArquivo(recente.modelData.caminho)
                        }
                    }
                }
            }

            Item {
                Layout.fillHeight: true
                visible: !janela.listando
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Tema.linha
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Rectangle {
                    implicitWidth: 32
                    implicitHeight: 32
                    radius: 16
                    color: Tema.destaque

                    Text {
                        anchors.centerIn: parent
                        text: (Quickshell.env("USER") ?? "").charAt(0).toUpperCase()
                        color: Tema.destaqueContraste
                        font.family: Tema.fonte.family
                        font.weight: Font.DemiBold
                    }
                }

                Text {
                    Layout.fillWidth: true
                    Layout.leftMargin: 8
                    elide: Text.ElideRight
                    text: Quickshell.env("USER") ?? ""
                    color: Tema.texto
                    font: Tema.fonte
                }

                Botao {
                    visible: !Preferencias.aoVivo
                    simbolo: "lock"
                    rotulo: qsTr("Bloquear")
                    onClicado: {
                        menu.fechar();
                        menu.bloqueio.bloquear();
                    }
                }

                Botao {
                    simbolo: "logout"
                    rotulo: qsTr("Sair")
                    onClicado: {
                        Janelas.acordar(); // programa pausado (N-04) não se fecha
                        Hyprland.dispatch("hl.dsp.exit()");
                    }
                }

                Botao {
                    visible: Preferencias.temWindows
                    simbolo: "desktop_windows"
                    rotulo: qsTr("Windows")
                    Accessible.name: qsTr("Reiniciar no Windows")
                    onClicado: {
                        Janelas.acordar();
                        Preferencias.reiniciarNoWindows();
                    }
                }

                Botao {
                    simbolo: "restart_alt"
                    rotulo: qsTr("Reiniciar")
                    onClicado: {
                        Janelas.acordar();
                        Quickshell.execDetached(["systemctl", "reboot"]);
                    }
                }

                Botao {
                    simbolo: "power_settings_new"
                    rotulo: qsTr("Desligar")
                    onClicado: {
                        Janelas.acordar();
                        Quickshell.execDetached(["systemctl", "poweroff"]);
                    }
                }
            }
        }
    }
}
