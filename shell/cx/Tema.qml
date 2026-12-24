pragma Singleton

// Os mesmos valores para todas as superfícies (D8, D9).
import QtQuick
import Quickshell

Singleton {
    readonly property color fundo: "#1c1b19"
    readonly property color fundoAlto: "#2a2824"
    readonly property color linha: "#3a3833"
    readonly property color texto: "#ece8e1"
    readonly property color textoFraco: "#9e998f"
    readonly property color destaque: "#b4552d"
    readonly property int raio: 4
    readonly property font fonte: Qt.font({ family: "Inter", pixelSize: 13 })
}
