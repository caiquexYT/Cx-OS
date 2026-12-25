// Ajustes > Captura e gravação.
import Qt.labs.folderlistmodel
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.cx

Pagina {
    id: pagina

    readonly property string imagens: Preferencias.capPasta || "" // vazio = padrão
    property string pastaCapturas
    property string pastaGravacoes

    titulo: qsTr("Captura e gravação")

    Comando {
        command: ["sh", "-c", "CXOS_PASTA=\"$0\" cxos-captura pasta; CXOS_PASTA=\"$1\" /usr/lib/cxos/gravar pasta", Preferencias.capPasta, Preferencias.gravPasta]
        onPronto: {
            const [c, g] = texto.split("\n");
            pagina.pastaCapturas = c ?? "";
            pagina.pastaGravacoes = g ?? "";
        }
    }

    Secao {
        text: qsTr("Captura de tela")
    }

    Opcao {
        nome: qsTr("Modo ao abrir")
        detalhe: qsTr("Super + Shift + S ou PrtScn")
        valores: ["retangulo", "livre", "janela", "tela"]
        nomes: [qsTr("Retângulo"), qsTr("Forma livre"), qsTr("Janela"), qsTr("Tela inteira")]
        valor: Preferencias.capModo
        onEscolhido: v => Preferencias.capModo = v
    }

    Opcao {
        nome: qsTr("Formato")
        valores: ["png", "jpg"]
        nomes: ["PNG", "JPEG"]
        valor: Preferencias.capFormato
        onEscolhido: v => Preferencias.capFormato = v
    }

    Opcao {
        nome: qsTr("Atraso antes de capturar")
        valores: [0, 3, 5, 10]
        nomes: [qsTr("Sem atraso"), qsTr("3 segundos"), qsTr("5 segundos"), qsTr("10 segundos")]
        valor: Preferencias.capAtraso
        onEscolhido: v => Preferencias.capAtraso = v
    }

    Liga {
        nome: qsTr("Salvar automaticamente")
        detalhe: qsTr("Desligado, a captura fica só copiada e no aviso, até você salvar.")
        ligado: Preferencias.capSalvar
        onMudou: v => Preferencias.capSalvar = v
    }

    Liga {
        nome: qsTr("Copiar para a área de transferência")
        ligado: Preferencias.capCopiar
        onMudou: v => Preferencias.capCopiar = v
    }

    Linha {
        nome: qsTr("Pasta das capturas")
        detalhe: pagina.pastaCapturas

        Campo {
            implicitWidth: 260
            placeholderText: qsTr("Outra pasta (caminho completo)")
            text: Preferencias.capPasta
            onEditingFinished: if (text === "" || text.startsWith("/")) Preferencias.capPasta = text
        }

        Acao {
            text: qsTr("Abrir")
            onClicked: Quickshell.execDetached(["sh", "-c", "mkdir -p \"$0\" && gio open \"$0\"", pagina.pastaCapturas])
        }
    }

    Opcao {
        nome: qsTr("Idioma do texto nas imagens")
        detalhe: qsTr("Super + Shift + T lê o texto neste computador; nada é enviado.")
        valores: ["por+eng", "por", "eng"]
        nomes: [qsTr("Português e inglês"), qsTr("Português"), qsTr("Inglês")]
        valor: Preferencias.textoIdioma
        onEscolhido: v => Preferencias.textoIdioma = v
    }

    Secao {
        text: qsTr("Gravação")
    }

    Opcao {
        nome: qsTr("Quadros por segundo")
        valores: [30, 60]
        nomes: ["30", "60"]
        valor: Preferencias.gravFps
        onEscolhido: v => Preferencias.gravFps = v
    }

    Opcao {
        nome: qsTr("Resolução")
        valores: [0, 1080, 720]
        nomes: [qsTr("A da tela"), "1080p", "720p"]
        valor: Preferencias.gravAltura
        onEscolhido: v => Preferencias.gravAltura = v
    }

    Opcao {
        nome: qsTr("Qualidade")
        valores: ["alta", "media", "baixa"]
        nomes: [qsTr("Alta"), qsTr("Média"), qsTr("Arquivo menor")]
        valor: Preferencias.gravQualidade
        onEscolhido: v => Preferencias.gravQualidade = v
    }

    Opcao {
        nome: qsTr("Codec")
        detalhe: qsTr("H.264 toca em qualquer lugar; H.265 faz arquivos menores e usa mais o computador.")
        valores: ["h264", "h265"]
        nomes: ["H.264", "H.265"]
        valor: Preferencias.gravCodec
        onEscolhido: v => Preferencias.gravCodec = v
    }

    Opcao {
        nome: qsTr("Formato")
        valores: ["mp4", "mkv"]
        nomes: ["MP4", "MKV"]
        valor: Preferencias.gravFormato
        onEscolhido: v => Preferencias.gravFormato = v
    }

    Liga {
        nome: qsTr("Gravar o som do computador")
        ligado: Preferencias.gravSistema
        onMudou: v => Preferencias.gravSistema = v
    }

    Liga {
        nome: qsTr("Gravar o microfone")
        detalhe: qsTr("Super + Alt + M liga e desliga durante a gravação.")
        ligado: Preferencias.gravMic
        onMudou: v => Preferencias.gravMic = v
    }

    Linha {
        nome: qsTr("Pasta das gravações")
        detalhe: pagina.pastaGravacoes

        Campo {
            implicitWidth: 260
            placeholderText: qsTr("Outra pasta (caminho completo)")
            text: Preferencias.gravPasta
            onEditingFinished: if (text === "" || text.startsWith("/")) Preferencias.gravPasta = text
        }

        Acao {
            text: qsTr("Abrir")
            onClicked: Quickshell.execDetached(["sh", "-c", "mkdir -p \"$0\" && gio open \"$0\"", pagina.pastaGravacoes])
        }
    }

    Secao {
        text: qsTr("Gravação em segundo plano")
    }

    Liga {
        nome: qsTr("Guardar os últimos momentos")
        detalhe: qsTr("Desligada por padrão. Ligada, o computador grava o tempo todo e Super + Alt + G salva o que acabou de acontecer. Gasta bateria e processador.")
        ligado: Preferencias.fundoLigado
        onMudou: v => {
            Preferencias.fundoLigado = v;
            Quickshell.execDetached(["sh", "-c", `${Preferencias.comando} captura fundo`]);
        }
    }

    Opcao {
        nome: qsTr("Quanto guardar")
        // Cerca de 1 MB por segundo de tela cheia: uma estimativa, o tamanho real depende do que aparece.
        detalhe: qsTr("Ocupa até cerca de %1 MB no disco (estimativa).").arg(Preferencias.fundoSegundos)
        valores: [30, 60, 120, 300]
        nomes: [qsTr("30 segundos"), qsTr("1 minuto"), qsTr("2 minutos"), qsTr("5 minutos")]
        valor: Preferencias.fundoSegundos
        onEscolhido: v => {
            Preferencias.fundoSegundos = v;
            Quickshell.execDetached(["sh", "-c", `${Preferencias.comando} captura fundo`]);
        }
    }

    Secao {
        text: qsTr("Privacidade")
    }

    Linha {
        nome: qsTr("Aviso de gravação")
        detalhe: qsTr("Um indicador vermelho fica na tela enquanto grava. O microfone só entra quando você liga.")
    }

    Linha {
        nome: qsTr("Arquivos temporários")
        detalhe: qsTr("Fotos usadas na tela de escolha e sobras da gravação em segundo plano.")

        Confirmar {
            rotulo: qsTr("Limpar")
            onConfirmado: Quickshell.execDetached(["sh", "-c", "rm -rf \"$XDG_RUNTIME_DIR/cxos-captura\" \"$HOME/.cache/cxos/fundo\""])
        }
    }

    Linha {
        nome: qsTr("Atalhos")
        detalhe: qsTr("Todos podem ser trocados.")

        Acao {
            text: qsTr("Configurar")
            onClicked: Quickshell.execDetached(["sh", "-c", `${Preferencias.comando} ajustes abrir atalhos`])
        }
    }

    Secao {
        text: qsTr("Capturas recentes")
    }

    Linha {
        visible: recentes.count === 0
        nome: qsTr("Nenhuma ainda")
    }

    Repeater {
        model: FolderListModel {
            id: recentes

            folder: pagina.pastaCapturas ? `file://${pagina.pastaCapturas}` : ""
            nameFilters: ["*.png", "*.jpg"]
            showDirs: false
            sortField: FolderListModel.Time
        }

        Linha {
            id: captura

            required property string fileName
            required property string filePath
            required property int index

            visible: index < 8
            nome: fileName

            Acao {
                text: qsTr("Editar")
                onClicked: Quickshell.execDetached(["sh", "-c", `${Preferencias.comando} captura editar "$0"`, captura.filePath])
            }

            Acao {
                text: qsTr("Lixeira")
                onClicked: Quickshell.execDetached(["gio", "trash", captura.filePath])
            }
        }
    }
}
