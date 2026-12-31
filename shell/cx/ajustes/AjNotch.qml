// O notch: o que ele mostra, por quanto tempo, a aparência e em quais telas aparece.
import QtQuick
import Quickshell
import qs.cx
import "../NotchEstado.js" as Estado

Pagina {
    id: pagina

    readonly property var telas: Array.from(Quickshell.screens, t => t.name)
    readonly property string principal: Estado.principal(Array.from(Quickshell.screens, t => ({ name: t.name, x: t.x, y: t.y })), Preferencias.notchMonitor)

    function segundos(valores) {
        return valores.map(s => s === 0 ? qsTr("Até fechar") : qsTr("%1 segundos").arg(s));
    }

    function mostrarEm(nome, sim) {
        const outros = Preferencias.notchOutros.filter(n => n !== nome);
        Preferencias.notchOutros = sim ? outros.concat([nome]) : outros;
    }

    titulo: qsTr("Notch")

    Liga {
        nome: qsTr("Mostrar o notch")
        detalhe: qsTr("Fica no alto da tela. Abre com o mouse em cima ou pelo atalho.")
        ligado: Preferencias.notch
        onMudou: v => Preferencias.notch = v
    }

    Secao {
        text: qsTr("O que aparece")
    }

    Liga {
        nome: qsTr("Música e vídeo")
        detalhe: qsTr("Capa, título e botões quando começa a tocar.")
        ligado: Preferencias.notchMidia
        onMudou: v => Preferencias.notchMidia = v
    }

    Opcao {
        nome: qsTr("Tempo aberto ao trocar de música")
        valores: [2, 4, 6, 10]
        nomes: pagina.segundos(valores)
        valor: Preferencias.notchMidiaSegundos
        onEscolhido: v => Preferencias.notchMidiaSegundos = v
    }

    Liga {
        nome: qsTr("Bateria ao ligar ou tirar o carregador")
        ligado: Preferencias.notchBateria
        onMudou: v => Preferencias.notchBateria = v
    }

    Opcao {
        nome: qsTr("Tempo do aviso de bateria")
        valores: [2, 4, 6, 10]
        nomes: pagina.segundos(valores)
        valor: Preferencias.notchBateriaSegundos
        onEscolhido: v => Preferencias.notchBateriaSegundos = v
    }

    Liga {
        nome: qsTr("Gravação de tela e microfone")
        detalhe: qsTr("Enquanto uma gravação está em andamento, o indicador não some.")
        ligado: Preferencias.notchGravacao
        onMudou: v => Preferencias.notchGravacao = v
    }

    Liga {
        nome: qsTr("Notificações urgentes")
        detalhe: qsTr("As comuns continuam no canto da tela.")
        ligado: Preferencias.notchUrgente
        onMudou: v => Preferencias.notchUrgente = v
    }

    Opcao {
        nome: qsTr("Tempo da notificação urgente")
        valores: [0, 5, 10, 30]
        nomes: pagina.segundos(valores)
        valor: Preferencias.notchUrgenteSegundos
        onEscolhido: v => Preferencias.notchUrgenteSegundos = v
    }

    Opcao {
        nome: qsTr("Urgente com a tela bloqueada")
        detalhe: qsTr("O texto da mensagem nunca aparece na tela bloqueada.")
        valores: ["app", "nada"]
        nomes: [qsTr("Só o nome do app"), qsTr("Não mostrar")]
        valor: Preferencias.notchBloqueio
        onEscolhido: v => Preferencias.notchBloqueio = v
    }

    Secao {
        text: qsTr("Aparência")
    }

    Opcao {
        nome: qsTr("Posição")
        detalhe: qsTr("Recorte: para notebook com a câmera dentro da tela. O computador não informa onde ela fica, então a escolha e a medida são suas.")
        valores: ["barra", "recorte"]
        nomes: [qsTr("Barra no alto"), qsTr("Em volta do recorte")]
        valor: Preferencias.notchLayout
        onEscolhido: v => Preferencias.notchLayout = v
    }

    Opcao {
        visible: Preferencias.notchLayout === "recorte"
        nome: qsTr("Largura do recorte")
        valores: [120, 160, 200, 240, 280, 320]
        nomes: valores.map(String)
        valor: Preferencias.notchRecorteLargura
        onEscolhido: v => Preferencias.notchRecorteLargura = v
    }

    Opcao {
        visible: Preferencias.notchLayout === "recorte"
        nome: qsTr("Altura do recorte")
        valores: [24, 28, 32, 36, 40, 48]
        nomes: valores.map(String)
        valor: Preferencias.notchRecorteAltura
        onEscolhido: v => Preferencias.notchRecorteAltura = v
    }

    Opcao {
        nome: qsTr("Tamanho")
        detalhe: qsTr("Também acompanha o tamanho do texto da Acessibilidade.")
        valores: ["pequeno", "normal", "grande"]
        nomes: [qsTr("Pequeno"), qsTr("Normal"), qsTr("Grande")]
        valor: Preferencias.notchTamanho
        onEscolhido: v => Preferencias.notchTamanho = v
    }

    Opcao {
        nome: qsTr("Cor de fundo")
        valores: ["preto", "grafite", "cartao"]
        nomes: [qsTr("Preto"), qsTr("Grafite"), qsTr("Cinza")]
        valor: Preferencias.notchCor
        onEscolhido: v => Preferencias.notchCor = v
    }

    Liga {
        nome: qsTr("Aparecer também em tela cheia")
        detalhe: qsTr("Desligado, jogos e vídeos em tela cheia cobrem o notch. Gravação e urgência aparecem sempre.")
        ligado: Preferencias.notchTelaCheia
        onMudou: v => Preferencias.notchTelaCheia = v
    }

    Secao {
        text: qsTr("Telas")
    }

    Opcao {
        nome: qsTr("Tela principal do notch")
        valores: [""].concat(pagina.telas)
        nomes: [qsTr("Automática")].concat(pagina.telas)
        valor: Preferencias.notchMonitor
        onEscolhido: v => Preferencias.notchMonitor = v
    }

    Repeater {
        model: pagina.telas.filter(n => n !== pagina.principal)

        Liga {
            required property string modelData

            nome: qsTr("Mostrar também em %1").arg(modelData)
            ligado: Preferencias.notchOutros.includes(modelData)
            onMudou: v => pagina.mostrarEm(modelData, v)
        }
    }

    Linha {
        nome: qsTr("Voltar o notch ao de fábrica")

        Acao {
            text: qsTr("Restaurar")
            onClicked: Preferencias.restaurarParte("notch")
        }

        Acao {
            text: qsTr("Desfazer a última mudança")
            onClicked: Preferencias.desfazer()
        }
    }
}
