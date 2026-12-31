import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import qs.cx

Pagina {
    id: pagina

    readonly property var mods: ["SUPER", "SUPER + SHIFT", "SUPER + ALT", "SUPER + CTRL", "CTRL + ALT", "ALT", ""]
    readonly property var teclas: "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split("").concat(["Print", "Tab", "Return", "Space", "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12"])
    property var ocupados: [] // atalhos em vigor no Hyprland, para achar conflitos com os fixos
    readonly property var bits: ({ SHIFT: 1, CTRL: 4, ALT: 8, SUPER: 64 })

    // Outra ação (trocável ou fixa) com as mesmas teclas?
    function conflito(id, combinacao) {
        const partes = combinacao.split(" + "), tecla = partes.pop().toLowerCase();
        const mascara = partes.reduce((m, p) => m + bits[p], 0);
        const iguais = ocupados.filter(b => b.modmask === mascara && (b.key ?? "").toLowerCase() === tecla).length;
        return acoes.some(a => a.id !== id && Preferencias.atalho(a.id) === combinacao) || iguais > 1;
    }
    readonly property var acoes: [
        { id: "arquivos", nome: qsTr("Abrir os arquivos") },
        { id: "bloquear", nome: qsTr("Bloquear a tela") },
        { id: "area", nome: qsTr("Mostrar a área de trabalho") },
        { id: "visaoGeral", nome: qsTr("Ver todas as janelas") },
        { id: "ajustes", nome: qsTr("Abrir os Ajustes") },
        { id: "captura", nome: qsTr("Capturar a tela") },
        { id: "capturaPrint", nome: qsTr("Capturar a tela (tecla PrtScn)") },
        { id: "telaInteira", nome: qsTr("Salvar a tela inteira") },
        { id: "janelaAtiva", nome: qsTr("Capturar a janela em uso") },
        { id: "janelaEscolher", nome: qsTr("Escolher uma janela para capturar") },
        { id: "notch", nome: qsTr("Abrir ou fechar o notch") },
        { id: "gravarArea", nome: qsTr("Gravar uma área") },
        { id: "painelGravacao", nome: qsTr("Painel de gravação") },
        { id: "gravacaoRapida", nome: qsTr("Começar ou encerrar a gravação") },
        { id: "microfoneGravacao", nome: qsTr("Microfone da gravação") },
        { id: "ultimosMomentos", nome: qsTr("Salvar os últimos momentos") },
        { id: "textoImagem", nome: qsTr("Copiar texto da tela") },
        { id: "desfazer", nome: qsTr("Desfazer a última mudança nos ajustes") }
    ]

    function escolher(id, combinacao) {
        Preferencias.atalhos = Object.assign({}, Preferencias.atalhos, { [id]: combinacao });
        Preferencias.aplicarHyprland();
        reler.restart();
    }

    titulo: qsTr("Atalhos")

    Comando {
        id: emVigor

        command: ["hyprctl", "binds", "-j"]
        onPronto: {
            try {
                pagina.ocupados = JSON.parse(texto);
            } catch (e) {
                pagina.ocupados = [];
            }
        }
    }

    // O Hyprland relê os atalhos logo depois da troca; então confere de novo.
    Timer {
        id: reler

        interval: 1500
        onTriggered: emVigor.repetir()
    }

    Repeater {
        model: pagina.acoes

        Linha {
            id: linha

            required property var modelData
            readonly property string atual: Preferencias.atalho(modelData.id)
            readonly property string tecla: atual.split(" + ").pop()
            readonly property string mod: atual.includes(" + ") ? atual.slice(0, -(tecla.length + 3)) : ""
            readonly property bool repetido: pagina.conflito(modelData.id, atual)

            nome: modelData.nome
            alerta: repetido
            detalhe: repetido ? qsTr("Outro atalho usa as mesmas teclas.") : ""

            Escolha {
                implicitWidth: 160
                model: pagina.mods.map(m => m ? m.split(" + ").map(p => p === "SUPER" ? "Super" : p === "SHIFT" ? "Shift" : p === "CTRL" ? "Ctrl" : "Alt").join(" + ") : qsTr("Só a tecla"))
                atual: pagina.mods.indexOf(linha.mod)
                onActivated: i => pagina.escolher(linha.modelData.id, pagina.mods[i] ? `${pagina.mods[i]} + ${linha.tecla}` : linha.tecla)
            }

            Escolha {
                implicitWidth: 100
                model: pagina.teclas
                atual: pagina.teclas.indexOf(linha.tecla)
                onActivated: i => pagina.escolher(linha.modelData.id, linha.mod ? `${linha.mod} + ${pagina.teclas[i]}` : pagina.teclas[i])
            }
        }
    }

    Linha {
        nome: qsTr("Atalhos originais")

        Confirmar {
            rotulo: qsTr("Restaurar")
            onConfirmado: {
                Preferencias.atalhos = ({});
                Preferencias.aplicarHyprland();
                reler.restart();
            }
        }
    }

    // Os mesmos do Windows 11; o que o Cx OS não tem fica listado no fim, sem atalho de enfeite.
    readonly property var grupos: [
        [qsTr("Geral"), [["Super ou Ctrl + Esc", qsTr("Menu de apps")], ["Super + S, Q ou R", qsTr("Pesquisar")], ["Super + A", qsTr("Configurações rápidas")], ["Super + Ctrl + V", qsTr("Som")], ["Super + N", qsTr("Notificações e calendário")], ["Super + X ou Ctrl + Alt + Del", qsTr("Sair, desligar e ferramentas")], ["Ctrl + Shift + Esc", qsTr("Gerenciador de tarefas")], ["Super + V", qsTr("Histórico do que foi copiado")], ["Super + ponto", qsTr("Emojis e símbolos")], ["Super + Alt + D", qsTr("Dia e hora na área de trabalho")]]],
        [qsTr("Janelas"), [["Alt + Tab", qsTr("Trocar de janela")], ["Alt + Esc", qsTr("Próxima janela")], ["Alt + F4", qsTr("Fechar; sem janela, desligar")], ["Super + ← / →", qsTr("Metade esquerda ou direita")], ["Super + ↑ / ↓", qsTr("Maximizar; restaurar ou minimizar")], ["Super + Alt + ↑ / ↓", qsTr("Metade de cima ou de baixo")], ["Super + Shift + ↑ / ↓", qsTr("Esticar na altura; restaurar")], ["Super + Shift + ← / →", qsTr("Mandar para o outro monitor")], ["Super + D", qsTr("Mostrar a área de trabalho")], ["Super + vírgula", qsTr("Espiar a área de trabalho")], ["Super + M", qsTr("Minimizar tudo")], ["Super + Shift + M", qsTr("Restaurar as minimizadas")], ["Super + Home", qsTr("Minimizar as outras")]]],
        [qsTr("Áreas de trabalho e barra"), [["Super + Tab ou Ctrl + Alt + Tab", qsTr("Ver todas as janelas")], ["Super + Ctrl + D", qsTr("Nova área de trabalho")], ["Super + Ctrl + ← / →", qsTr("Área anterior ou próxima")], ["Super + Ctrl + F4", qsTr("Fechar a área de trabalho")], ["Super + Ctrl + Shift + ← / →", qsTr("Levar a janela junto (extra do Cx OS)")], ["Super + T / Super + B", qsTr("Andar pela barra com as setas; Enter abre, Esc sai")], ["Super + 1 a 0", qsTr("Abrir o app daquela posição da barra")], ["Super + Shift + 1 a 0", qsTr("Abrir outra janela dele")]]],
        [qsTr("Tela e sistema"), [["Super + C", qsTr("Modelos visuais")], ["Super + + / −", qsTr("Lupa")], ["Super + Esc", qsTr("Fechar a lupa")], ["Super + Ctrl + Enter", qsTr("Leitor de tela")], ["Super + Alt + O", qsTr("Ler o texto da janela em voz")], ["Super + U", qsTr("Acessibilidade")], ["Super + P", qsTr("Tela e monitores")], ["Super + Pause", qsTr("Sobre este computador")], ["Super + L", qsTr("Bloquear")], ["Super + espaço", qsTr("Trocar o idioma do teclado")], ["Super + Alt + K", qsTr("Silenciar o microfone")], ["Super + Alt + E", qsTr("Trocar o modo de energia")]]]
    ]

    Repeater {
        model: pagina.grupos

        ColumnLayout {
            id: grupo

            required property var modelData

            Layout.fillWidth: true
            spacing: 0

            Secao {
                text: grupo.modelData[0]
            }

            Repeater {
                model: grupo.modelData[1]

                Linha {
                    required property var modelData

                    nome: modelData[1]

                    Text {
                        text: modelData[0]
                        color: Tema.textoFraco
                        font: Tema.fonte
                    }
                }
            }
        }
    }

    Text {
        Layout.fillWidth: true
        Layout.topMargin: 16
        wrapMode: Text.Wrap
        color: Tema.textoFraco
        font: Tema.fonte
        text: qsTr("Do Windows e ainda sem equivalente aqui: ditado por voz (Super + H), transmitir para a TV (Super + K), gravar a tela (Super + Shift + R), extrair texto da imagem (Super + Shift + T), layouts de encaixe (Super + Z), widgets (Super + W), barra de jogos (Super + G), HDR (Super + Alt + B), filtros de cor (Super + Ctrl + C), ajuda remota (Super + Ctrl + Q), procurar na rede (Super + Ctrl + F) e girar travado (Super + O).")
    }
}
