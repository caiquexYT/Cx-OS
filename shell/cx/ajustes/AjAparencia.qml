import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx
import qs.cx.fundo

Pagina {
    id: pagina

    property var fotos: []

    titulo: qsTr("Aparência")

    function mudar(chave, valor) {
        Preferencias.aplicarAparencia({ [chave]: valor });
    }

    Secao {
        Layout.topMargin: 0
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
            enabled: Preferencias.anterior !== null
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
                border.width: Preferencias.destaque === modelData[0] ? 3 : 0
                border.color: Tema.texto

                Accessible.name: modelData[2]
                Accessible.role: Accessible.Button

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
        detalhe: qsTr("Custo baixo de placa de vídeo.")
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

        command: ["sh", "-c", "d=$(xdg-user-dir DOCUMENTS 2>/dev/null || echo \"$HOME/Documentos\"); mkdir -p \"$d\" && printf '%s\\n' \"$0\" > \"$d/tema-cx.json\"", JSON.stringify(Preferencias.aparenciaAtual(), null, 2)]
        onExited: codigo => pagina.mensagem = codigo === 0 ? qsTr("Salvo em Documentos/tema-cx.json.") : qsTr("Não deu para salvar em Documentos.")
    }

    Process {
        id: importar

        command: ["sh", "-c", "head -c 20000 \"$(xdg-user-dir DOCUMENTS 2>/dev/null || echo \"$HOME/Documentos\")/tema-cx.json\""]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    Preferencias.aplicarAparencia(JSON.parse(text));
                    pagina.mensagem = qsTr("Tema aplicado. Dá para voltar com Desfazer.");
                } catch (e) {
                    pagina.mensagem = qsTr("Não achei um tema válido em Documentos/tema-cx.json.");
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

    Linha {
        nome: qsTr("Dia e hora na área de trabalho")
        detalhe: qsTr("Grandes, no meio, sobre qualquer papel de parede.")

        Chave {
            checked: Preferencias.mostrarDiaHora
            onToggled: Preferencias.mostrarDiaHora = checked
        }
    }

    Text {
        Layout.topMargin: 16
        Layout.bottomMargin: 8
        text: qsTr("Papel de parede")
        color: Tema.texto
        font: Tema.fonte
    }

    Flow {
        Layout.fillWidth: true
        spacing: 8

        Repeater {
            model: ["", Quickshell.shellPath("assets/wallpaper.webp"), Quickshell.shellPath("assets/amanhecer.webp")].concat(pagina.fotos)

            Rectangle {
                id: foto

                required property string modelData

                width: 168
                height: 100
                color: Tema.fundoAlto
                border.width: Preferencias.papel === modelData ? 2 : 1
                border.color: Preferencias.papel === modelData ? Tema.destaque : Tema.linha

                Image {
                    anchors.fill: parent
                    anchors.margins: 2
                    asynchronous: true
                    sourceSize.width: 336
                    fillMode: Image.PreserveAspectCrop
                    source: foto.modelData ? "file://" + foto.modelData : ""
                }

                // As ondas nas cores atuais.
                OndasDesenho {
                    anchors.fill: parent
                    anchors.margins: 2
                    visible: foto.modelData === ""
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: pagina.mudar("papel", foto.modelData)
                }
            }
        }
    }

    Text {
        Layout.topMargin: 8
        visible: pagina.fotos.length === 0
        text: qsTr("Fotos na pasta Imagens aparecem aqui.")
        color: Tema.textoFraco
        font: Tema.fonte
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

    Linha {
        nome: qsTr("Cor do dia e da hora")
        detalhe: qsTr("Com sombra leve para ler sobre fotos.")

        EscolhaDeCor {
            valor: Preferencias.corTexto
            opcoes: [["#ffffff", qsTr("Branco")], ["#111216", qsTr("Preto")]].concat(Preferencias.destaques.slice(0, 5).map(d => [d[0], d[2]]))
            onEscolhido: cor => Preferencias.corTexto = cor
        }
    }
}
