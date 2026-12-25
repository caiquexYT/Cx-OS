// Aplicativo padrão para cada tipo de arquivo (via `gio mime`).
import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Io
import qs.cx

Pagina {
    id: pagina

    titulo: qsTr("Apps padrão")

    Repeater {
        model: [
            { nome: qsTr("Navegador"), tipos: ["x-scheme-handler/https", "x-scheme-handler/http", "text/html"] },
            { nome: qsTr("Arquivos"), tipos: ["inode/directory"] },
            { nome: qsTr("Editor de texto"), tipos: ["text/plain"] },
            { nome: qsTr("Imagens"), tipos: ["image/jpeg", "image/png", "image/webp", "image/gif"] },
            { nome: qsTr("PDF"), tipos: ["application/pdf"] },
            { nome: qsTr("Vídeos"), tipos: ["video/mp4", "video/x-matroska", "video/webm"] },
            { nome: qsTr("Música"), tipos: ["audio/mpeg", "audio/flac", "audio/ogg"] }
        ]

        Linha {
            id: linha

            required property var modelData
            property var apps: []
            property string padrao

            function nomeDe(arquivo) {
                return DesktopEntries.byId(arquivo.replace(/\.desktop$/, ""))?.name ?? arquivo;
            }

            nome: modelData.nome
            detalhe: apps.length ? "" : qsTr("Nenhum app instalado abre este tipo")

            Process {
                id: consulta

                running: true
                command: ["env", "LC_ALL=C", "gio", "mime", linha.modelData.tipos[0]]
                stdout: StdioCollector {
                    onStreamFinished: {
                        const primeira = text.split("\n")[0];
                        linha.padrao = primeira.startsWith("Default") ? primeira.split(": ").pop().trim() : "";
                        linha.apps = [...new Set(text.match(/[\w.+-]+\.desktop/g) ?? [])];
                    }
                }
            }

            ComboBox {
                visible: linha.apps.length > 0
                implicitWidth: 280
                model: linha.apps.map(linha.nomeDe)
                currentIndex: linha.apps.indexOf(linha.padrao)
                onActivated: i => {
                    linha.padrao = linha.apps[i];
                    Quickshell.execDetached(["sh", "-c", "for t in \"$@\"; do gio mime \"$t\" \"$0\"; done", linha.apps[i]].concat(linha.modelData.tipos));
                }
            }
        }
    }
}
