import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import qs.cx

Pagina {
    id: pagina

    readonly property var mods: ["SUPER", "SUPER + SHIFT", "CTRL + ALT"]
    readonly property var teclas: "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split("").concat(["Tab", "Return", "Space", "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12"])
    readonly property var acoes: [
        { id: "arquivos", nome: qsTr("Abrir os arquivos") },
        { id: "bloquear", nome: qsTr("Bloquear a tela") },
        { id: "area", nome: qsTr("Mostrar a área de trabalho") },
        { id: "visaoGeral", nome: qsTr("Ver todas as janelas") },
        { id: "ajustes", nome: qsTr("Abrir os Ajustes") }
    ]

    function escolher(id, combinacao) {
        Preferencias.atalhos = Object.assign({}, Preferencias.atalhos, { [id]: combinacao });
        Preferencias.aplicarHyprland();
    }

    titulo: qsTr("Atalhos")

    Repeater {
        model: pagina.acoes

        Linha {
            id: linha

            required property var modelData
            readonly property string atual: Preferencias.atalho(modelData.id)
            readonly property string tecla: atual.split(" + ").pop()
            readonly property string mod: atual.slice(0, -(tecla.length + 3))
            readonly property bool repetido: pagina.acoes.some(a => a.id !== modelData.id && Preferencias.atalho(a.id) === atual)

            nome: modelData.nome
            alerta: repetido
            detalhe: repetido ? qsTr("Outro atalho usa as mesmas teclas.") : ""

            Escolha {
                implicitWidth: 160
                model: pagina.mods.map(m => m.split(" + ").map(p => p === "SUPER" ? "Super" : p === "SHIFT" ? "Shift" : p === "CTRL" ? "Ctrl" : "Alt").join(" + "))
                atual: pagina.mods.indexOf(linha.mod)
                onActivated: i => pagina.escolher(linha.modelData.id, `${pagina.mods[i]} + ${linha.tecla}`)
            }

            Escolha {
                implicitWidth: 100
                model: pagina.teclas
                atual: pagina.teclas.indexOf(linha.tecla)
                onActivated: i => pagina.escolher(linha.modelData.id, `${linha.mod} + ${pagina.teclas[i]}`)
            }
        }
    }

    Text {
        Layout.topMargin: 16
        Layout.bottomMargin: 8
        text: qsTr("Fixos")
        color: Tema.textoFraco
        font: Tema.fonte
    }

    Repeater {
        model: [["Super", qsTr("Menu de apps")], ["Super + A", qsTr("Configurações rápidas")], ["Super + N", qsTr("Central de notificações")], ["Super + V", qsTr("Histórico da área de transferência")], ["Super + Shift + S", qsTr("Capturar uma área da tela")], ["Alt + Tab", qsTr("Trocar de janela")], ["Alt + F4", qsTr("Fechar a janela")], ["Super + ← / →", qsTr("Metade esquerda ou direita")], ["Super + ↑ / ↓", qsTr("Maximizar ou minimizar")], ["Super + 1 a 4", qsTr("Ir para a área de trabalho")], ["Super + Shift + 1 a 4", qsTr("Levar a janela para a área")]]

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
