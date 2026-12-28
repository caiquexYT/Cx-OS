// Grade de um mês, com hoje marcado: usada na central (Super+N) e no widget da área de trabalho.
import QtQuick
import QtQuick.Layouts
import qs.cx

GridLayout {
    id: grade

    required property int ano
    required property int mes
    required property var hoje
    readonly property int primeiro: new Date(ano, mes, 1).getDay()
    readonly property int dias: new Date(ano, mes + 1, 0).getDate()

    columns: 7
    columnSpacing: 0
    rowSpacing: 0

    Repeater {
        model: ["D", "S", "T", "Q", "Q", "S", "S"]

        Text {
            required property string modelData

            Layout.fillWidth: true
            Layout.preferredWidth: 1
            horizontalAlignment: Text.AlignHCenter
            text: modelData
            color: Tema.textoFraco
            font: Tema.fonte
        }
    }

    Repeater {
        model: grade.primeiro + grade.dias

        Item {
            id: celula

            required property int index
            readonly property int dia: index - grade.primeiro + 1
            readonly property bool ehHoje: dia === grade.hoje.getDate() && grade.mes === grade.hoje.getMonth() && grade.ano === grade.hoje.getFullYear()

            Layout.fillWidth: true
            Layout.preferredWidth: 1
            implicitHeight: 28

            Rectangle {
                anchors.centerIn: parent
                visible: celula.ehHoje
                width: 26
                height: 26
                radius: 13
                color: Tema.destaque
            }

            Text {
                anchors.centerIn: parent
                visible: celula.dia > 0
                text: celula.dia
                color: celula.ehHoje ? Tema.destaqueContraste : Tema.texto
                font: Tema.fonte
            }
        }
    }
}
