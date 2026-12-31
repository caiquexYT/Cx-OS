// Super+C: modelos visuais. A primeira tela só mostra os modelos (clicar usa, "+" cria, "..." tem as
// ações). "Editar" abre o editor ao lado, com a área de trabalho livre para ver cada mudança.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.cx
import qs.cx.ajustes

Scope {
    id: modelos

    required property var ajustes
    property string aba: "cores"
    property string aviso: ""

    function alternar() {
        if (selecao.active)
            selecao.active = false;
        else
            abrir();
    }

    function abrir() {
        editor.active = false;
        aviso = "";
        selecao.active = true;
    }

    function fechar() {
        selecao.active = false;
        editor.active = false;
    }

    // O editor direto numa aba ("sons", "icones", "bloqueio"...), sem trocar de modelo.
    function verAba(nome) {
        aba = nome;
        aviso = "";
        selecao.active = false;
        editor.active = true;
    }

    // Editar usa o modelo, para cada mudança aparecer na hora.
    function editar(id) {
        Preferencias.aplicarModelo(id);
        selecao.active = false;
        editor.active = true;
    }

    function salvarArquivo(m) {
        const nome = m.nome.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-z0-9]+/g, "-") || "meu";
        exportar.command = ["sh", "-c", "d=$(xdg-user-dir DOCUMENTS 2>/dev/null || echo \"$HOME/Documentos\"); mkdir -p \"$d\" && printf '%s\\n' \"$0\" > \"$d/modelo-cx-$1.json\"", JSON.stringify({ cxos: "modelo", nome: m.nome, valores: Preferencias.paraExportar(m.valores) }, null, 2), nome];
        exportar.running = true;
    }

    Process {
        id: exportar

        onExited: codigo => modelos.aviso = codigo === 0 ? qsTr("Salvo na pasta Documentos.") : qsTr("Não deu para salvar em Documentos.")
    }

    Process {
        id: importar

        command: ["sh", "-c", "d=$(xdg-user-dir DOCUMENTS 2>/dev/null || echo \"$HOME/Documentos\"); for f in \"$d\"/modelo-cx-*.json; do [ -f \"$f\" ] && { head -c 20000 \"$f\"; printf '\\036'; }; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const erros = [];
                const ids = text.split("\u001e").map(t => t.trim()).filter(t => t).map(t => {
                    const id = Preferencias.importarModelo(t);
                    if (Preferencias.ultimoErro)
                        erros.push(Preferencias.ultimoErro);
                    return id;
                }).filter(i => i);
                modelos.aviso = erros.length ? qsTr("Não importei um modelo. %1").arg(erros[0]) : ids.length ? qsTr("Modelos da pasta Documentos: %1.").arg(ids.length) : qsTr("Não achei arquivos modelo-cx-*.json em Documentos.");
            }
        }
    }

    LazyLoader {
        id: selecao

        PanelWindow {
            id: janela

            property var alvo: null // modelo com o menu "..." aberto
            property bool certeza: false
            property string renomeando: ""

            function abrirMenu(modelo, item) {
                const p = item.mapToItem(menuModelo.parent, item.width - menuModelo.width, item.height + 4);
                certeza = false;
                alvo = modelo;
                menuModelo.x = Math.max(8, Math.min(p.x, width - menuModelo.width - 8));
                menuModelo.y = Math.max(8, Math.min(p.y, height - menuModelo.height - 8));
                Qt.callLater(() => (janela.meuAlvo ? itemEditar : itemClonar).forceActiveFocus());
            }

            function fecharMenu() {
                alvo = null;
                folha.forceActiveFocus();
            }

            readonly property bool meuAlvo: !!alvo && Preferencias.meuModelo(alvo.id)

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "#99000000"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "cxos-modelos"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            // Clique fora fecha.
            MouseArea {
                anchors.fill: parent
                onClicked: modelos.fechar()
            }

            // Moldura de um cartão que não é um modelo ("+" e "Importar").
            component Extra: Rectangle {
                id: extra

                property string simbolo
                property string texto

                signal clicado

                width: 240
                height: 150
                radius: Tema.raio + 4
                color: toque.containsMouse || activeFocus ? Tema.cartao : "transparent"
                border.width: activeFocus ? 2 : 1
                border.color: activeFocus ? Tema.foco : Tema.linhaForte
                activeFocusOnTab: true
                Keys.onSpacePressed: clicado()
                Keys.onReturnPressed: clicado()
                Accessible.role: Accessible.Button
                Accessible.name: texto

                Column {
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: extra.simbolo
                        color: Tema.texto
                        font.family: Tema.simbolos
                        font.variableAxes: Tema.eixosSimbolos
                        font.pixelSize: 40
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: extra.texto
                        color: Tema.textoFraco
                        font: Tema.fonte
                    }
                }

                MouseArea {
                    id: toque

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: extra.clicado()
                }
            }

            Paleta {
                id: folha

                anchors.centerIn: parent
                width: Math.min(parent.width - 48, 4 * 240 + 3 * 16 + 48)
                height: conteudo.implicitHeight + 48
                focus: true
                background: Rectangle {
                    radius: Tema.raioDialogo
                    color: Tema.fundo
                    border.color: Tema.linha
                }
                Keys.onEscapePressed: janela.alvo ? janela.fecharMenu() : modelos.fechar()

                // Segura os cliques na folha, para não fecharem o painel.
                MouseArea {
                    anchors.fill: parent
                }

                ColumnLayout {
                    id: conteudo

                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 16

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            Layout.fillWidth: true
                            text: qsTr("Modelos visuais")
                            color: Tema.texto
                            font.family: Tema.fonte.family
                            font.pixelSize: 22
                            font.weight: Font.DemiBold
                        }

                        Botao {
                            simbolo: "close"
                            nome: qsTr("Fechar")
                            onClicado: modelos.fechar()
                        }
                    }

                    Flickable {
                        Layout.fillWidth: true
                        implicitHeight: Math.min(grade.implicitHeight, janela.height - 260)
                        contentHeight: grade.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        ScrollBar.vertical: ScrollBar {}

                        Flow {
                            id: grade

                            width: parent.width
                            spacing: 16

                            Repeater {
                                model: Preferencias.todosModelos

                                Column {
                                    id: cartao

                                    required property var modelData
                                    readonly property bool usado: Preferencias.modeloAtual === modelData.id
                                    readonly property bool renomeia: janela.renomeando === modelData.id

                                    spacing: 6

                                    Rectangle {
                                        id: quadro

                                        width: 240
                                        height: 150
                                        radius: Tema.raio + 4
                                        color: "transparent"
                                        border.width: cartao.usado || activeFocus ? 2 : 1
                                        border.color: activeFocus ? Tema.foco : cartao.usado ? Tema.destaque : Tema.linha
                                        activeFocusOnTab: true
                                        Keys.onSpacePressed: Preferencias.aplicarModelo(cartao.modelData.id)
                                        Keys.onReturnPressed: Preferencias.aplicarModelo(cartao.modelData.id)
                                        Keys.onMenuPressed: janela.abrirMenu(cartao.modelData, mais)
                                        Accessible.role: Accessible.Button
                                        Accessible.name: cartao.modelData.nome

                                        HoverHandler {
                                            id: sobre
                                        }

                                        PreviaModelo {
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            radius: Tema.raio
                                            v: Object.assign({}, Preferencias.fabrica, cartao.modelData.valores)
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                                            onClicked: event => event.button === Qt.RightButton ? janela.abrirMenu(cartao.modelData, mais) : Preferencias.aplicarModelo(cartao.modelData.id)
                                        }

                                        // "..." aparece com o mouse em cima ou com o foco do teclado.
                                        Rectangle {
                                            id: mais

                                            anchors.top: parent.top
                                            anchors.right: parent.right
                                            anchors.margins: 8
                                            width: 36
                                            height: 28
                                            radius: Tema.raio
                                            color: "#cc0b0c0f"
                                            border.width: activeFocus ? 2 : 0
                                            border.color: Tema.foco
                                            opacity: sobre.hovered || activeFocus || quadro.activeFocus || janela.alvo?.id === cartao.modelData.id ? 1 : 0
                                            activeFocusOnTab: true
                                            Keys.onSpacePressed: janela.abrirMenu(cartao.modelData, mais)
                                            Keys.onReturnPressed: janela.abrirMenu(cartao.modelData, mais)
                                            Accessible.role: Accessible.Button
                                            Accessible.name: qsTr("Opções de %1").arg(cartao.modelData.nome)

                                            Text {
                                                anchors.centerIn: parent
                                                text: "more_horiz"
                                                color: "#ffffff"
                                                font.family: Tema.simbolos
                                                font.variableAxes: Tema.eixosSimbolos
                                                font.pixelSize: 22
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                onClicked: janela.abrirMenu(cartao.modelData, mais)
                                            }
                                        }
                                    }

                                    Text {
                                        visible: !cartao.renomeia
                                        width: 240
                                        height: 34
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        elide: Text.ElideRight
                                        textFormat: Text.PlainText
                                        text: cartao.modelData.nome
                                        color: cartao.usado ? Tema.texto : Tema.textoFraco
                                        font: Tema.fonte
                                    }

                                    Loader {
                                        active: cartao.renomeia
                                        visible: active

                                        sourceComponent: Campo {
                                            // Renomear refaz os cartões: guardar o id antes.
                                            function confirmar() {
                                                const id = cartao.modelData.id, novo = text;
                                                if (janela.renomeando !== id)
                                                    return;
                                                janela.renomeando = "";
                                                Preferencias.renomearModelo(id, novo);
                                            }

                                            width: 240
                                            maximumLength: 40
                                            text: cartao.modelData.nome
                                            Accessible.name: qsTr("Nome do modelo")
                                            Component.onCompleted: {
                                                forceActiveFocus();
                                                selectAll();
                                            }
                                            onAccepted: confirmar()
                                            onActiveFocusChanged: if (!activeFocus) confirmar()
                                            Keys.onEscapePressed: janela.renomeando = ""
                                        }
                                    }
                                }
                            }

                            Extra {
                                simbolo: "add"
                                texto: qsTr("Criar modelo")
                                onClicado: modelos.editar(Preferencias.criarModelo())
                            }

                            Extra {
                                simbolo: "upload_file"
                                texto: qsTr("Importar")
                                onClicado: importar.running = true
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        wrapMode: Text.Wrap
                        text: modelos.aviso || qsTr("Clique num modelo para usar. Os três pontos editam, clonam ou excluem.")
                        color: Tema.textoFraco
                        font: Tema.fonte
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                visible: !!janela.alvo
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: janela.fecharMenu()
            }

            // Menu do "...". Escuro e Claro só podem ser clonados: sempre há um modelo para voltar.
            Paleta {
                id: menuModelo

                visible: !!janela.alvo
                width: 220
                height: itens.implicitHeight + 12
                background: Rectangle {
                    radius: Tema.raioJanela
                    color: Tema.cartao
                    border.color: Tema.linhaForte
                }
                Keys.onEscapePressed: janela.fecharMenu()

                component ItemMenu: Botao {
                    width: 208
                    esquerda: true
                    KeyNavigation.up: nextItemInFocusChain(false)
                    KeyNavigation.down: nextItemInFocusChain(true)
                }

                Column {
                    id: itens

                    x: 6
                    y: 6

                    ItemMenu {
                        id: itemEditar

                        visible: janela.meuAlvo
                        simbolo: "edit"
                        rotulo: qsTr("Editar")
                        onClicado: {
                            const id = janela.alvo.id;
                            janela.fecharMenu();
                            modelos.editar(id);
                        }
                    }

                    ItemMenu {
                        id: itemClonar

                        simbolo: "content_copy"
                        rotulo: qsTr("Clonar")
                        onClicado: {
                            const id = janela.alvo.id;
                            janela.fecharMenu();
                            Preferencias.duplicarModelo(id);
                        }
                    }

                    ItemMenu {
                        visible: janela.meuAlvo
                        simbolo: "drive_file_rename_outline"
                        rotulo: qsTr("Renomear")
                        onClicado: {
                            const id = janela.alvo.id;
                            janela.alvo = null;
                            janela.renomeando = id;
                        }
                    }

                    ItemMenu {
                        visible: janela.meuAlvo
                        simbolo: "download"
                        rotulo: qsTr("Exportar")
                        onClicado: {
                            const m = janela.alvo;
                            janela.fecharMenu();
                            modelos.salvarArquivo(m);
                        }
                    }

                    ItemMenu {
                        visible: janela.meuAlvo
                        simbolo: "delete"
                        rotulo: janela.certeza ? qsTr("Excluir mesmo?") : qsTr("Excluir")
                        onClicado: {
                            if (!janela.certeza) {
                                janela.certeza = true;
                                return;
                            }
                            const id = janela.alvo.id;
                            janela.fecharMenu();
                            Preferencias.apagarModelo(id);
                        }
                    }

                    Text {
                        visible: !janela.meuAlvo
                        width: 208
                        leftPadding: 12
                        topPadding: 4
                        bottomPadding: 6
                        wrapMode: Text.Wrap
                        text: qsTr("Escuro e Claro só podem ser clonados.")
                        color: Tema.textoFraco
                        font: Tema.fonte
                    }
                }
            }
        }
    }

    LazyLoader {
        id: editor

        PanelWindow {
            id: lateral

            readonly property var escolhido: Preferencias.modelo(Preferencias.modeloAtual)

            anchors {
                top: true
                bottom: true
                right: true
            }
            margins {
                top: 12
                bottom: 12
                right: 12
            }
            implicitWidth: 640
            exclusionMode: ExclusionMode.Normal
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "cxos-editor"
            // Sem prender o teclado: dá para mexer na área de trabalho com o editor aberto.
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

            // Enquanto a janela da senha de administrador está aberta, o editor sai da frente: por cima
            // dela, escondia a janela e ficava com o teclado.
            property bool cedendo: false
            visible: !cedendo

            // Uma barra de arrastar com nome, para os números.
            component Faixa: Linha {
                id: faixa

                property string chave
                property real de
                property real ate
                property real passo: 0.05

                Deslizante {
                    implicitWidth: 220
                    from: faixa.de
                    to: faixa.ate
                    stepSize: faixa.passo
                    value: Preferencias[faixa.chave]
                    onMoved: Preferencias[faixa.chave] = value
                    Accessible.name: faixa.nome
                }
            }

            component Escolher: Opcao {
                property string chave

                valor: Preferencias[chave]
                onEscolhido: v => Preferencias[chave] = v
            }

            component Chavinha: Liga {
                property string chave

                ligado: Preferencias[chave]
                onMudou: v => Preferencias[chave] = v
            }

            Paleta {
                anchors.fill: parent
                focus: true
                background: Rectangle {
                    radius: Tema.raioDialogo
                    color: Tema.fundo
                    border.color: Tema.linha
                }
                Keys.onEscapePressed: modelos.abrir()

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Botao {
                            simbolo: "arrow_back"
                            rotulo: qsTr("Modelos")
                            onClicado: modelos.abrir()
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: qsTr("Editor visual")
                            color: Tema.texto
                            font.family: Tema.fonte.family
                            font.pixelSize: 18
                            font.weight: Font.DemiBold
                        }

                        Botao {
                            simbolo: "close"
                            nome: qsTr("Fechar")
                            onClicado: modelos.fechar()
                        }
                    }

                    Campo {
                        // Digitar desfaz uma ligação de texto; por isso o nome é reposto a cada troca.
                        readonly property string atual: lateral.escolhido?.nome ?? ""

                        Layout.fillWidth: true
                        maximumLength: 40
                        enabled: Preferencias.meuModelo(Preferencias.modeloAtual)
                        Accessible.name: qsTr("Nome do modelo")
                        onEditingFinished: Preferencias.renomearModelo(Preferencias.modeloAtual, text)
                        onAtualChanged: text = atual
                        Component.onCompleted: text = atual
                    }

                    Text {
                        Layout.fillWidth: true
                        wrapMode: Text.Wrap
                        text: qsTr("Cada mudança aparece na hora e fica guardada neste modelo.")
                        color: Tema.textoFraco
                        font: Tema.fonte
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 4

                        Repeater {
                            model: [["cores", qsTr("Cores")], ["fundo", qsTr("Fundo")], ["relogio", qsTr("Dia e hora")], ["widgets", qsTr("Widgets")], ["bloqueio", qsTr("Tela de bloqueio")], ["barra", qsTr("Barra e menu")], ["janelas", qsTr("Janelas")], ["letras", qsTr("Letras e ponteiro")], ["icones", qsTr("Ícones")], ["sons", qsTr("Sons")]]

                            Botao {
                                required property var modelData

                                rotulo: modelData[1]
                                ativo: modelos.aba === modelData[0]
                                border.width: activeFocus ? 2 : 1
                                border.color: activeFocus ? Tema.foco : ativo ? Tema.destaque : Tema.linha
                                onClicado: modelos.aba = modelData[0]
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Tema.raioJanela
                        color: Tema.cartao
                        border.color: Tema.linha

                        Flickable {
                            id: rolagem

                            anchors.fill: parent
                            anchors.margins: 14
                            contentHeight: opcoes.item?.implicitHeight ?? 0
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds
                            ScrollBar.vertical: ScrollBar {}

                            Loader {
                                id: opcoes

                                width: parent.width - 14
                                sourceComponent: ({ cores: abaCores, fundo: abaFundo, relogio: abaRelogio, widgets: abaWidgets, bloqueio: abaBloqueio, barra: abaBarra, janelas: abaJanelas, letras: abaLetras, icones: abaIcones, sons: abaSons })[modelos.aba]
                                onSourceComponentChanged: rolagem.contentY = 0
                            }
                        }
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignRight
                        spacing: 8

                        Acao {
                            text: qsTr("Desfazer")
                            onClicked: Preferencias.desfazer()
                        }

                        Acao {
                            text: qsTr("Restaurar esta parte")
                            onClicked: Preferencias.restaurarParte(modelos.aba)
                        }
                    }
                }
            }

            Component {
                id: abaCores

                ColumnLayout {
                    spacing: 0

                    Escolher {
                        nome: qsTr("Claro ou escuro")
                        detalhe: qsTr("Automático: claro de dia e escuro das 18h às 6h.")
                        chave: "tema"
                        valores: ["auto", "claro", "escuro"]
                        nomes: [qsTr("Automático"), qsTr("Claro"), qsTr("Escuro")]
                    }

                    Linha {
                        nome: qsTr("Cor de destaque")

                        EscolhaDeCor {
                            semAutomatica: true
                            valor: Preferencias.destaque
                            opcoes: Preferencias.destaques.map((d, i) => [d[0], d[2], i === 0 && Tema.escuro ? d[3] : d[0]])
                            onEscolhido: cor => Preferencias.destaque = cor
                        }
                    }

                    Chavinha {
                        nome: qsTr("Alto contraste")
                        chave: "altoContraste"
                    }
                }
            }

            Component {
                id: abaFundo

                ColumnLayout {
                    spacing: 0

                    Fundos {
                        Layout.fillWidth: true
                        onEscolhido: caminho => Preferencias.papel = caminho
                    }

                    Linha {
                        nome: qsTr("Cor das ondas")

                        EscolhaDeCor {
                            valor: Preferencias.corFundo
                            opcoes: [["#808080", qsTr("Cinza")]].concat(Preferencias.destaques.slice(1, 5).map(d => [d[0], d[2]]))
                            onEscolhido: cor => Preferencias.corFundo = cor
                        }
                    }

                    Chavinha {
                        nome: qsTr("Ondas em movimento")
                        detalhe: qsTr("Custo de placa de vídeo com a área de trabalho livre; param na bateria.")
                        chave: "animarFundo"
                    }
                }
            }

            Component {
                id: abaRelogio

                ColumnLayout {
                    spacing: 0

                    Chavinha {
                        nome: qsTr("Exibir o dia e a hora")
                        chave: "mostrarDiaHora"
                    }

                    OpcoesRelogio {
                        Layout.fillWidth: true
                        visible: Preferencias.mostrarDiaHora
                    }
                }
            }

            Component {
                id: abaWidgets

                ColumnLayout {
                    spacing: 0

                    Chavinha {
                        nome: qsTr("Notas")
                        detalhe: qsTr("Um bloco para escrever na área de trabalho. Arraste pelo título.")
                        chave: "mostrarNotas"
                    }

                    Chavinha {
                        nome: qsTr("Uso do computador")
                        detalhe: qsTr("Processador e memória, conferidos a cada 2 segundos.")
                        chave: "mostrarUso"
                    }

                    Chavinha {
                        nome: qsTr("Calendário")
                        detalhe: qsTr("O mês atual.")
                        chave: "mostrarCalendario"
                    }

                    Chavinha {
                        nome: qsTr("Tocando agora")
                        detalhe: qsTr("Música ou vídeo, com voltar, pausar e avançar.")
                        chave: "mostrarMusica"
                    }

                    Chavinha {
                        nome: qsTr("Porta-retrato")
                        detalhe: qsTr("Fotos da pasta Imagens. Clique para passar.")
                        chave: "mostrarFotos"
                    }

                    Escolher {
                        nome: qsTr("Trocar de foto a cada")
                        enabled: Preferencias.mostrarFotos
                        chave: "fotosMinutos"
                        valores: [1, 5, 30]
                        nomes: [qsTr("1 minuto"), qsTr("5 minutos"), qsTr("30 minutos")]
                    }

                    Faixa {
                        nome: qsTr("Opacidade dos widgets")
                        chave: "widgetsOpacidade"
                        de: 0.5
                        ate: 1
                    }
                }
            }

            Component {
                id: abaBloqueio

                ColumnLayout {
                    spacing: 0

                    Escolher {
                        nome: qsTr("Fundo do bloqueio")
                        chave: "bloqueioFundo"
                        valores: ["area", "ondas", "cor"]
                        nomes: [qsTr("Igual à área de trabalho"), qsTr("Ondas paradas"), qsTr("Cor lisa")]
                    }

                    Escolher {
                        nome: qsTr("Tamanho da hora")
                        chave: "bloqueioRelogio"
                        valores: ["normal", "grande"]
                        nomes: [qsTr("Normal"), qsTr("Grande")]
                    }

                    Chavinha {
                        nome: qsTr("Mostrar a data")
                        chave: "bloqueioData"
                    }

                    Chavinha {
                        nome: qsTr("Mostrar a inicial do nome")
                        detalhe: qsTr("Super+L bloqueia para ver.")
                        chave: "bloqueioAvatar"
                    }

                    Linha {
                        nome: qsTr("Mensagem na tela")
                        detalhe: qsTr("Por exemplo, a quem devolver o computador. Quem passar vê.")

                        Campo {
                            readonly property string atual: Preferencias.bloqueioMensagem

                            implicitWidth: 240
                            maximumLength: 80
                            Accessible.name: qsTr("Mensagem na tela de bloqueio")
                            onAtualChanged: text = atual
                            Component.onCompleted: text = atual
                            onEditingFinished: Preferencias.bloqueioMensagem = text
                        }
                    }

                    Linha {
                        nome: qsTr("Tela de entrada (quando liga)")
                        detalhe: entradaGravar.aviso || qsTr("Usa o fundo, a hora, a data e a mensagem daqui. Pede a senha de administrador.")

                        Acao {
                            text: qsTr("Usar lá também")
                            enabled: !entradaGravar.running
                            onClicked: entradaGravar.gravar(false)
                        }

                        Acao {
                            text: qsTr("Padrão")
                            enabled: !entradaGravar.running
                            onClicked: entradaGravar.gravar(true)
                        }
                    }

                    Process {
                        id: entradaGravar

                        property string aviso

                        onRunningChanged: lateral.cedendo = running

                        // A foto vai pela entrada padrão: o ajudante, como administrador, não abre arquivo da pessoa.
                        function gravar(padrao) {
                            const foto = !padrao && Preferencias.bloqueioFundo === "area" && Preferencias.papel;
                            const args = padrao ? ["padrao"] : [`data=${Preferencias.bloqueioData ? 1 : 0}`, `h12=${Preferencias.relogio12h ? 1 : 0}`, `relogio=${Preferencias.bloqueioRelogio}`, `fundo=${foto ? "foto" : Preferencias.bloqueioFundo === "cor" ? "cor" : "ondas"}`, `cor=${Preferencias.corFundo || "#0b0c0f"}`, `mensagem=${Preferencias.bloqueioMensagem}`];
                            aviso = "";
                            command = ["sh", "-c", 'f=$0; [ -f "$f" ] || f=/dev/null; exec pkexec /usr/lib/cxos/entrada "$@" <"$f"', foto ? Preferencias.papelDesfocado : "/dev/null"].concat(args);
                            running = true;
                        }

                        onExited: codigo => aviso = codigo === 0 ? qsTr("Pronto: a tela de entrada mudou.") : qsTr("Nada mudou na tela de entrada.")
                    }
                }
            }

            Component {
                id: abaIcones

                ColumnLayout {
                    spacing: 0

                    Escolher {
                        nome: qsTr("Desenho dos símbolos")
                        detalhe: qsTr("Os símbolos da barra, do menu e dos Ajustes.")
                        chave: "simbolos"
                        valores: ["fluent", "contorno", "arredondado", "reto"]
                        nomes: ["Fluent", qsTr("Contorno"), qsTr("Arredondado"), qsTr("Reto")]
                    }

                    Chavinha {
                        nome: qsTr("Símbolos preenchidos")
                        chave: "simbolosCheios"
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.topMargin: 10
                        horizontalAlignment: Text.AlignHCenter
                        text: "home search settings folder wifi volume_up power_settings_new"
                        color: Tema.texto
                        font.family: Tema.simbolos
                        font.variableAxes: Tema.eixosSimbolos
                        font.pixelSize: 28
                        wrapMode: Text.Wrap
                        Accessible.ignored: true
                    }

                    Escolher {
                        nome: qsTr("Ícones dos programas")
                        detalhe: qsTr("A barra fecha e abre de novo para trocar.")
                        chave: "temaIcones"
                        valores: ["Papirus", "Adwaita"]
                        nomes: [qsTr("Papirus (coloridos)"), qsTr("Os de cada programa")]
                    }
                }
            }

            Component {
                id: abaSons

                ColumnLayout {
                    spacing: 0

                    Opcao {
                        nome: qsTr("Sons do sistema")
                        detalhe: qsTr("Feitos para o Cx OS. Vêm desligados.")
                        valor: Preferencias.somConjunto
                        valores: ["nenhum", "suave", "nitido"]
                        nomes: [qsTr("Sem sons"), qsTr("Suave"), qsTr("Nítido")]
                        onEscolhido: v => {
                            Preferencias.somConjunto = v;
                            Som.tocar("avisos");
                        }
                    }

                    Repeater {
                        model: [["somEntrada", "entrada", qsTr("Ao entrar")], ["somAvisos", "avisos", qsTr("Notificações")], ["somCaptura", "captura", qsTr("Captura de tela")], ["somVolume", "volume", qsTr("Ao mudar o volume")], ["somErro", "erro", qsTr("Senha errada")]]

                        Liga {
                            required property var modelData

                            nome: modelData[2]
                            enabled: Preferencias.somConjunto !== "nenhum"
                            ligado: Preferencias[modelData[0]]
                            onMudou: v => {
                                Preferencias[modelData[0]] = v;
                                Som.tocar(modelData[1]); // ligar já faz ouvir
                            }
                        }
                    }
                }
            }

            Component {
                id: abaBarra

                ColumnLayout {
                    spacing: 0

                    Escolher {
                        nome: qsTr("Posição da barra")
                        chave: "barraTopo"
                        valores: [false, true]
                        nomes: [qsTr("Embaixo"), qsTr("Em cima")]
                    }

                    Escolher {
                        nome: qsTr("Posição dos ícones")
                        chave: "barraCentro"
                        valores: [true, false]
                        nomes: [qsTr("No centro"), qsTr("À esquerda")]
                    }

                    Escolher {
                        nome: qsTr("Tamanho da barra")
                        chave: "barraAltura"
                        valores: ["pequena", "normal", "grande"]
                        nomes: [qsTr("Pequena"), qsTr("Normal"), qsTr("Grande")]
                    }

                    Escolher {
                        nome: qsTr("Tamanho dos ícones")
                        chave: "iconeTamanho"
                        valores: ["pequeno", "normal", "grande"]
                        nomes: [qsTr("Pequenos"), qsTr("Normais"), qsTr("Grandes")]
                    }

                    Chavinha {
                        nome: qsTr("Caixa de pesquisa")
                        chave: "mostrarPesquisa"
                    }

                    Chavinha {
                        nome: qsTr("Data embaixo do relógio")
                        chave: "mostrarData"
                    }

                    Chavinha {
                        nome: qsTr("Segundos no relógio")
                        chave: "segundos"
                    }

                    Chavinha {
                        nome: qsTr("Esconder a barra sozinha")
                        chave: "ocultarBarra"
                    }

                    Chavinha {
                        nome: qsTr("Arquivos recentes no menu")
                        chave: "mostrarRecentes"
                    }

                    Faixa {
                        nome: qsTr("Tempo dos avisos (segundos)")
                        detalhe: qsTr("%1 s").arg(Preferencias.avisoSegundos)
                        chave: "avisoSegundos"
                        de: 2
                        ate: 30
                        passo: 1
                    }

                    Linha {
                        nome: qsTr("Apps fixados na barra")

                        Acao {
                            text: qsTr("Escolher")
                            onClicked: {
                                modelos.fechar();
                                modelos.ajustes.abrir("barra");
                            }
                        }
                    }
                }
            }

            Component {
                id: abaJanelas

                ColumnLayout {
                    spacing: 0

                    Escolher {
                        nome: qsTr("Cantos")
                        chave: "cantos"
                        valores: ["quadrado", "padrao", "arredondado"]
                        nomes: [qsTr("Quadrados"), qsTr("Padrão"), qsTr("Arredondados")]
                    }

                    Chavinha {
                        nome: qsTr("Sombras")
                        detalhe: qsTr("Custo baixo de placa de vídeo.")
                        chave: "sombras"
                    }

                    Escolher {
                        nome: qsTr("Barra e menu")
                        detalhe: Preferencias.material === "vidro" ? qsTr("Vidro desfoca o fundo: custo alto de placa de vídeo e memória.") : qsTr("Sem custo.")
                        chave: "material"
                        valores: ["solido", "tingido", "vidro"]
                        nomes: [qsTr("Sólidos"), qsTr("Tingidos"), qsTr("Vidro")]
                    }

                    Faixa {
                        visible: Preferencias.material === "vidro"
                        nome: qsTr("Quanto o vidro cobre")
                        chave: "opacidadeVidro"
                        de: 0.5
                        ate: 1
                    }

                    Faixa {
                        nome: qsTr("Opacidade das janelas")
                        detalhe: Preferencias.opacidadeJanelas < 1 ? qsTr("Janelas transparentes: custo médio de placa de vídeo.") : ""
                        chave: "opacidadeJanelas"
                        de: 0.7
                        ate: 1
                    }

                    Escolher {
                        nome: qsTr("Borda das janelas")
                        chave: "borda"
                        valores: [0, 1, 2, 3]
                        nomes: [qsTr("Sem borda"), qsTr("Fina"), qsTr("Média"), qsTr("Grossa")]
                    }

                    Chavinha {
                        nome: qsTr("Borda na cor de destaque")
                        chave: "bordaDestaque"
                    }

                    Escolher {
                        nome: qsTr("Barra de título")
                        chave: "tituloAltura"
                        valores: ["pequena", "normal", "grande"]
                        nomes: [qsTr("Pequena"), qsTr("Normal"), qsTr("Grande")]
                    }

                    Escolher {
                        nome: qsTr("Botões da janela")
                        chave: "botoesEsquerda"
                        valores: [false, true]
                        nomes: [qsTr("À direita"), qsTr("À esquerda")]
                    }

                    Escolher {
                        nome: qsTr("Título da janela")
                        chave: "tituloCentro"
                        valores: [false, true]
                        nomes: [qsTr("À esquerda"), qsTr("No centro")]
                    }

                    Escolher {
                        nome: qsTr("Movimento")
                        chave: "movimento"
                        valores: ["normal", "reduzido", "nenhum"]
                        nomes: [qsTr("Normal"), qsTr("Reduzido"), qsTr("Nenhum")]
                    }

                    Escolher {
                        nome: qsTr("Espaço entre os itens")
                        chave: "densidade"
                        valores: ["compacta", "normal", "confortavel"]
                        nomes: [qsTr("Apertado"), qsTr("Normal"), qsTr("Folgado")]
                    }
                }
            }

            Component {
                id: abaLetras

                ColumnLayout {
                    spacing: 0

                    Escolher {
                        nome: qsTr("Fonte")
                        detalhe: qsTr("Vale para o sistema, os títulos das janelas e os aplicativos.")
                        chave: "fonte"
                        valores: Preferencias.fontes
                        nomes: Preferencias.fontes
                    }

                    Escolher {
                        nome: qsTr("Tamanho das letras nos aplicativos")
                        chave: "textoEscala"
                        valores: [1, 1.25, 1.5, 2]
                        nomes: [qsTr("Normal"), qsTr("Grande"), qsTr("Maior"), qsTr("Muito grande")]
                    }

                    Escolher {
                        nome: qsTr("Tamanho do ponteiro")
                        chave: "cursorTamanho"
                        valores: [24, 32, 48, 64]
                        nomes: [qsTr("Normal"), qsTr("Grande"), qsTr("Maior"), qsTr("Muito grande")]
                    }
                }
            }
        }
    }
}
