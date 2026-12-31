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
    property string fabrica // número da cópia feita no fim da instalação
    readonly property string nomeFabrica: "Estado de fábrica" // o mesmo do final.sh
    property bool temCopias: true
    property string aviso
    // Ligado por uma cópia (pelo menu de inicialização): o snapper não lista nada ali, então o que se oferece
    // é voltar para a própria cópia em que o computador está.
    readonly property string ligadaPor: (linhaKernel.text().match(/@snapshots\/(\d+)\/snapshot/) || ["", ""])[1]

    function voltarPara(numero) {
        voltar.command = ["pkexec", "/usr/lib/cxos/restaurar", numero];
        voltar.running = true;
    }

    function quando(texto) {
        return Qt.formatDateTime(new Date(texto.replace(" ", "T")), Qt.locale().dateFormat(Locale.ShortFormat).replace(/y+/, "yyyy") + " HH:mm");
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

    FileView {
        id: linhaKernel

        path: "/proc/cmdline"
        blockLoading: true
    }

    Process {
        id: listar

        running: true
        command: ["snapper", "-c", "root", "--iso", "--csvout", "list", "--columns", "number,type,date,description"]
        stdout: StdioCollector {
            id: saida
        }
        onExited: codigo => {
            raiz.temCopias = codigo === 0;
            const todas = saida.text.trim().split("\n").slice(1).map(l => l.split(",")).filter(c => c[1] === "pre" || c[1] === "single" && c[0] !== "0")
                .map(c => ({ numero: c[0], data: c[2], texto: c.slice(3).join(",").replace(/^"|"$/g, "") }));
            raiz.fabrica = todas.find(c => c.texto === raiz.nomeFabrica)?.numero ?? "";
            raiz.copias = todas.filter(c => c.texto !== raiz.nomeFabrica).reverse().slice(0, 10);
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
        nome: raiz.aviso || (raiz.ligadaPor ? qsTr("Você ligou o computador por uma cópia anterior.") : !raiz.temCopias ? qsTr("Este computador não guarda cópias do sistema.") : raiz.copias.length === 0 ? qsTr("Ainda não há cópias. A primeira é feita na próxima mudança.") : qsTr("Os arquivos pessoais não mudam."))
        detalhe: raiz.ligadaPor ? qsTr("Para ficar com ela, volte o sistema e reinicie. Os arquivos pessoais não mudam.") : raiz.temCopias ? qsTr("Se o computador não ligar direito, o menu de inicialização também tem as cópias.") : qsTr("Elas só existem quando o disco foi preparado pelo instalador.")

        Confirmar {
            visible: raiz.ligadaPor !== "" && !raiz.aviso
            rotulo: qsTr("Voltar para esta cópia")
            pergunta: qsTr("Voltar o sistema para esta cópia?")
            onConfirmado: raiz.voltarPara(raiz.ligadaPor)
        }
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
                onConfirmado: raiz.voltarPara(copia.modelData.numero)
            }
        }
    }

    Linha {
        visible: raiz.fabrica !== "" && !raiz.ligadaPor
        nome: qsTr("Restaurar como saiu da instalação")
        detalhe: qsTr("Desfaz programas, contas e ajustes do sistema feitos depois. Os arquivos pessoais ficam.")

        Confirmar {
            rotulo: qsTr("Restaurar")
            pergunta: qsTr("Voltar o sistema ao estado de fábrica? Programas instalados e contas criadas depois saem.")
            onConfirmado: raiz.voltarPara(raiz.fabrica)
        }
    }
}
