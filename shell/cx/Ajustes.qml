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
        { id: "sistema", grupo: qsTr("Sistema"), icone: "computer", cor: "#5b6472", nome: qsTr("Sobre o computador"), termos: "nome processador memória" },
        { id: "tela", grupo: qsTr("Sistema"), icone: "desktop_windows", cor: "#2f6bd8", nome: qsTr("Tela"), termos: "resolução escala brilho luz noturna orientação monitor" },
        { id: "som", grupo: qsTr("Sistema"), icone: "volume_up", cor: "#d4546a", nome: qsTr("Som"), termos: "volume microfone alto-falante" },
        { id: "notificacoes", grupo: qsTr("Sistema"), icone: "notifications", cor: "#d0673a", nome: qsTr("Notificações"), termos: "avisos não incomodar perturbe central tempo" },
        { id: "energia", grupo: qsTr("Sistema"), icone: "battery_full", cor: "#3f9d4c", nome: qsTr("Energia"), termos: "bateria suspender bloquear desempenho" },
        { id: "armazenamento", grupo: qsTr("Sistema"), icone: "hard_drive", cor: "#566374", nome: qsTr("Armazenamento"), termos: "disco espaço lixeira limpar" },
        { id: "desempenho", grupo: qsTr("Sistema"), icone: "speed", cor: "#b4533c", nome: qsTr("Desempenho"), termos: "lento travando quente esquentando temperatura memória processador" },
        { id: "bluetooth", grupo: qsTr("Dispositivos"), icone: "bluetooth", cor: "#3b7ddd", nome: qsTr("Bluetooth"), termos: "parear fone" },
        { id: "mouse", grupo: qsTr("Dispositivos"), icone: "mouse", cor: "#4b7f86", nome: qsTr("Mouse e touchpad"), termos: "ponteiro rolagem canhoto clique" },
        { id: "teclado", grupo: qsTr("Dispositivos"), icone: "keyboard_alt", cor: "#6b7280", nome: qsTr("Teclado"), termos: "layout abnt2 acentos repetição num lock" },
        { id: "impressoras", grupo: qsTr("Dispositivos"), icone: "print", cor: "#7a6a4f", nome: qsTr("Impressoras"), termos: "imprimir scanner" },
        { id: "rede", grupo: qsTr("Rede"), icone: "wifi", cor: "#1d9a8a", nome: qsTr("Rede e internet"), termos: "wifi cabo vpn dns proxy avião ponto de acesso" },
        { id: "aparencia", grupo: qsTr("Personalização"), icone: "palette", cor: "#8a5bd1", nome: qsTr("Aparência"), termos: "tema escuro claro automático papel de parede cor destaque transparência vidro material sólido tingido movimento animação densidade cantos sombras preset leve acessível desfazer restaurar exportar importar" },
        { id: "barra", grupo: qsTr("Personalização"), icone: "dock_to_bottom", cor: "#5a63c8", nome: qsTr("Barra e menu"), termos: "barra de tarefas iniciar relógio fixados ocultar centro esquerda cima topo pesquisa data segundos recentes" },
        { id: "instalados", grupo: qsTr("Apps"), icone: "apps", cor: "#d98a2b", nome: qsTr("Apps instalados"), termos: "desinstalar loja instalar" },
        { id: "apps", grupo: qsTr("Apps"), icone: "open_in_new", cor: "#b9781f", nome: qsTr("Apps padrão"), termos: "navegador abrir com" },
        { id: "inicio", grupo: qsTr("Apps"), icone: "rocket_launch", cor: "#a5622a", nome: qsTr("Ao ligar"), termos: "inicialização iniciar sozinho" },
        { id: "contas", grupo: qsTr("Contas"), icone: "person", cor: "#2f7d9a", nome: qsTr("Contas e senha"), termos: "usuário senha administrador" },
        { id: "hora", grupo: qsTr("Geral"), icone: "schedule", cor: "#2b8fb8", nome: qsTr("Data e hora"), termos: "fuso relógio 24" },
        { id: "idioma", grupo: qsTr("Geral"), icone: "language", cor: "#3a7ca8", nome: qsTr("Idioma e região"), termos: "língua português inglês" },
        { id: "acessibilidade", grupo: qsTr("Geral"), icone: "accessibility_new", cor: "#2f6bd8", nome: qsTr("Acessibilidade"), termos: "texto grande ponteiro cursor contraste alto lupa movimento animação reduzir" },
        { id: "privacidade", grupo: qsTr("Geral"), icone: "shield", cor: "#3f7d57", nome: qsTr("Privacidade e segurança"), termos: "firewall recentes telemetria" },
        { id: "atalhos", grupo: qsTr("Geral"), icone: "keyboard", cor: "#6b7280", nome: qsTr("Atalhos"), termos: "teclas" },
        { id: "atualizacoes", grupo: qsTr("Geral"), icone: "update", cor: "#2b8fb8", nome: qsTr("Atualizações"), termos: "atualizar" },
        { id: "sobre", grupo: qsTr("Geral"), icone: "info", cor: "#64748b", nome: qsTr("Sobre o Cx OS"), termos: "licença versão" }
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
            armazenamento: pg_armazenamento,
            desempenho: pg_desempenho,
            bluetooth: pg_bluetooth,
            mouse: pg_mouse,
            teclado: pg_teclado,
            impressoras: pg_impressoras,
            rede: pg_rede,
            aparencia: pg_aparencia,
            barra: pg_barra,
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
        Component { id: pg_armazenamento; AjArmazenamento {} }
        Component { id: pg_desempenho; AjDesempenho {} }
        Component { id: pg_bluetooth; AjBluetooth {} }
        Component { id: pg_mouse; AjMouse {} }
        Component { id: pg_teclado; AjTeclado {} }
        Component { id: pg_impressoras; AjImpressoras {} }
        Component { id: pg_rede; AjRede {} }
        Component { id: pg_aparencia; AjAparencia {} }
        Component { id: pg_barra; AjBarra {} }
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

                            Rectangle {
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: 24
                                height: 24
                                radius: 6
                                color: item.modelData.cor

                                Text {
                                    anchors.centerIn: parent
                                    text: item.modelData.icone
                                    color: "#ffffff"
                                    font.family: "Material Symbols Outlined"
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
