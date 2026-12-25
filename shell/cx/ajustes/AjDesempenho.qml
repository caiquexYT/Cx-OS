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

    function gb(mib) {
        return qsTr("%1 GB").arg((mib / 1024).toFixed(1));
    }

    titulo: qsTr("Desempenho")

    Comando {
        id: leitura

        command: ["cxos", "medir"]
    }

    // Só mede enquanto esta página está aberta.
    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: leitura.repetir()
    }

    Linha {
        nome: qsTr("Processador")
        detalhe: pagina.pronto ? qsTr("%1% em uso").arg(Math.round(pagina.agora[1])) : qsTr("Medindo…")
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
