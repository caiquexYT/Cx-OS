// Histórico da personalização: desfazer, restaurar (um item, uma parte ou tudo) e voltar a um ponto.
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.cx

Pagina {
    id: pagina

    property var entradas: []
    // O que a pessoa mudou e hoje difere do padrão.
    readonly property var diferentes: Preferencias.chaves.filter(c => c in Preferencias.mudancas && JSON.stringify(Preferencias.mudancas[c]) !== JSON.stringify(Preferencias.padroes[c]))
    readonly property var nomesPartes: ({
            cores: qsTr("Cores"), fundo: qsTr("Fundo"), relogio: qsTr("Dia e hora"), widgets: qsTr("Widgets"), bloqueio: qsTr("Tela de bloqueio"),
            sons: qsTr("Sons"), icones: qsTr("Ícones"), barra: qsTr("Barra e menu"), notch: qsTr("Notch"), janelas: qsTr("Janelas"), letras: qsTr("Letras"),
            apps: qsTr("Apps fixados e ao ligar"), componentes: qsTr("Componentes ligados"), avisos: qsTr("Avisos"), energia: qsTr("Energia"), tela: qsTr("Tela"),
            tecladoMouse: qsTr("Teclado e mouse"), atalhos: qsTr("Atalhos"), captura: qsTr("Captura e gravação"), acessibilidade: qsTr("Acessibilidade")
        })
    readonly property var partes: Object.keys(nomesPartes).filter(p => (Preferencias.partes[p] ?? []).some(c => diferentes.includes(c)))

    function mostrar(v) {
        if (typeof v === "boolean")
            return v ? qsTr("ligado") : qsTr("desligado");
        if (typeof v === "object")
            return qsTr("personalizado");
        // Os nomes internos sem acento viram palavras.
        const palavras = { auto: qsTr("automático"), solido: qsTr("sólido"), padrao: qsTr("padrão"), tracado: qsTr("traçado"), confortavel: qsTr("confortável"), arredondado: qsTr("arredondados"), quadrado: qsTr("quadrados"), mono: qsTr("de máquina") };
        const t = palavras[v] ?? `${v}`;
        return t === "" ? qsTr("vazio") : t.length > 60 ? `${t.slice(0, 60)}…` : t;
    }

    titulo: qsTr("Histórico")

    Comando {
        id: listar

        command: [Preferencias.programa, "listar"]
        onPronto: {
            try {
                pagina.entradas = JSON.parse(texto);
            } catch (e) {
                pagina.entradas = [];
            }
        }
    }

    // A lista é gravada logo depois de cada mudança.
    Timer {
        id: reler

        interval: 1000
        onTriggered: listar.repetir()
    }

    Connections {
        target: Preferencias

        function onAceitoChanged() {
            reler.restart();
        }
    }

    Linha {
        nome: qsTr("Desfazer a última mudança")
        detalhe: qsTr("Super + Ctrl + Z também desfaz, mesmo com a interface fechada.")

        Acao {
            text: qsTr("Desfazer")
            enabled: pagina.entradas.length > 0
            onClicked: Preferencias.desfazer()
        }
    }

    Linha {
        nome: qsTr("Restaurar tudo")
        detalhe: qsTr("Volta a personalização ao padrão. Contas, redes e arquivos não mudam. Dá para desfazer.")

        Confirmar {
            rotulo: qsTr("Restaurar tudo")
            onConfirmado: Preferencias.restaurarTudo()
        }
    }

    Secao {
        text: qsTr("O que você mudou")
    }

    Linha {
        visible: pagina.diferentes.length === 0
        nome: qsTr("Nada: os ajustes estão no padrão.")
    }

    Repeater {
        model: pagina.diferentes

        Linha {
            id: item

            required property string modelData

            nome: Preferencias.nomeDe(modelData)
            detalhe: qsTr("Agora: %1").arg(pagina.mostrar(Preferencias.mudancas[modelData]))

            Acao {
                text: qsTr("Voltar ao padrão")
                onClicked: Preferencias.restaurarItem(item.modelData)
            }
        }
    }

    Secao {
        visible: pagina.partes.length > 0
        text: qsTr("Restaurar uma parte inteira")
    }

    Flow {
        Layout.fillWidth: true
        Layout.bottomMargin: 8
        spacing: 8

        Repeater {
            model: pagina.partes

            Acao {
                required property string modelData

                text: pagina.nomesPartes[modelData]
                onClicked: Preferencias.restaurarParte(modelData)
            }
        }
    }

    Secao {
        text: qsTr("Mudanças recentes")
    }

    Linha {
        visible: pagina.entradas.length === 0
        nome: qsTr("Ainda não há mudanças guardadas.")
    }

    Repeater {
        model: pagina.entradas.slice(0, 30)

        Linha {
            id: entrada

            required property var modelData

            nome: modelData.motivo
            // De qual camada foi: os ajustes da tela ou um dos arquivos da pessoa.
            detalhe: modelData.data + " · " + modelData.arquivos.map(a => ({ "ajustes.json": qsTr("Ajustes"), "tema.json": qsTr("Arquivo de tema"), "hypr.lua": qsTr("Arquivo do Hyprland") })[a] ?? a).join(", ")

            Acao {
                text: qsTr("Voltar para antes")
                onClicked: Preferencias.voltar(entrada.modelData.id)
            }
        }
    }
}
