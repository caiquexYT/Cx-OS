// Uma ação que pode pedir senha: mostra o resultado em palavras simples.
import QtQuick
import Quickshell.Io

Process {
    id: acao

    property string entrada // texto enviado ao comando (senhas vão por aqui, nunca na linha de comando)
    property string resultado
    property bool falhou: false

    signal feito

    function rodar(comando, texto) {
        if (running)
            return;
        command = comando;
        entrada = texto ?? "";
        resultado = "";
        stdinEnabled = entrada !== "";
        running = true;
    }

    onStarted: {
        if (entrada !== "") {
            write(entrada);
            stdinEnabled = false;
            entrada = "";
        }
    }
    onExited: codigo => {
        falhou = codigo !== 0;
        resultado = codigo === 0 ? qsTr("Feito.") : codigo === 126 || codigo === 127 ? qsTr("Cancelado.") : qsTr("Não deu certo.");
        feito();
    }
}
