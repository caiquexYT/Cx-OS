// Modificado para o Cx OS em 2026-12-24 (base: Caelestia shell v2.6.0, GPL-3.0-only).
import QtQuick
import QtQuick.Shapes
import qs.services

// Marca do Cx OS: um "C" aberto e um "X", em traços retos. Desenho próprio.
Item {
    id: root

    readonly property real designWidth: 104
    readonly property real designHeight: 64

    property color topColour: Colours.palette.m3primary
    property color bottomColour: Colours.palette.m3onSurface

    implicitWidth: designWidth
    implicitHeight: designHeight

    Shape {
        anchors.centerIn: parent
        width: root.designWidth
        height: root.designHeight
        scale: Math.min(root.width / width, root.height / height)
        transformOrigin: Item.Center
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: root.bottomColour
            strokeWidth: 10
            capStyle: ShapePath.FlatCap

            PathSvg {
                path: "M 52 14.8 A 26 26 0 1 0 52 49.2"
            }
        }

        ShapePath {
            fillColor: "transparent"
            strokeColor: root.topColour
            strokeWidth: 10
            capStyle: ShapePath.FlatCap

            PathSvg {
                path: "M 66 10 L 98 54 M 98 10 L 66 54"
            }
        }
    }
}
