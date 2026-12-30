// O que o computador está gastando agora, e um relatório para quando ele parecer lento ou quente.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.cx

Pagina {
    id: pagina

    // hora,cpu%,ram_usada,ram_total,troca,temperatura,interface,compositor,processos,maiores
    readonly property var agora: leitura.texto.split(",")
    readonly property bool pronto: agora.length === 10
    readonly property var nomes: ({ quickshell: qsTr("Interface do Cx OS"), Hyprland: qsTr("Janelas do Cx OS"), firefox: "Firefox", "soffice.bin": "LibreOffice" })
    property bool gravando: false
    readonly property var porques: ({ quickshell: qsTr("Interface do Cx OS: abrir menus e painéis gasta por um instante."), Hyprland: qsTr("Desenha as janelas: sobe ao mexer nelas ou com vídeo."), firefox: qsTr("Navegador: vídeo e páginas pesadas gastam mais."), "Isolated Web Co": qsTr("Uma aba do navegador: feche a que estiver pesando."), "Web Content": qsTr("Uma aba do navegador: feche a que estiver pesando."), "soffice.bin": qsTr("LibreOffice trabalhando num documento."), pacman: qsTr("Instalando ou atualizando. Para sozinho."), flatpak: qsTr("Instalando ou atualizando um app. Para sozinho."), "gnome-software": qsTr("A loja de apps procurando atualizações."), wineserver: qsTr("Um programa do Windows aberto.") })

    // programa -> MiB, dos que mais usam memória
    readonly property var maiores: {
        const m = {};
        if (pronto && agora[9])
            for (const p of agora[9].split(";")) {
                const [nome, mib] = p.split(":");
                m[nome] = mib;
            }
        return m;
    }

    function gb(mib) {
        return qsTr("%1 GB").arg((mib / 1024).toFixed(1));
    }

    titulo: qsTr("Desempenho")

    function porque(nome) {
        return porques[nome] ?? (nome.toLowerCase().endsWith(".exe") ? porques.wineserver : qsTr("Se não for um programa que você abriu e continuar assim, reinicie o computador."));
    }

    function tempo(segundos) {
        const min = Math.round(segundos / 60);
        return min < 1 ? qsTr("menos de 1 minuto") : min < 60 ? qsTr("%1 min").arg(min) : qsTr("%1 h %2 min").arg(Math.floor(min / 60)).arg(min % 60);
    }

    Comando {
        id: semana

        command: ["/usr/lib/cxos/consumo", "mostrar"]
    }

    Comando {
        id: abertas

        command: ["cxos", "janelas"]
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
            abertas.repetir();
        }
    }

    Opcao {
        nome: qsTr("Pausar programas minimizados")
        detalhe: qsTr("Poupa memória e bateria. Voltam como estavam; enquanto pausados, não recebem mensagens.")
        valores: [5, 15, 30, 0]
        nomes: valores.map(v => v ? qsTr("Depois de %1 minutos").arg(v) : qsTr("Nunca"))
        valor: Preferencias.congelarMin
        onEscolhido: v => Preferencias.congelarMin = v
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
        // ScriptModel: a linha do mesmo programa não é recriada a cada medição; a pergunta do "Fechar" sumia em até 3 s.
        model: ScriptModel {
            values: Object.keys(pagina.maiores)
        }

        Linha {
            required property string modelData
            required property int index

            readonly property var enderecos: abertas.texto.split("\n").map(l => l.split(" ")).filter(l => l[1] === modelData).map(l => l[0])

            nome: pagina.nomes[modelData] ?? modelData
            detalhe: (index === 0 ? qsTr("Quem mais usa memória: ") : "") + qsTr("%1 MB").arg(pagina.maiores[modelData])

            // N-06: fechar pede confirmação e é como o X da janela (o programa pergunta se há algo a salvar).
            Confirmar {
                visible: enderecos.length > 0 && modelData !== "quickshell" // a própria interface não se fecha por aqui
                rotulo: qsTr("Fechar")
                pergunta: qsTr("Fechar o programa? Ele pergunta antes se houver algo não salvo.")
                onConfirmado: {
                    Janelas.acordar();
                    for (const e of enderecos)
                        Hyprland.dispatch(`hl.dsp.window.close({ window = "address:${e}" })`);
                }
            }
        }
    }

    Repeater {
        model: semana.texto ? semana.texto.split("\n") : []

        Linha {
            required property string modelData
            required property int index
            readonly property int corte: modelData.indexOf(" ")
            readonly property string programa: modelData.slice(corte + 1)

            nome: pagina.nomes[programa] ?? programa
            detalhe: (index === 0 ? qsTr("Quem mais usou o processador nos últimos 7 dias. ") : "") + qsTr("%1 de processador. %2").arg(pagina.tempo(Number(modelData.slice(0, corte)))).arg(pagina.porques[programa] ?? "")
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
