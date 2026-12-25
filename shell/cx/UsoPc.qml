// Uso do computador: processador e memória, lidos do /proc a cada 2 segundos.
import QtQuick
import Quickshell.Io
import qs.cx

Widget {
    id: uso

    property real processador: 0
    property real memoria: 0
    property string memoriaTexto
    property var antes: null // [tempo total, tempo parado]

    titulo: qsTr("Uso do computador")
    posX: Preferencias.usoX
    posY: Preferencias.usoY
    onSolto: (x, y) => {
        Preferencias.usoX = x;
        Preferencias.usoY = y;
    }

    component Medidor: Column {
        id: medidor

        property string rotulo
        property string detalhe
        property real valor

        width: parent.width
        spacing: 4

        Text {
            text: `${medidor.rotulo}  ${Math.round(medidor.valor * 100)}%${medidor.detalhe}`
            color: Tema.texto
            font: Tema.fonte
        }

        Rectangle {
            width: parent.width
            height: 6
            radius: 3
            color: Tema.linha

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, medidor.valor))
                height: parent.height
                radius: 3
                color: Tema.destaque
            }
        }
    }

    Column {
        width: parent.width
        spacing: 12

        Medidor {
            rotulo: qsTr("Processador")
            valor: uso.processador
        }

        Medidor {
            rotulo: qsTr("Memória")
            valor: uso.memoria
            detalhe: uso.memoriaTexto
        }
    }

    FileView {
        id: estado

        path: "/proc/stat"
        printErrors: false
        onLoaded: {
            const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = v.reduce((a, b) => a + b, 0), parado = v[3] + v[4];
            if (uso.antes && total > uso.antes[0])
                uso.processador = 1 - (parado - uso.antes[1]) / (total - uso.antes[0]);
            uso.antes = [total, parado];
        }
    }

    FileView {
        id: meminfo

        path: "/proc/meminfo"
        printErrors: false
        onLoaded: {
            const t = text();
            const n = c => Number(t.match(new RegExp(c + ":\\s+(\\d+)"))?.[1] ?? 0);
            const total = n("MemTotal"), usada = total - n("MemAvailable");
            if (!total)
                return;
            uso.memoria = usada / total;
            uso.memoriaTexto = ` (${(usada / 1048576).toFixed(1)} de ${(total / 1048576).toFixed(1)} GB)`.replace(/\./g, ",");
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            estado.reload();
            meminfo.reload();
        }
    }
}
