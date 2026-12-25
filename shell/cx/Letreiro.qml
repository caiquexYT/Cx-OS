// Palavra em letras geométricas com cortes, desenhadas aqui (sem fonte de terceiros). Só as letras
// dos dias da semana em português, numa grade de altura 100.
import QtQuick
import QtQuick.Shapes

Shape {
    id: letreiro

    property string palavra
    property real altura: 80
    property color cor: "#2a2b2d"

    // letra: [largura, traços]
    readonly property var letras: ({
        "A": [100, "M0,100 L50,0 L100,100"],
        "Á": [100, "M0,100 L50,0 L100,100 M54,-18 L78,-36"],
        "B": [94, "M0,22 L0,100 L76,100 L94,82 L94,66 L78,50 L20,50 M20,0 L72,0 L88,16 L88,34 L72,50"],
        "C": [96, "M96,10 L86,0 L22,0 L0,22 L0,78 L22,100 L86,100 L96,90"],
        "Ç": [96, "M96,10 L86,0 L22,0 L0,22 L0,78 L22,100 L86,100 L96,90 M50,112 L60,122 L46,134"],
        "D": [100, "M0,24 L0,100 L60,100 L100,60 L100,40 L60,0 L0,0"],
        "E": [86, "M0,0 L86,0 M0,50 L86,50 M0,100 L86,100"],
        "G": [100, "M100,10 L90,0 L22,0 L0,22 L0,78 L22,100 L78,100 L100,78 L100,54 L56,54"],
        "I": [0, "M0,0 L0,100"],
        "M": [104, "M0,100 L0,24 M0,0 L52,54 L104,0 L104,100"],
        "N": [92, "M0,100 L0,24 M0,0 L92,100 L92,0"],
        "O": [100, "M0,24 L0,78 L22,100 L78,100 L100,78 L100,22 L78,0 L22,0 L14,8"],
        "Q": [106, "M0,24 L0,78 L22,100 L78,100 L100,78 L100,22 L78,0 L22,0 L14,8 M66,68 L106,108"],
        "R": [92, "M0,100 L0,24 M0,0 L74,0 L92,18 L92,34 L74,52 L22,52 M54,52 L92,100"],
        "S": [92, "M92,10 L82,0 L18,0 L0,18 L0,32 L18,50 L74,50 L92,68 L92,82 L74,100 L0,100"],
        "T": [92, "M0,0 L92,0 M46,24 L46,100"],
        "U": [96, "M0,0 L0,78 L22,100 L74,100 L96,78 L96,0"],
        "X": [96, "M0,0 L36,38 M60,62 L96,100 M96,0 L0,100"]
    })
    readonly property real vao: 54
    readonly property var desenho: {
        const s = altura / 100;
        let x = 0, caminho = "";
        for (const l of palavra) {
            const letra = letras[l];
            if (!letra)
                continue;
            caminho += letra[1].replace(/(-?\d+),(-?\d+)/g, (m, px, py) => `${((x + Number(px)) * s + espessura / 2).toFixed(1)},${(Number(py) * s + espessura / 2).toFixed(1)}`) + " ";
            x += letra[0] + vao;
        }
        return { caminho: caminho, largura: Math.max(0, x - vao) * s };
    }
    readonly property real espessura: Math.max(2, altura * 0.14)

    implicitWidth: desenho.largura + espessura
    implicitHeight: altura + espessura
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: letreiro.cor
        strokeWidth: letreiro.espessura
        fillColor: "transparent"
        capStyle: ShapePath.FlatCap
        joinStyle: ShapePath.MiterJoin

        PathSvg {
            path: letreiro.desenho.caminho
        }
    }
}
