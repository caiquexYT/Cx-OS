import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.cx

Pagina {
    id: pagina

    readonly property var disco: uso.texto.split(/\s+/).map(Number) // total, usado, livre (bytes)

    function tamanho(bytes) {
        return bytes >= 1e9 ? qsTr("%1 GB").arg((bytes / 1e9).toFixed(1)) : qsTr("%1 MB").arg(Math.round(bytes / 1e6));
    }

    titulo: qsTr("Armazenamento")

    Comando {
        id: uso

        command: ["sh", "-c", "df -B1 --output=size,used,avail / | tail -1"]
    }

    Comando {
        id: pastas

        // Uma linha por pasta: bytes, tab, caminho.
        command: ["sh", "-c", "for d in DOWNLOAD DOCUMENTS PICTURES VIDEOS MUSIC; do p=$(xdg-user-dir $d); [ \"$p\" != \"$HOME\" ] && [ -d \"$p\" ] && du -sb \"$p\"; done; [ -d \"$HOME/.local/share/Trash\" ] && du -sb \"$HOME/.local/share/Trash\"; true"]
    }

    Acionar {
        id: limpar

        onFeito: {
            uso.repetir();
            pastas.repetir();
        }
    }

    Linha {
        nome: pagina.disco.length === 3 ? qsTr("%1 usados de %2").arg(pagina.tamanho(pagina.disco[1])).arg(pagina.tamanho(pagina.disco[0])) : qsTr("Calculando…")
        detalhe: pagina.disco.length === 3 ? qsTr("%1 livres").arg(pagina.tamanho(pagina.disco[2])) : ""

        Rectangle {
            implicitWidth: 240
            implicitHeight: 8
            radius: 4
            color: Tema.fundoAlto

            Rectangle {
                width: pagina.disco.length === 3 ? parent.width * pagina.disco[1] / pagina.disco[0] : 0
                height: parent.height
                radius: 4
                color: Tema.destaque
            }
        }
    }

    Acionar {
        id: importar
    }

    Linha {
        nome: qsTr("Trazer arquivos do Windows")
        detalhe: importar.running ? qsTr("Copiando… pode demorar.") : importar.resultado === "" ? qsTr("Copia Documentos, Imagens, Downloads, favoritos do navegador e outras pastas do Windows para a pasta Windows. Traz também as redes Wi-Fi que você exportar no Windows. O Windows não é alterado.") : importar.falhou ? qsTr("Não copiou. O Windows precisa estar neste computador, sem BitLocker, e deve haver espaço livre.") : qsTr("Copiado para a pasta Windows.")
        alerta: importar.falhou

        Acao {
            text: qsTr("Copiar")
            enabled: !importar.running
            onClicked: importar.rodar(["pkexec", "/usr/lib/cxos/importar-windows"])
        }
    }

    Repeater {
        model: pastas.texto ? pastas.texto.split("\n").map(l => l.split("\t")) : []

        Linha {
            id: pasta

            required property var modelData
            readonly property bool lixeira: modelData[1].endsWith("/Trash")

            nome: lixeira ? qsTr("Lixeira") : modelData[1].split("/").pop()
            detalhe: pagina.tamanho(Number(modelData[0]))

            Acao {
                visible: !pasta.lixeira
                text: qsTr("Abrir")
                onClicked: Quickshell.execDetached(["xdg-open", pasta.modelData[1]])
            }

            Confirmar {
                visible: pasta.lixeira
                rotulo: qsTr("Esvaziar")
                pergunta: qsTr("Apagar para sempre o que está na Lixeira?")
                onConfirmado: limpar.rodar(["gio", "trash", "--empty"])
            }
        }
    }

    // N-14: conferir pede a senha, porque lê arquivos de todos.
    Process {
        id: conferir

        property string relato
        property bool problema: false

        command: ["pkexec", "/usr/lib/cxos/verificar"]
        stdout: StdioCollector {
            id: achados
        }
        onExited: codigo => {
            problema = codigo === 1;
            relato = codigo === 0 ? qsTr("Os arquivos do sistema estão como foram instalados e o disco não tem erros.") : codigo === 126 || codigo === 127 ? qsTr("Cancelado.") : codigo !== 1 ? qsTr("Não deu para conferir.") : qsTr("Há problemas. Atualize o sistema ou volte para uma cópia:") + "\n" + achados.text.trim().split("\n").slice(0, 6).join("\n");
            if (problema)
                Quickshell.execDetached(["notify-send", "-a", "Cx OS", "-u", "critical", qsTr("Arquivos do sistema com problema"), qsTr("Veja em Ajustes > Armazenamento.")]);
        }
    }

    Linha {
        nome: qsTr("Arquivos do sistema")
        detalhe: conferir.running ? qsTr("Conferindo… pode demorar alguns minutos.") : conferir.relato || qsTr("Compara o que está instalado com o que veio nos pacotes e examina o disco.")
        alerta: conferir.problema

        Acao {
            text: qsTr("Conferir")
            enabled: !conferir.running
            onClicked: conferir.running = true
        }
    }

    Linha {
        nome: qsTr("Arquivos antigos de atualizações")
        detalhe: limpar.resultado || qsTr("Pacotes baixados que não são mais necessários.")
        alerta: limpar.falhou

        Acao {
            text: qsTr("Limpar")
            onClicked: limpar.rodar(["pkexec", "/usr/lib/cxos/pacman", "-Sc", "--noconfirm"])
        }
    }
}
