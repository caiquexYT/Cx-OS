// Estado da gravação de tela: comandos do /usr/lib/cxos/gravar, um de cada vez, e o cronômetro.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.cx

Scope {
    id: gravador

    readonly property string programa: "/usr/lib/cxos/gravar"
    property string estado: "parado" // "parado", "iniciando", "gravando", "pausado" ou "salvando"
    readonly property bool ativo: estado === "gravando" || estado === "pausado"
    property int segundos: 0
    property bool microfone: false // entrando na gravação atual
    property bool temSom: false
    property bool fundoLigado: false // gravação em segundo plano rodando
    property rect regiao: Qt.rect(0, 0, 0, 0) // o que se grava, para o indicador sair da frente
    signal salvo(string arquivo)

    function relogio(s) {
        const dois = n => String(n).padStart(2, "0");
        return s >= 3600 ? `${Math.floor(s / 3600)}:${dois(Math.floor(s / 60) % 60)}:${dois(s % 60)}` : `${dois(Math.floor(s / 60))}:${dois(s % 60)}`;
    }

    function ambiente() {
        return {
            CXOS_FPS: `${Preferencias.gravFps}`,
            CXOS_QUALIDADE: Preferencias.gravQualidade,
            CXOS_ALTURA: `${Preferencias.gravAltura}`,
            CXOS_CODEC: Preferencias.gravCodec,
            CXOS_FORMATO: Preferencias.gravFormato,
            CXOS_SISTEMA: Preferencias.gravSistema ? "1" : "0",
            CXOS_MIC: Preferencias.gravMic ? "1" : "0",
            CXOS_PASTA: Preferencias.gravPasta
        };
    }

    function aviso(titulo, texto) {
        console.warn("gravação:", titulo, texto ?? "");
        Quickshell.execDetached(["notify-send", "-a", "Cx OS", titulo, texto ?? ""]);
    }

    property var fila: []

    function rodar(argumentos, depois) {
        fila = fila.concat([[argumentos, depois]]);
        proximo();
    }

    function proximo() {
        if (comando.running || fila.length === 0)
            return;
        const [argumentos, depois] = fila[0];
        fila = fila.slice(1);
        comando.depois = depois;
        comando.environment = ambiente();
        comando.command = [programa].concat(argumentos);
        comando.running = true;
    }

    function iniciar(alvo) {
        if (estado !== "parado")
            return;
        estado = "iniciando";
        segundos = 0;
        const m = alvo[0] === "-g" ? alvo[1].match(/^(-?\d+),(-?\d+) (\d+)x(\d+)$/) : null;
        regiao = m ? Qt.rect(+m[1], +m[2], +m[3], +m[4]) : Qt.rect(0, 0, 0, 0);
        rodar(["iniciar"].concat(alvo), (codigo, saida, erros) => {
            if (codigo !== 0) {
                gravador.estado = "parado";
                gravador.aviso(qsTr("Não deu para gravar"), erros);
                return;
            }
            gravador.estado = "gravando";
            gravador.temSom = Preferencias.gravSistema || Preferencias.gravMic;
            gravador.microfone = Preferencias.gravMic;
            if (erros)
                gravador.aviso(qsTr("Gravando"), erros);
        });
    }

    function pausarOuContinuar() {
        if (estado === "gravando") {
            estado = "pausado";
            rodar(["pausar"]);
        } else if (estado === "pausado") {
            rodar(["continuar"], (codigo, saida, erros) => {
                if (codigo === 0)
                    gravador.estado = "gravando";
                else
                    gravador.aviso(qsTr("Não deu para continuar"), erros);
            });
        }
    }

    function parar() {
        if (!ativo)
            return;
        estado = "salvando";
        rodar(["parar"], (codigo, saida, erros) => {
            gravador.estado = codigo === 0 ? "parado" : "pausado"; // falhou: parar de novo ou cancelar
            if (codigo !== 0) {
                gravador.aviso(qsTr("Não deu para salvar a gravação"), erros);
                return;
            }
            Quickshell.execDetached({ command: [gravador.programa, "avisar", saida], environment: gravador.ambiente() });
            gravador.salvo(saida);
        });
    }

    function cancelar() {
        if (!ativo)
            return;
        estado = "salvando";
        rodar(["cancelar"], () => gravador.estado = "parado");
    }

    // Super+Alt+M: na gravação em curso liga ou desliga na hora; sem gravação, muda a escolha.
    function alternarMicrofone() {
        if (!ativo && !fundoLigado) {
            Preferencias.gravMic = !Preferencias.gravMic;
            aviso(Preferencias.gravMic ? qsTr("Microfone ligado nas próximas gravações") : qsTr("Microfone desligado nas próximas gravações"));
            return;
        }
        const liga = !microfone;
        rodar(["mic", liga ? "on" : "off"], (codigo, saida, erros) => {
            if (codigo === 0) {
                gravador.microfone = liga;
                gravador.temSom = true;
            } else {
                gravador.aviso(qsTr("Microfone"), erros);
            }
        });
    }

    function volume(qual, pct) {
        rodar(["volume", qual, `${Math.round(pct)}`]);
    }

    // Segundo plano (desligado por padrão): guarda só os últimos momentos.
    function ajustarFundo(monitor) {
        if (Preferencias.fundoLigado)
            rodar(["fundo", "iniciar", `${Preferencias.fundoSegundos}`, "-o", monitor], (codigo, saida, erros) => {
                gravador.fundoLigado = codigo === 0;
                if (codigo !== 0)
                    gravador.aviso(qsTr("Gravação em segundo plano"), erros);
            });
        else
            rodar(["fundo", "parar"], () => gravador.fundoLigado = false);
    }

    function salvarUltimos() {
        if (!fundoLigado) {
            aviso(qsTr("Gravação em segundo plano desligada"), qsTr("Ligue em Super + G para guardar os últimos momentos."));
            return;
        }
        rodar(["fundo", "salvar"], (codigo, saida, erros) => {
            if (codigo !== 0) {
                gravador.aviso(qsTr("Não deu para salvar os últimos momentos"), erros);
                return;
            }
            Quickshell.execDetached({ command: [gravador.programa, "avisar", saida], environment: gravador.ambiente() });
        });
    }

    Process {
        id: comando

        property var depois

        stdout: StdioCollector {
            id: saida
        }
        stderr: StdioCollector {
            id: erros
        }
        onExited: codigo => {
            const d = depois;
            depois = null;
            d?.(codigo, saida.text.trim(), erros.text.trim());
            Qt.callLater(gravador.proximo);
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: gravador.estado === "gravando"
        onTriggered: {
            gravador.segundos++;
            if (gravador.segundos % 3 === 0 && !conferir.running)
                conferir.running = true;
        }
    }

    // O gravador pode cair (disco cheio, monitor removido): salva o que ficou em vez de fingir que grava.
    Process {
        id: conferir

        command: [gravador.programa, "estado"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.startsWith("falhou") && gravador.estado === "gravando") {
                    gravador.aviso(qsTr("A gravação parou sozinha"), qsTr("Salvando o que foi gravado."));
                    gravador.parar();
                }
            }
        }
    }

    // Se a interface reabriu no meio de uma gravação, ela volta a controlar a mesma.
    Process {
        running: true
        command: [gravador.programa, "estado"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [s, t] = text.trim().split(" ");
                if (s === "gravando" || s === "pausado" || s === "falhou") {
                    gravador.estado = s === "falhou" ? "pausado" : s;
                    gravador.segundos = +t || 0;
                    if (s === "falhou")
                        gravador.parar();
                }
            }
        }
    }
}
