// Ponto vermelho, cronômetro e botões da gravação de tela do Cx OS: na pílula flutuante e no notch.
import QtQuick
import qs.cx

Row {
    id: controles

    required property var gravador
    property bool compacto: false // no notch em repouso: só o tempo e parar
    property color cor: Tema.texto
    property color fraco: Tema.textoFraco
    property color perigo: Tema.perigo
    property color realce: Tema.cartao
    property color foco: Tema.foco

    spacing: 6

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 10
        height: 10
        radius: 5
        color: controles.gravador.estado === "pausado" ? controles.fraco : controles.perigo
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: controles.gravador.estado === "salvando" ? qsTr("Salvando…") : controles.gravador.estado === "iniciando" ? qsTr("Começando…") : controles.gravador.relogio(controles.gravador.segundos)
        color: controles.cor
        font.family: Tema.fonte.family
        font.pixelSize: 14
        font.features: ({ "tnum": 1 })
        Accessible.role: Accessible.StaticText
        Accessible.name: qsTr("Gravando há %1").arg(text)
    }

    Botao {
        visible: controles.gravador.ativo && !controles.compacto
        cor: controles.cor
        realce: controles.realce
        foco: controles.foco
        simbolo: controles.gravador.estado === "pausado" ? "play_arrow" : "pause"
        nome: controles.gravador.estado === "pausado" ? qsTr("Continuar") : qsTr("Pausar")
        onClicado: controles.gravador.pausarOuContinuar()
    }

    Botao {
        visible: controles.gravador.ativo
        implicitHeight: controles.compacto ? 24 : 36
        cor: controles.cor
        realce: controles.realce
        foco: controles.foco
        simbolo: "stop"
        rotulo: controles.compacto ? "" : qsTr("Parar")
        nome: qsTr("Parar")
        onClicado: controles.gravador.parar()
    }

    Botao {
        visible: controles.gravador.ativo && controles.gravador.temSom && !controles.compacto
        cor: controles.cor
        realce: controles.realce
        foco: controles.foco
        simbolo: controles.gravador.microfone ? "mic" : "mic_off"
        nome: controles.gravador.microfone ? qsTr("Desligar o microfone") : qsTr("Ligar o microfone")
        onClicado: controles.gravador.alternarMicrofone()
    }

    Botao {
        visible: controles.gravador.ativo && !controles.compacto
        cor: controles.cor
        realce: controles.realce
        foco: controles.foco
        simbolo: "delete"
        nome: qsTr("Cancelar e apagar")
        onClicado: controles.gravador.cancelar()
    }
}
