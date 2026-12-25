// O símbolo Órbita: branco no tema escuro, preto no claro.
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.cx

Image {
    property int tamanho: 26
    property bool grande: tamanho > 32 // de 48 px para cima, o anel mais fino

    width: tamanho
    height: tamanho
    Layout.preferredWidth: tamanho
    Layout.preferredHeight: tamanho
    sourceSize: Qt.size(tamanho * 2, tamanho * 2)
    source: Quickshell.shellPath(`assets/marca/simbolo-${grande ? "" : "pequeno-"}${Tema.escuro ? "branco" : "preto"}.svg`)
}
