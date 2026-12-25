pragma Singleton

// Os mesmos valores para todas as superfícies (D8, D9), no tema escuro ou claro.
import QtQuick
import Quickshell
import qs.cx

Singleton {
    readonly property bool escuro: Preferencias.escuro
    readonly property color fundo: escuro ? "#1c1b19" : "#f4f1ea"
    readonly property color fundoAlto: escuro ? "#2a2824" : "#e8e4db"
    readonly property color linha: escuro ? "#3a3833" : "#d2ccc0"
    readonly property color texto: escuro ? "#ece8e1" : "#1c1b19"
    readonly property color textoFraco: escuro ? "#9e998f" : "#625d55"
    readonly property color destaque: "#b4552d"
    readonly property color destaqueTexto: escuro ? "#e08a66" : "#9a4323" // erros: 4,5:1 ou mais
    readonly property int raio: 4
    readonly property int duracao: Preferencias.reduzirMovimento ? 0 : 150
    readonly property font fonte: Qt.font({ family: "Inter", pixelSize: 13 })
}
