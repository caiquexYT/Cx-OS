// A janela de Ajustes. Só existe enquanto está aberta.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import qs.cx
import qs.cx.ajustes

LazyLoader {
    id: ajustes

    property string secao: "sistema"
    // Também usado pela busca do Menu Cx.
    readonly property var indice: [
        { id: "sistema", grupo: qsTr("Sistema"), icone: "computer", nome: qsTr("Sobre o computador"), termos: "nome processador memória" },
        { id: "tela", grupo: qsTr("Sistema"), icone: "desktop_windows", nome: qsTr("Tela"), termos: "resolução escala brilho luz noturna orientação monitor" },
        { id: "som", grupo: qsTr("Sistema"), icone: "volume_up", nome: qsTr("Som"), termos: "volume microfone alto-falante" },
        { id: "notificacoes", grupo: qsTr("Sistema"), icone: "notifications", nome: qsTr("Notificações"), termos: "avisos não incomodar perturbe central tempo" },
        { id: "energia", grupo: qsTr("Sistema"), icone: "battery_full", nome: qsTr("Energia"), termos: "bateria suspender bloquear desempenho" },
        { id: "captura", grupo: qsTr("Sistema"), icone: "screenshot_region", nome: qsTr("Captura e gravação"), termos: "captura print screenshot gravar tela vídeo microfone som atalho ocr texto pasta" },
        { id: "armazenamento", grupo: qsTr("Sistema"), icone: "hard_drive", nome: qsTr("Armazenamento"), termos: "disco espaço lixeira limpar" },
        { id: "desempenho", grupo: qsTr("Sistema"), icone: "speed", nome: qsTr("Desempenho"), termos: "lento travando quente esquentando temperatura memória processador" },
        { id: "bluetooth", grupo: qsTr("Dispositivos"), icone: "bluetooth", nome: qsTr("Bluetooth"), termos: "parear fone" },
        { id: "mouse", grupo: qsTr("Dispositivos"), icone: "mouse", nome: qsTr("Mouse e touchpad"), termos: "ponteiro rolagem canhoto clique" },
        { id: "teclado", grupo: qsTr("Dispositivos"), icone: "keyboard_alt", nome: qsTr("Teclado"), termos: "layout abnt2 acentos repetição num lock" },
        { id: "impressoras", grupo: qsTr("Dispositivos"), icone: "print", nome: qsTr("Impressoras"), termos: "imprimir scanner" },
        { id: "rede", grupo: qsTr("Rede"), icone: "wifi", nome: qsTr("Rede e internet"), termos: "wifi cabo vpn dns proxy avião ponto de acesso" },
        { id: "aparencia", grupo: qsTr("Personalização"), icone: "palette", nome: qsTr("Aparência"), termos: "tema escuro claro automático papel de parede cor destaque transparência vidro material sólido tingido movimento animação densidade cantos sombras preset leve acessível desfazer restaurar exportar importar relógio dia hora widget segundos" },
        { id: "barra", grupo: qsTr("Personalização"), icone: "dock_to_bottom", nome: qsTr("Barra e menu"), termos: "barra de tarefas iniciar relógio fixados ocultar centro esquerda cima topo pesquisa data segundos recentes" },
        { id: "notch", grupo: qsTr("Personalização"), icone: "horizontal_rule", nome: qsTr("Notch"), termos: "topo música mídia bateria carregador gravação microfone urgente recorte câmera" },
        { id: "historico", grupo: qsTr("Personalização"), icone: "history", nome: qsTr("Histórico e restauração"), termos: "desfazer restaurar padrão voltar mudanças histórico modo seguro" },
        { id: "componentes", grupo: qsTr("Personalização"), icone: "extension", nome: qsTr("Componentes"), termos: "extensão widget barra permissões assinatura instalar de outras pessoas" },
        { id: "instalados", grupo: qsTr("Apps"), icone: "apps", nome: qsTr("Apps instalados"), termos: "desinstalar loja instalar" },
        { id: "apps", grupo: qsTr("Apps"), icone: "open_in_new", nome: qsTr("Apps padrão"), termos: "navegador abrir com" },
        { id: "inicio", grupo: qsTr("Apps"), icone: "rocket_launch", nome: qsTr("Ao ligar"), termos: "inicialização iniciar sozinho" },
        { id: "contas", grupo: qsTr("Contas"), icone: "person", nome: qsTr("Contas e senha"), termos: "usuário senha administrador" },
        { id: "hora", grupo: qsTr("Geral"), icone: "schedule", nome: qsTr("Data e hora"), termos: "fuso relógio 24" },
        { id: "idioma", grupo: qsTr("Geral"), icone: "language", nome: qsTr("Idioma e região"), termos: "língua português inglês" },
        { id: "acessibilidade", grupo: qsTr("Geral"), icone: "accessibility_new", nome: qsTr("Acessibilidade"), termos: "texto grande ponteiro cursor contraste alto lupa movimento animação reduzir" },
        { id: "privacidade", grupo: qsTr("Geral"), icone: "shield", nome: qsTr("Privacidade e segurança"), termos: "firewall recentes telemetria" },
        { id: "atalhos", grupo: qsTr("Geral"), icone: "keyboard", nome: qsTr("Atalhos"), termos: "teclas" },
        { id: "atualizacoes", grupo: qsTr("Geral"), icone: "update", nome: qsTr("Atualizações"), termos: "atualizar" },
        { id: "sobre", grupo: qsTr("Geral"), icone: "info", nome: qsTr("Sobre o Cx OS"), termos: "licença versão" }
    ]

    function abrir(nome) {
        if (nome)
            secao = nome;
        active = true;
    }

    FloatingWindow {
        id: janela

        readonly property var secoes: ajustes.indice
        readonly property var paginas: ({
            sistema: pg_sistema,
            tela: pg_tela,
            som: pg_som,
            notificacoes: pg_notificacoes,
            energia: pg_energia,
            captura: pg_captura,
            armazenamento: pg_armazenamento,
            desempenho: pg_desempenho,
            bluetooth: pg_bluetooth,
            mouse: pg_mouse,
            teclado: pg_teclado,
            impressoras: pg_impressoras,
            rede: pg_rede,
            aparencia: pg_aparencia,
            barra: pg_barra,
            notch: pg_notch,
            historico: pg_historico,
            componentes: pg_componentes,
            instalados: pg_instalados,
            apps: pg_apps,
            inicio: pg_inicio,
            contas: pg_contas,
            hora: pg_hora,
            idioma: pg_idioma,
            acessibilidade: pg_acessibilidade,
            privacidade: pg_privacidade,
            atalhos: pg_atalhos,
            atualizacoes: pg_atualizacoes,
            sobre: pg_sobre
        })

        title: qsTr("Ajustes")
        implicitWidth: 1020
        implicitHeight: 700
        color: Tema.fundo
        onVisibleChanged: {
            if (!visible)
                ajustes.active = false;
        }

        Component { id: pg_sistema; AjSistema {} }
        Component { id: pg_tela; AjTela {} }
        Component { id: pg_som; AjSom {} }
        Component { id: pg_notificacoes; AjNotificacoes {} }
        Component { id: pg_energia; AjEnergia {} }
        Component { id: pg_captura; AjCaptura {} }
        Component { id: pg_armazenamento; AjArmazenamento {} }
        Component { id: pg_desempenho; AjDesempenho {} }
        Component { id: pg_bluetooth; AjBluetooth {} }
        Component { id: pg_mouse; AjMouse {} }
        Component { id: pg_teclado; AjTeclado {} }
        Component { id: pg_impressoras; AjImpressoras {} }
        Component { id: pg_rede; AjRede {} }
        Component { id: pg_aparencia; AjAparencia {} }
        Component { id: pg_barra; AjBarra {} }
        Component { id: pg_notch; AjNotch {} }
        Component { id: pg_historico; AjHistorico {} }
        Component { id: pg_componentes; AjComponentes {} }
        Component { id: pg_instalados; AjInstalados {} }
        Component { id: pg_apps; AjApps {} }
        Component { id: pg_inicio; AjInicio {} }
        Component { id: pg_contas; AjContas {} }
        Component { id: pg_hora; AjHora {} }
        Component { id: pg_idioma; AjIdioma {} }
        Component { id: pg_acessibilidade; AjAcessibilidade {} }
        Component { id: pg_privacidade; AjPrivacidade {} }
        Component { id: pg_atalhos; AjAtalhos {} }
        Component { id: pg_atualizacoes; AjAtualizacoes {} }
        Component { id: pg_sobre; AjSobre {} }

        Paleta {
            anchors.fill: parent

            RowLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    Layout.preferredWidth: 240
                    Layout.fillHeight: true
                    color: Tema.lateral

                    Campo {
                        id: busca

                        x: 12
                        y: 12
                        width: parent.width - 24
                        placeholderText: qsTr("Procurar um ajuste")
                        onAccepted: {
                            if (lista.model.length > 0)
                                ajustes.secao = lista.model[0].id;
                        }
                    }

                    ListView {
                        id: lista

                        // Sem acentos: "aparencia" acha "Aparência".
                        function simples(texto) {
                            return texto.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
                        }

                        anchors.fill: parent
                        anchors.margins: 8
                        anchors.topMargin: 58
                        clip: true
                        spacing: 2
                        model: janela.secoes.filter(s => simples(`${s.nome} ${s.grupo} ${s.termos}`).includes(simples(busca.text)))
                        boundsBehavior: Flickable.StopAtBounds

                        // Mantém a seção aberta à vista, mesmo quando ela é pedida de fora.
                        function mostrarAtual() {
                            const i = model.findIndex(s => s.id === ajustes.secao);
                            if (i >= 0)
                                positionViewAtIndex(i, ListView.Contain);
                        }
                        Component.onCompleted: Qt.callLater(mostrarAtual)
                        // Pelo teclado: Tab chega na lista, setas trocam de seção.
                        activeFocusOnTab: true
                        Keys.onUpPressed: andar(-1)
                        Keys.onDownPressed: andar(1)
                        function andar(passo) {
                            const i = model.findIndex(s => s.id === ajustes.secao);
                            if (model.length > 0)
                                ajustes.secao = model[Math.max(0, Math.min(model.length - 1, i + passo))].id;
                        }
                        Connections {
                            target: ajustes

                            function onSecaoChanged() {
                                lista.mostrarAtual();
                            }
                        }

                        delegate: Column {
                            id: entradaLista

                            required property var modelData
                            required property int index
                            // Título do grupo antes do primeiro item de cada um (sem busca).
                            readonly property bool abreGrupo: busca.text === "" && (index === 0 || lista.model[index - 1].grupo !== modelData.grupo)

                            width: ListView.view.width

                            Text {
                                visible: entradaLista.abreGrupo
                                leftPadding: 10
                                topPadding: entradaLista.index === 0 ? 0 : 10
                                bottomPadding: 4
                                text: entradaLista.modelData.grupo
                                color: Tema.textoFraco
                                font.family: Tema.fonte.family
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }

                        Rectangle {
                            id: item

                            readonly property var modelData: entradaLista.modelData

                            width: parent.width
                            height: 36
                            radius: Tema.raio
                            color: ajustes.secao === modelData.id ? Tema.selecao : toque.containsMouse ? Tema.fundoAlto : "transparent"
                            border.width: lista.activeFocus && ajustes.secao === modelData.id ? 2 : 0
                            border.color: Tema.foco
                            Accessible.role: Accessible.Button
                            Accessible.name: modelData.nome
                            Accessible.onPressAction: ajustes.secao = modelData.id

                            Rectangle {
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: 24
                                height: 24
                                radius: 6 * Tema.fator
                                color: Tema.fundoAlto

                                Text {
                                    anchors.centerIn: parent
                                    text: item.modelData.icone
                                    color: Tema.texto
                                    font.family: Tema.simbolos
                                    font.variableAxes: Tema.eixosSimbolos
                                    font.pixelSize: 16
                                }
                            }

                            Text {
                                x: 46
                                anchors.verticalCenter: parent.verticalCenter
                                text: item.modelData.nome
                                color: Tema.texto
                                font.family: Tema.fonte.family
                                font.pixelSize: 13
                                font.weight: ajustes.secao === item.modelData.id ? Font.DemiBold : Font.Normal
                            }

                            MouseArea {
                                id: toque

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: ajustes.secao = item.modelData.id
                            }
                        }
                        }
                    }
                }

                Loader {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    sourceComponent: janela.paginas[ajustes.secao] ?? pg_sistema
                }
            }
        }
    }
}
