import QtQuick
import Quickshell
import qs.cx

Pagina {
    id: pagina

    // Sem estes o sistema não funciona; por isso não têm botão de desinstalar.
    readonly property var essenciais: ["cxos-ajustes", "cxos-instalar", "org.gnome.Nautilus", "org.gnome.Software"]
    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay && a.name.toLowerCase().includes(busca.text.toLowerCase())).slice().sort((a, b) => a.name.localeCompare(b.name))

    titulo: qsTr("Apps instalados")

    Acionar {
        id: remover
    }

    Linha {
        nome: qsTr("Instalar novos apps")
        detalhe: qsTr("Loja com os apps livres do Flathub.")

        Acao {
            highlighted: true
            text: qsTr("Abrir a Loja")
            onClicked: Quickshell.execDetached(["gnome-software"])
        }
    }

    Linha {
        nome: qsTr("Procurar")
        detalhe: remover.running ? qsTr("Desinstalando…") : remover.resultado
        alerta: remover.falhou

        Campo {
            id: busca

            implicitWidth: 240
            placeholderText: qsTr("Nome do app")
        }
    }

    Repeater {
        model: pagina.apps

        Linha {
            id: app

            required property var modelData

            nome: modelData.name
            detalhe: modelData.comment

            Acao {
                text: qsTr("Abrir")
                onClicked: app.modelData.execute()
            }

            Confirmar {
                visible: !pagina.essenciais.includes(app.modelData.id)
                rotulo: qsTr("Desinstalar")
                pergunta: qsTr("Desinstalar %1?").arg(app.modelData.name)
                onConfirmado: remover.rodar(["cxos", "desinstalar", app.modelData.id])
            }
        }
    }
}
