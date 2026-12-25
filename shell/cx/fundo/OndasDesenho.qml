// As ondas desenhadas pelo shader, nas cores do tema: claro ou escuro, na cor de destaque ou na escolhida.
import QtQuick
import Quickshell
import qs.cx

Item {
    id: desenho

    property real tempo: 0
    readonly property color tinta: Preferencias.corFundo || Preferencias.destaque
    readonly property bool escuro: Preferencias.escuro

    function tingir(base, quanto) {
        return Qt.tint(base, Qt.alpha(tinta, quanto));
    }

    // Desenhado na metade da resolução: as ondas são suaves e o custo cai para um quarto.
    // A camada guarda a imagem, então parado ele não gasta nada.
    layer.enabled: true
    layer.smooth: true
    layer.textureSize: Qt.size(Math.ceil(width / 2), Math.ceil(height / 2))

    ShaderEffect {
        anchors.fill: parent

        property real tempo: desenho.tempo
        property real proporcao: width / Math.max(1, height)
        // No escuro, quase preto (o céu fica perto do fundo do sistema).
        property color sombra: desenho.tingir("#000000", 0.12)
        property color meio: desenho.tingir(desenho.escuro ? "#0c0d10" : "#808080", desenho.escuro ? 0.3 : 0.45)
        property color luz: desenho.tingir(desenho.escuro ? "#25262b" : "#ffffff", desenho.escuro ? 0.4 : 0.12)
        fragmentShader: "file://" + Quickshell.shellPath("cx/fundo/ondas.frag.qsb")
    }
}
