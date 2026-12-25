pragma Singleton

// Os mesmos valores para todas as superfícies (D8, D9), no tema escuro ou claro.
import QtQuick
import Quickshell
import qs.cx

Singleton {
    readonly property bool escuro: Preferencias.escuro
    readonly property color fundo: escuro ? "#242428" : "#f6f7f9"
    readonly property color lateral: escuro ? "#1e1e22" : "#eef0f3"
    readonly property color cartao: escuro ? "#2e2e33" : "#ffffff"
    readonly property color selecao: Qt.alpha(destaque, escuro ? 0.35 : 0.16)
    // Barra e menu deixam ver o fundo desfocado, a não ser que a transparência esteja desligada.
    readonly property color vidro: Preferencias.transparencia ? (escuro ? "#d91e1e22" : "#d9f3f4f7") : (escuro ? "#1e1e22" : "#f3f4f7")
    readonly property color fundoAlto: escuro ? "#34343a" : "#eceef2"
    readonly property color linha: Preferencias.altoContraste ? texto : escuro ? "#44444b" : "#e0e3e8"
    readonly property color texto: escuro ? "#ffffff" : Preferencias.altoContraste ? "#000000" : "#1d1f23"
    readonly property color textoFraco: Preferencias.altoContraste ? texto : escuro ? "#b4b7bf" : "#5d626b"
    readonly property color destaque: Preferencias.destaque
    readonly property color destaqueTexto: escuro ? Qt.lighter(destaque, 1.7) : Qt.darker(destaque, 1.2) // erros e links: 4,5:1 ou mais
    readonly property int raio: 8
    readonly property int duracao: Preferencias.reduzirMovimento ? 0 : 150
    readonly property font fonte: Qt.font({ family: "Inter", pixelSize: 13 })
}
