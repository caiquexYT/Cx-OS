// Super+C: modelos visuais. Escolher um muda o visual inteiro; "+" cria o seu, que guarda cada
// mudança feita aqui (ou em qualquer outro lugar) enquanto estiver em uso.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.cx
import qs.cx.ajustes

LazyLoader {
    id: modelos

    required property var ajustes
    property string aba: "cores"
    property string aviso: ""

    function alternar() {
        active = !active;
    }

    function abrir() {
        active = true;
    }

    PanelWindow {
        id: janela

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

        readonly property var escolhido: Preferencias.modelo(Preferencias.modeloAtual)
        readonly property bool meu: Preferencias.meuModelo(Preferencias.modeloAtual)

        // Clique fora fecha.
        MouseArea {
            anchors.fill: parent
            onClicked: modelos.active = false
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
                    const ids = text.split("\u001e").map(t => t.trim()).filter(t => t).map(t => Preferencias.importarModelo(t)).filter(i => i);
                    if (ids.length)
                        Preferencias.aplicarModelo(ids[ids.length - 1]);
                    modelos.aviso = ids.length ? qsTr("Modelos da pasta Documentos: %1.").arg(ids.length) : qsTr("Não achei arquivos modelo-cx-*.json em Documentos.");
                }
            }
        }

        function salvarArquivo() {
            const m = escolhido;
            const nome = m.nome.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-z0-9]+/g, "-") || "meu";
            exportar.command = ["sh", "-c", "d=$(xdg-user-dir DOCUMENTS 2>/dev/null || echo \"$HOME/Documentos\"); mkdir -p \"$d\" && printf '%s\\n' \"$0\" > \"$d/modelo-cx-$1.json\"", JSON.stringify({ cxos: "modelo", nome: m.nome, valores: m.valores }, null, 2), nome];
            exportar.running = true;
        }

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
            id: folha

            anchors.centerIn: parent
            width: Math.min(parent.width - 48, 1040)
            height: Math.min(parent.height - 96, 760)
            focus: true
            background: Rectangle {
                radius: Tema.raioDialogo
                color: Tema.fundo
                border.color: Tema.linha
            }
            Keys.onEscapePressed: modelos.active = false

            // Segura os cliques na folha, para não fecharem o painel.
            MouseArea {
                anchors.fill: parent
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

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
                        onClicado: modelos.active = false
                    }
                }

                // Os modelos, com o desenho de cada um, e o "+".
                Flickable {
                    Layout.fillWidth: true
                    implicitHeight: 142
                    contentWidth: cartoes.width
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    ScrollBar.horizontal: ScrollBar {}

                    Row {
                        id: cartoes

                        spacing: 14

                        Repeater {
                            model: Preferencias.todosModelos

                            Column {
                                id: cartao

                                required property var modelData
                                readonly property bool usado: Preferencias.modeloAtual === modelData.id
                                spacing: 6

                                Rectangle {
                                    width: 176
                                    height: 112
                                    radius: Tema.raio + 4
                                    color: "transparent"
                                    border.width: cartao.usado || activeFocus ? 2 : 1
                                    border.color: activeFocus ? Tema.foco : cartao.usado ? Tema.destaque : Tema.linha
                                    activeFocusOnTab: true
                                    Keys.onSpacePressed: Preferencias.aplicarModelo(cartao.modelData.id)
                                    Keys.onReturnPressed: Preferencias.aplicarModelo(cartao.modelData.id)
                                    Accessible.role: Accessible.Button
                                    Accessible.name: cartao.modelData.nome

                                    PreviaModelo {
                                        anchors.fill: parent
                                        anchors.margins: 4
                                        radius: Tema.raio
                                        v: Object.assign({}, Preferencias.fabrica, cartao.modelData.valores)
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: Preferencias.aplicarModelo(cartao.modelData.id)
                                    }
                                }

                                Text {
                                    width: 176
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                    textFormat: Text.PlainText
                                    text: cartao.modelData.nome
                                    color: cartao.usado ? Tema.texto : Tema.textoFraco
                                    font: Tema.fonte
                                }
                            }
                        }

                        Rectangle {
                            width: 176
                            height: 112
                            radius: Tema.raio + 4
                            color: mais.containsMouse || activeFocus ? Tema.cartao : "transparent"
                            border.width: activeFocus ? 2 : 1
                            border.color: activeFocus ? Tema.foco : Tema.linhaForte
                            activeFocusOnTab: true
                            Keys.onSpacePressed: Preferencias.criarModelo()
                            Keys.onReturnPressed: Preferencias.criarModelo()
                            Accessible.role: Accessible.Button
                            Accessible.name: qsTr("Criar modelo")

                            Column {
                                anchors.centerIn: parent

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: "+"
                                    color: Tema.texto
                                    font.pixelSize: 40
                                    font.weight: Font.Light
                                }

                                Text {
                                    text: qsTr("Criar modelo")
                                    color: Tema.textoFraco
                                    font: Tema.fonte
                                }
                            }

                            MouseArea {
                                id: mais

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: Preferencias.criarModelo()
                            }
                        }
                    }
                }

                // Nome e ações do modelo em uso.
                Flow {
                    Layout.fillWidth: true
                    spacing: 8

                    Campo {
                        id: nome

                        visible: janela.meu
                        width: 240
                        maximumLength: 40
                        Accessible.name: qsTr("Nome do modelo")
                        onEditingFinished: Preferencias.renomearModelo(Preferencias.modeloAtual, text)
                        // Digitar desfaz uma ligação de texto; por isso o nome é reposto a cada troca.
                        readonly property string atual: janela.escolhido?.nome ?? ""
                        onAtualChanged: text = atual
                        Component.onCompleted: text = atual
                    }

                    Acao {
                        visible: !janela.meu
                        highlighted: true
                        text: qsTr("Guardar como meu modelo")
                        onClicked: Preferencias.criarModelo()
                    }

                    Acao {
                        text: qsTr("Duplicar")
                        onClicked: Preferencias.duplicarModelo(Preferencias.modeloAtual)
                    }

                    Acao {
                        text: qsTr("Exportar")
                        onClicked: janela.salvarArquivo()
                    }

                    Acao {
                        text: qsTr("Importar")
                        onClicked: importar.running = true
                    }

                    Acao {
                        property bool certeza: false
                        readonly property string alvo: Preferencias.modeloAtual

                        onAlvoChanged: certeza = false
                        visible: janela.meu
                        text: certeza ? qsTr("Apagar mesmo?") : qsTr("Apagar")
                        onVisibleChanged: certeza = false
                        onClicked: {
                            if (certeza)
                                Preferencias.apagarModelo(Preferencias.modeloAtual);
                            certeza = !certeza;
                        }
                    }

                    Text {
                        height: 32
                        verticalAlignment: Text.AlignVCenter
                        text: modelos.aviso || (janela.meu ? qsTr("Cada mudança fica guardada neste modelo.") : qsTr("Escuro e Claro não mudam: guarde como seu para manter as mudanças."))
                        color: Tema.textoFraco
                        font: Tema.fonte
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 20

                    Column {
                        Layout.alignment: Qt.AlignTop
                        spacing: 2

                        Repeater {
                            model: [["cores", qsTr("Cores")], ["fundo", qsTr("Fundo")], ["relogio", qsTr("Dia e hora")], ["widgets", qsTr("Widgets")], ["bloqueio", qsTr("Tela de bloqueio")], ["barra", qsTr("Barra e menu")], ["janelas", qsTr("Janelas")], ["letras", qsTr("Letras e ponteiro")]]

                            Botao {
                                required property var modelData

                                width: 170
                                esquerda: true
                                rotulo: modelData[1]
                                ativo: modelos.aba === modelData[0]
                                onClicado: modelos.aba = modelData[0]
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 12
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
                                sourceComponent: ({ cores: abaCores, fundo: abaFundo, relogio: abaRelogio, widgets: abaWidgets, bloqueio: abaBloqueio, barra: abaBarra, janelas: abaJanelas, letras: abaLetras })[modelos.aba]
                                onSourceComponentChanged: rolagem.contentY = 0
                            }
                        }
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
                            modelos.active = false;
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
