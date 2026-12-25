import QtQuick
import Quickshell
import qs.cx

Pagina {
    id: pagina

    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay).slice().sort((a, b) => a.name.localeCompare(b.name))

    titulo: qsTr("Ao ligar")

    Text {
        text: qsTr("Os apps marcados abrem sozinhos quando você entra.")
        color: Tema.textoFraco
        font: Tema.fonte
    }

    Repeater {
        model: pagina.apps

        Liga {
            required property var modelData

            nome: modelData.name
            ligado: Preferencias.inicio.includes(modelData.id)
            onMudou: v => Preferencias.inicio = v ? Preferencias.inicio.concat([modelData.id]) : Preferencias.inicio.filter(i => i !== modelData.id)
        }
    }
}
