// Cópias do sistema (btrfs): uma antes de cada instalação, remoção ou atualização. Voltar vale depois
// de reiniciar e não mexe nos arquivos pessoais.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

ColumnLayout {
    id: raiz

    property var copias: []
    property bool temCopias: true
    property string aviso

    function quando(texto) {
        return Qt.formatDateTime(new Date(texto.replace(" ", "T")), "dd/MM/yyyy HH:mm");
    }

    // A descrição é o comando que ia rodar (vem do snap-pac).
    function motivo(texto) {
        if (/pacman\s+-S\S*u/.test(texto))
            return qsTr("antes de atualizar o sistema");
        if (/pacman\s+-R/.test(texto))
            return qsTr("antes de remover um programa");
        if (/pacman\s+-(S|U)/.test(texto))
            return qsTr("antes de instalar um programa");
        return qsTr("antes de uma mudança");
    }

    Layout.fillWidth: true
    spacing: 0

    Process {
        id: listar

        running: true
        command: ["snapper", "-c", "root", "--iso", "--csvout", "list", "--columns", "number,type,date,description"]
        stdout: StdioCollector {
            id: saida
        }
        onExited: codigo => {
            raiz.temCopias = codigo === 0;
            raiz.copias = saida.text.trim().split("\n").slice(1).map(l => l.split(",")).filter(c => c[1] === "pre" || c[1] === "single" && c[0] !== "0")
                .map(c => ({ numero: c[0], data: c[2], texto: c.slice(3).join(",").replace(/^"|"$/g, "") })).reverse().slice(0, 10);
        }
    }

    Process {
        id: voltar

        onExited: codigo => raiz.aviso = codigo === 0 ? qsTr("Pronto. Reinicie o computador para voltar.") : qsTr("Não foi possível voltar. Nada foi alterado.")
    }

    Secao {
        text: qsTr("Voltar a como estava antes")
    }

    Linha {
        nome: raiz.aviso || (!raiz.temCopias ? qsTr("Este computador não guarda cópias do sistema.") : raiz.copias.length === 0 ? qsTr("Ainda não há cópias. A primeira é feita na próxima mudança.") : qsTr("Os arquivos pessoais não mudam."))
        detalhe: raiz.temCopias ? qsTr("Se o computador não ligar direito, o menu de inicialização também tem as cópias.") : qsTr("Elas só existem quando o disco foi preparado pelo instalador (btrfs).")
    }

    Repeater {
        model: raiz.copias

        Linha {
            id: copia

            required property var modelData

            nome: raiz.quando(modelData.data)
            detalhe: raiz.motivo(modelData.texto)

            Confirmar {
                rotulo: qsTr("Voltar")
                pergunta: qsTr("Voltar o sistema para este momento?")
                onConfirmado: {
                    voltar.command = ["pkexec", "/usr/lib/cxos/restaurar", copia.modelData.numero];
                    voltar.running = true;
                }
            }
        }
    }
}
