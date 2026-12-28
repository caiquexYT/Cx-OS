// Calendário na área de trabalho: o mês atual.
import QtQuick
import Quickshell
import qs.cx

Widget {
    id: cartao

    titulo: Qt.locale("pt_BR").toString(relogio.date, "MMMM 'de' yyyy")
    posX: Preferencias.calendarioX
    posY: Preferencias.calendarioY
    onSolto: (x, y) => {
        Preferencias.calendarioX = x;
        Preferencias.calendarioY = y;
    }

    SystemClock {
        id: relogio

        precision: SystemClock.Hours
    }

    Calendario {
        width: parent.width
        hoje: relogio.date
        ano: relogio.date.getFullYear()
        mes: relogio.date.getMonth()
    }
}
