import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

Pagina {
    id: pagina

    titulo: qsTr("Aparência")

    function mudar(chave, valor) {
        Preferencias.aplicarAparencia({ [chave]: valor });
    }

    Linha {
        nome: qsTr("Modelos visuais")
        detalhe: qsTr("Trocar o visual inteiro ou criar o seu (Super+C).")

        Acao {
            text: qsTr("Abrir")
            onClicked: Quickshell.execDetached(["qs", "-p", Quickshell.shellPath("cx.qml"), "ipc", "call", "modelos", "abrir"])
        }
    }

    Secao {
        text: qsTr("Temas prontos")
    }

    Flow {
        Layout.fillWidth: true
        spacing: 8

        Acao {
            text: qsTr("Cx Padrão")
            onClicked: Preferencias.aplicarAparencia(Preferencias.presets.padrao)
        }

        Acao {
            text: qsTr("Cx Leve")
            onClicked: Preferencias.aplicarAparencia(Preferencias.presets.leve)
        }

        Acao {
            text: qsTr("Cx Acessível")
            onClicked: Preferencias.aplicarAparencia(Preferencias.presets.acessivel)
        }

        Acao {
            flat: true
            text: qsTr("Desfazer")
            onClicked: Preferencias.desfazer()
        }
    }

    Opcao {
        nome: qsTr("Tema")
        detalhe: qsTr("Automático: claro de dia e escuro das 18h às 6h. Sem custo.")
        valores: ["auto", "claro", "escuro"]
        nomes: [qsTr("Automático"), qsTr("Claro"), qsTr("Escuro")]
        valor: Preferencias.tema
        onEscolhido: v => pagina.mudar("tema", v)
    }

    Linha {
        nome: qsTr("Cor de destaque")

        Repeater {
            model: Preferencias.destaques

            Rectangle {
                id: cor

                required property var modelData
                required property int index

                implicitWidth: 24
                implicitHeight: 24
                radius: 12
                color: index === 0 && Tema.escuro ? modelData[3] : modelData[0] // o primeiro é preto e branco
                border.width: Preferencias.destaque === modelData[0] || activeFocus ? 3 : 0
                border.color: activeFocus ? Tema.foco : Tema.texto

                Accessible.name: modelData[2]
                Accessible.role: Accessible.Button
                Accessible.onPressAction: pagina.mudar("destaque", modelData[0])
                activeFocusOnTab: true
                Keys.onSpacePressed: pagina.mudar("destaque", modelData[0])
                Keys.onReturnPressed: pagina.mudar("destaque", modelData[0])

                MouseArea {
                    anchors.fill: parent
                    onClicked: pagina.mudar("destaque", cor.modelData[0])
                }
            }
        }
    }

    Opcao {
        nome: qsTr("Material da barra e do menu")
        detalhe: Preferencias.material === "vidro" ? qsTr("Desfoca o fundo. Custo alto de placa de vídeo e memória; desliga sozinho com pouca bateria ou memória.") : Preferencias.material === "tingido" ? qsTr("Cor sólida com um toque do papel de parede. Sem custo.") : qsTr("Cor sólida. Sem custo.")
        valores: ["solido", "tingido", "vidro"]
        nomes: [qsTr("Sólido"), qsTr("Tingido"), qsTr("Vidro")]
        valor: Preferencias.material
        onEscolhido: v => pagina.mudar("material", v)
    }

    Opcao {
        nome: qsTr("Movimento")
        detalhe: qsTr("Reduzido: só esmaecer, sem deslizar nem crescer. Custo baixo.")
        valores: ["normal", "reduzido", "nenhum"]
        nomes: [qsTr("Normal"), qsTr("Reduzido"), qsTr("Nenhum")]
        valor: Preferencias.movimento
        onEscolhido: v => pagina.mudar("movimento", v)
    }

    Opcao {
        nome: qsTr("Densidade")
        detalhe: qsTr("Espaço entre os itens. Sem custo.")
        valores: ["compacta", "normal", "confortavel"]
        nomes: [qsTr("Compacta"), qsTr("Normal"), qsTr("Confortável")]
        valor: Preferencias.densidade
        onEscolhido: v => pagina.mudar("densidade", v)
    }

    Opcao {
        nome: qsTr("Cantos")
        valores: ["quadrado", "padrao", "arredondado"]
        nomes: [qsTr("Quadrados"), qsTr("Padrão"), qsTr("Arredondados")]
        valor: Preferencias.cantos
        onEscolhido: v => pagina.mudar("cantos", v)
    }

    Liga {
        nome: qsTr("Sombras nas janelas")
        detalhe: qsTr("Vêm desligadas. Gastam um pouco da placa de vídeo.")
        ligado: Preferencias.sombras
        onMudou: v => pagina.mudar("sombras", v)
    }

    Secao {
        text: qsTr("Arquivo de tema")
    }

    Linha {
        nome: qsTr("Levar este tema para outro computador")
        detalhe: pagina.mensagem

        Acao {
            text: qsTr("Exportar")
            onClicked: exportar.running = true
        }

        Acao {
            text: qsTr("Importar")
            onClicked: importar.running = true
        }
    }

    Linha {
        nome: qsTr("Restaurar a aparência de fábrica")

        Acao {
            text: qsTr("Restaurar")
            onClicked: Preferencias.aplicarAparencia(Preferencias.aparenciaPadrao)
        }
    }

    property string mensagem: qsTr("Salva ou lê o arquivo tema-cx.json em Documentos.")

    Process {
        id: exportar

        command: ["sh", "-c", "d=$(xdg-user-dir DOCUMENTS 2>/dev/null || echo \"$HOME/Documentos\"); mkdir -p \"$d\" && printf '%s\\n' \"$0\" > \"$d/tema-cx.json\"", JSON.stringify(Preferencias.paraExportar(Preferencias.aparenciaAtual()), null, 2)]
        onExited: codigo => pagina.mensagem = codigo === 0 ? qsTr("Salvo em Documentos/tema-cx.json.") : qsTr("Não deu para salvar em Documentos.")
    }

    Process {
        id: importar

        command: ["sh", "-c", "head -c 20000 \"$(xdg-user-dir DOCUMENTS 2>/dev/null || echo \"$HOME/Documentos\")/tema-cx.json\""]
        stdout: StdioCollector {
            onStreamFinished: {
                let tema = {};
                try {
                    const lido = Preferencias.paraExportar(JSON.parse(text));
                    for (const c of Object.keys(Preferencias.aparenciaPadrao))
                        if (c in lido)
                            tema[c] = lido[c];
                } catch (e) {}
                const erro = Preferencias.conferir(tema);
                if (!Object.keys(tema).length)
                    pagina.mensagem = qsTr("Não achei um tema válido em Documentos/tema-cx.json.");
                else if (erro)
                    pagina.mensagem = qsTr("Não apliquei nada. %1").arg(erro);
                else {
                    Preferencias.aplicarAparencia(tema);
                    pagina.mensagem = qsTr("Tema aplicado. Dá para voltar com Desfazer.");
                }
            }
        }
    }

    Linha {
        nome: qsTr("Animar o fundo")
        detalhe: qsTr("As ondas se mexem devagar com a área de trabalho livre. Param na bateria e sem placa de vídeo.")

        Chave {
            checked: Preferencias.animarFundo
            onToggled: Preferencias.animarFundo = checked
        }
    }

    Text {
        Layout.topMargin: 16
        Layout.bottomMargin: 8
        text: qsTr("Papel de parede")
        color: Tema.texto
        font: Tema.fonte
    }

    Fundos {
        Layout.fillWidth: true
        onEscolhido: caminho => pagina.mudar("papel", caminho)
    }

    // Cores das ondas e do dia e hora. "Automática" segue o tema escuro e a cor de destaque.
    Linha {
        nome: qsTr("Cor do fundo")
        detalhe: qsTr("Vale para o fundo de ondas. Automática segue o tema e a cor de destaque.")

        EscolhaDeCor {
            valor: Preferencias.corFundo
            opcoes: [["#808080", qsTr("Cinza")]].concat(Preferencias.destaques.slice(0, 5).map(d => [d[0], d[2]]))
            onEscolhido: cor => Preferencias.corFundo = cor
        }
    }

    Secao {
        text: qsTr("Dia e hora na área de trabalho")
    }

    Liga {
        nome: qsTr("Mostrar")
        detalhe: qsTr("Sobre qualquer papel de parede. O botão direito nele abre estas mesmas opções.")
        ligado: Preferencias.mostrarDiaHora
        onMudou: v => Preferencias.mostrarDiaHora = v
    }

    OpcoesRelogio {
        Layout.fillWidth: true
        visible: Preferencias.mostrarDiaHora
    }

    Liga {
        nome: qsTr("Notas")
        detalhe: qsTr("Um bloco para escrever na área de trabalho.")
        ligado: Preferencias.mostrarNotas
        onMudou: v => Preferencias.mostrarNotas = v
    }

    Liga {
        nome: qsTr("Uso do computador")
        detalhe: qsTr("Processador e memória na área de trabalho.")
        ligado: Preferencias.mostrarUso
        onMudou: v => Preferencias.mostrarUso = v
    }
}
