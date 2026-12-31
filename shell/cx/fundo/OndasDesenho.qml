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
    readonly property bool semPlaca: GraphicsInfo.api === GraphicsInfo.Software

    layer.enabled: !semPlaca
    layer.smooth: true
    layer.textureSize: Qt.size(Math.ceil(width / 2), Math.ceil(height / 2))

    ShaderEffect {
        id: efeito

        anchors.fill: parent
        visible: !desenho.semPlaca

        property real tempo: desenho.tempo
        property real proporcao: width / Math.max(1, height)
        // No escuro, quase preto (o céu fica perto do fundo do sistema).
        property color sombra: desenho.tingir("#000000", 0.12)
        property color meio: desenho.tingir(desenho.escuro ? "#0c0d10" : "#808080", desenho.escuro ? 0.3 : 0.45)
        property color luz: desenho.tingir(desenho.escuro ? "#25262b" : "#ffffff", desenho.escuro ? 0.4 : 0.12)
        fragmentShader: "file://" + Quickshell.shellPath("cx/fundo/ondas.frag.qsb")
    }

    // Desenhando pelo processador não há shader: a imagem parada das ondas (em cinza) recebe as mesmas cores.
    Loader {
        anchors.fill: parent
        active: desenho.semPlaca
        sourceComponent: Canvas {
            id: parada

            readonly property string cinza: Quickshell.shellPath("assets/ondas.webp")
            readonly property var cores: [efeito.sombra, efeito.luz]

            onCoresChanged: requestPaint()
            Component.onCompleted: loadImage(cinza)
            onImageLoaded: requestPaint()
            // cor = sombra + cinza * (luz - sombra), só com modos de mistura (putImageData não pinta aqui).
            onPaint: {
                if (!isImageLoaded(cinza))
                    return;
                const c = getContext("2d"), s = cores[0], l = cores[1];
                c.globalCompositeOperation = "source-over";
                c.drawImage(cinza, 0, 0, width, height);
                c.globalCompositeOperation = "qt-multiply";
                c.fillStyle = Qt.rgba(l.r - s.r, l.g - s.g, l.b - s.b, 1);
                c.fillRect(0, 0, width, height);
                c.globalCompositeOperation = "lighter";
                c.fillStyle = s;
                c.fillRect(0, 0, width, height);
            }
        }
    }
}
