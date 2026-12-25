// Linha com uma chave de liga e desliga.
import QtQuick
import qs.cx

Linha {
    id: liga

    property bool ligado: false

    signal mudou(bool ligado)

    Chave {
        checked: liga.ligado
        onToggled: liga.mudou(checked)
    }
}
