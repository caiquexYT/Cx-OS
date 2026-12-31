// Mostrado enquanto instala.
import QtQuick 2.0
import calamares.slideshow 1.0

Presentation {
    id: apresentacao

    // Sem isto a área de instalação fica branca no meio do instalador preto.
    Rectangle { anchors.fill: parent; color: "#0b0c0f" }

    Slide {
        Text {
            anchors.centerIn: parent
            width: parent.width * 0.8
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            font.pixelSize: 18
            color: "#f2f3f5"
            text: ({ pt: "Instalando o Cx OS.\nNão desligue o computador.", es: "Instalando Cx OS.\nNo apagues el equipo." })[Qt.locale().name.slice(0, 2)]
                || "Installing Cx OS.\nDon't turn off the computer."
        }
    }
}
