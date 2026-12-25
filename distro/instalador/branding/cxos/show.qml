// Mostrado enquanto instala.
import QtQuick 2.0
import calamares.slideshow 1.0

Presentation {
    id: apresentacao

    Slide {
        Text {
            anchors.centerIn: parent
            width: parent.width * 0.8
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            font.pixelSize: 18
            text: "Instalando o Cx OS.\nNão desligue o computador."
        }
    }
}
