// O que o computador está gastando agora, e um relatório para quando ele parecer lento ou quente.
import QtQuick
import Quickshell
import qs.cx

Pagina {
    id: pagina

    // hora,cpu%,ram_usada,ram_total,troca,temperatura,interface,compositor,processos,maiores
    readonly property var agora: leitura.texto.split(",")
    readonly property bool pronto: agora.length === 10
    readonly property var nomes: ({ quickshell: qsTr("Interface do Cx OS"), Hyprland: qsTr("Janelas do Cx OS"), firefox: "Firefox", "soffice.bin": "LibreOffice" })
    property bool gravando: false
    readonly property var porques: ({ quickshell: qsTr("Interface do Cx OS: abrir menus e painéis gasta por um instante."), Hyprland: qsTr("Desenha as janelas: sobe ao mexer nelas ou com vídeo."), firefox: qsTr("Navegador: vídeo e páginas pesadas gastam mais."), "Isolated Web Co": qsTr("Uma aba do navegador: feche a que estiver pesando."), "Web Content": qsTr("Uma aba do navegador: feche a que estiver pesando."), "soffice.bin": qsTr("LibreOffice trabalhando num documento."), pacman: qsTr("Instalando ou atualizando. Para sozinho."), flatpak: qsTr("Instalando ou atualizando um app. Para sozinho."), "gnome-software": qsTr("A loja de apps procurando atualizações."), wineserver: qsTr("Um programa do Windows aberto.") })

    function gb(mib) {
        return qsTr("%1 GB").arg((mib / 1024).toFixed(1));
    }

    titulo: qsTr("Desempenho")

    function porque(nome) {
        return porques[nome] ?? (nome.toLowerCase().endsWith(".exe") ? porques.wineserver : qsTr("Se não for um programa que você abriu e continuar assim, reinicie o computador."));
    }

    Comando {
        id: gasto

        command: ["cxos", "gastando"]
    }

    Comando {
        id: leitura

        command: ["cxos", "medir"]
    }

    // Só mede enquanto esta página está aberta.
    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: {
            leitura.repetir();
            gasto.repetir();
        }
    }

    Opcao {
        nome: qsTr("Nível de leveza")
        detalhe: qsTr("Liga de uma vez os controles abaixo. Cada um também muda sozinho, e Desfazer volta.")
        valores: ["completo", "leve", "maximo"]
        nomes: [qsTr("Completo"), qsTr("Leve"), qsTr("Máximo")]
        vazio: qsTr("Do seu jeito")
        valor: Preferencias.nivel
        onEscolhido: v => Preferencias.aplicarNivel(v)
    }

    Liga {
        nome: qsTr("Fundo animado")
        detalhe: qsTr("Gasta processador só com a área de trabalho livre.")
        ligado: Preferencias.animarFundo
        onMudou: v => Preferencias.animarFundo = v
    }

    Opcao {
        nome: qsTr("Animações")
        valores: ["normal", "reduzido", "nenhum"]
        nomes: [qsTr("Normal"), qsTr("Reduzido"), qsTr("Nenhum")]
        valor: Preferencias.movimento
        onEscolhido: v => Preferencias.movimento = v
    }

    Liga {
        nome: qsTr("Transparência e desfoque")
        detalhe: qsTr("Custo alto de placa de vídeo e memória.")
        ligado: Preferencias.material === "vidro"
        onMudou: v => Preferencias.material = v ? "vidro" : "solido"
    }

    Liga {
        nome: qsTr("Sombras nas janelas")
        ligado: Preferencias.sombras
        onMudou: v => Preferencias.sombras = v
    }

    Liga {
        nome: qsTr("Relógio grande na área de trabalho")
        detalhe: qsTr("Os outros quadros se ligam e desligam em Win+C.")
        ligado: Preferencias.mostrarDiaHora
        onMudou: v => Preferencias.mostrarDiaHora = v
    }

    Opcao {
        nome: qsTr("Quem desenha a interface")
        detalhe: qsTr("Pelo processador gasta bem menos memória sem placa de vídeo, mas o Alt+Tab mostra ícones no lugar das prévias. A tela reabre ao trocar.")
        valores: ["auto", "placa", "processador"]
        nomes: [qsTr("Automático"), qsTr("Placa de vídeo"), qsTr("Processador")]
        valor: Preferencias.desenho
        onEscolhido: v => Preferencias.desenho = v
    }

    Liga {
        nome: qsTr("Ícones de programas do Windows na barra")
        detalhe: qsTr("Desligar libera memória quando há programas do Windows instalados.")
        ligado: Preferencias.bandeja
        onMudou: v => Preferencias.bandeja = v
    }

    Opcao {
        nome: qsTr("Economia automática")
        detalhe: qsTr("Tira o desfoque e encurta as animações com pouca bateria ou pouca memória.")
        valores: [0, 20, 40, 100]
        nomes: [qsTr("Desligada"), qsTr("Bateria em 20%"), qsTr("Bateria em 40%"), qsTr("Sempre na bateria")]
        valor: Preferencias.economiaBateria
        onEscolhido: v => Preferencias.economiaBateria = v
    }

    Secao {
        text: qsTr("Gasto agora")
    }

    Linha {
        nome: qsTr("Processador")
        detalhe: pagina.pronto ? qsTr("%1% em uso").arg(Math.round(pagina.agora[1])) : qsTr("Medindo…")
    }

    Repeater {
        model: gasto.texto ? gasto.texto.split("\n") : []

        Linha {
            required property string modelData
            readonly property int corte: modelData.indexOf(":")
            readonly property string programa: modelData.slice(corte + 1)

            nome: qsTr("Gastando agora: %1").arg(pagina.nomes[programa] ?? programa)
            detalhe: qsTr("%1% do processador. %2").arg(modelData.slice(0, corte)).arg(pagina.porque(programa))
        }
    }

    Linha {
        nome: qsTr("Memória")
        detalhe: pagina.pronto ? qsTr("%1 de %2 em uso").arg(pagina.gb(pagina.agora[2])).arg(pagina.gb(pagina.agora[3])) : qsTr("Medindo…")
    }

    Linha {
        nome: qsTr("Temperatura do processador")
        detalhe: !pagina.pronto ? qsTr("Medindo…") : pagina.agora[5] ? qsTr("%1 °C").arg(pagina.agora[5]) : qsTr("Este computador não informa a temperatura.")
    }

    Repeater {
        model: pagina.pronto && pagina.agora[9] ? pagina.agora[9].split(";").map(p => p.split(":")) : []

        Linha {
            required property var modelData
            required property int index

            nome: pagina.nomes[modelData[0]] ?? modelData[0]
            detalhe: (index === 0 ? qsTr("Quem mais usa memória: ") : "") + qsTr("%1 MB").arg(modelData[1])
        }
    }

    Linha {
        nome: qsTr("Relatório")
        detalhe: pagina.gravando ? qsTr("Gravando em Documentos por 1 hora. Pode fechar os Ajustes e usar o computador.") : qsTr("Se o computador ficar lento ou quente, grave 1 hora de medidas num arquivo.")

        Acao {
            text: qsTr("Gravar 1 hora")
            enabled: !pagina.gravando
            onClicked: {
                Quickshell.execDetached(["cxos", "medir", "gravar", "60"]);
                pagina.gravando = true;
            }
        }
    }
}
