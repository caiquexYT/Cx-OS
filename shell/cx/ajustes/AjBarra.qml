import QtQuick
import Quickshell
import qs.cx

Pagina {
    id: pagina

    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay).slice().sort((a, b) => a.name.localeCompare(b.name))

    function nomeDe(id) {
        return DesktopEntries.heuristicLookup(id)?.name ?? id;
    }

    function mover(i, para) {
        const lista = Preferencias.fixados.slice();
        lista.splice(para, 0, lista.splice(i, 1)[0]);
        Preferencias.fixados = lista;
    }

    titulo: qsTr("Barra e menu")

    Opcao {
        nome: qsTr("Posição dos ícones")
        valores: [true, false]
        nomes: [qsTr("No centro"), qsTr("À esquerda")]
        valor: Preferencias.barraCentro
        onEscolhido: v => Preferencias.barraCentro = v
    }

    Opcao {
        nome: qsTr("Posição da barra")
        valores: [false, true]
        nomes: [qsTr("Embaixo"), qsTr("Em cima")]
        valor: Preferencias.barraTopo
        onEscolhido: v => Preferencias.barraTopo = v
    }

    Liga {
        nome: qsTr("Caixa de pesquisa na barra")
        ligado: Preferencias.mostrarPesquisa
        onMudou: v => Preferencias.mostrarPesquisa = v
    }

    Liga {
        nome: qsTr("Data embaixo do relógio")
        ligado: Preferencias.mostrarData
        onMudou: v => Preferencias.mostrarData = v
    }

    Liga {
        nome: qsTr("Segundos no relógio")
        ligado: Preferencias.segundos
        onMudou: v => Preferencias.segundos = v
    }

    Liga {
        nome: qsTr("Ocultar a barra automaticamente")
        detalhe: qsTr("Ela volta quando o mouse encosta embaixo da tela.")
        ligado: Preferencias.ocultarBarra
        onMudou: v => Preferencias.ocultarBarra = v
    }

    Liga {
        nome: qsTr("Arquivos recentes no menu iniciar")
        ligado: Preferencias.mostrarRecentes
        onMudou: v => Preferencias.mostrarRecentes = v
    }

    Linha {
        nome: qsTr("Restaurar a barra e o menu")
        detalhe: qsTr("Os apps fixados não mudam.")

        Acao {
            text: qsTr("Desfazer")
            enabled: Preferencias.anterior !== null
            onClicked: Preferencias.desfazer()
        }

        Acao {
            text: qsTr("Restaurar")
            onClicked: Preferencias.restaurarParte("barra")
        }
    }

    Secao {
        text: qsTr("Apps fixados na barra")
    }

    Repeater {
        model: Preferencias.fixados

        Linha {
            id: fixo

            required property string modelData
            required property int index

            nome: pagina.apps.length ? pagina.nomeDe(modelData) : modelData

            Acao {
                enabled: fixo.index > 0
                text: qsTr("Subir")
                onClicked: pagina.mover(fixo.index, fixo.index - 1)
            }

            Acao {
                enabled: fixo.index < Preferencias.fixados.length - 1
                text: qsTr("Descer")
                onClicked: pagina.mover(fixo.index, fixo.index + 1)
            }

            Acao {
                text: qsTr("Desafixar")
                onClicked: Preferencias.fixar(fixo.modelData, false)
            }
        }
    }

    Linha {
        nome: qsTr("Fixar outro app")
        detalhe: qsTr("Também dá para fixar com o botão direito no menu iniciar.")

        Escolha {
            implicitWidth: 240
            model: pagina.apps.map(a => a.name)
            atual: -1
            displayText: qsTr("Escolher app…")
            onActivated: i => Preferencias.fixar(pagina.apps[i].id, true)
        }
    }
}
