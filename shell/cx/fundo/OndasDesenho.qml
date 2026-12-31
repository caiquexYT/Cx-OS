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
            readonly property var cores: [efeito.sombra, efeito.meio, efeito.luz]

            canvasSize: Qt.size(960, 540)
            onCoresChanged: requestPaint()
            Component.onCompleted: loadImage(cinza)
            onImageLoaded: requestPaint()
            onPaint: {
                if (!isImageLoaded(cinza))
                    return;
                const c = getContext("2d");
                c.drawImage(cinza, 0, 0, 960, 540);
                const imagem = c.getImageData(0, 0, 960, 540), d = imagem.data;
                const t = []; // cor de cada tom de cinza
                for (let v = 0; v < 256; v++) {
                    const g = v / 255, de = cores[g < 0.5 ? 0 : 1], ate = cores[g < 0.5 ? 1 : 2], q = g < 0.5 ? g * 2 : g * 2 - 1;
                    t.push([(de.r + (ate.r - de.r) * q) * 255, (de.g + (ate.g - de.g) * q) * 255, (de.b + (ate.b - de.b) * q) * 255]);
                }
                for (let i = 0; i < d.length; i += 4) {
                    const cor = t[d[i]];
                    d[i] = cor[0];
                    d[i + 1] = cor[1];
                    d[i + 2] = cor[2];
                }
                c.putImageData(imagem, 0, 0);
            }
        }
    }
}
