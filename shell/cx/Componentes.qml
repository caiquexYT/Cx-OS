pragma Singleton

// Componentes de outras pessoas (camada 3): um programa isolado por componente ligado. A interface só
// recebe a lista de peças que ele pede e desenha; nenhum código dele roda aqui dentro.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.cx

Singleton {
    id: root

    property var estado: ({}) // id → { vista, nome, pausado, erro }

    function guardar(id, novo) {
        estado = Object.assign({}, estado, { [id]: Object.assign({}, estado[id], novo) });
    }

    function processo(id) {
        return processos.instances.find(p => p.modelData === id) ?? null;
    }

    function clicar(id, botao) {
        processo(id)?.write(JSON.stringify({ evento: "clique", id: botao }) + "\n");
    }

    function religar(id) {
        const p = processo(id);
        if (!p)
            return;
        p.running = false;
        guardar(id, { pausado: "", erro: "", vista: [] });
        p.running = true;
    }

    // Para conferir de fora (testes e diagnóstico).
    IpcHandler {
        function estado(): string {
            return JSON.stringify(root.estado);
        }

        function clicar(id: string, botao: string): void {
            root.clicar(id, botao);
        }

        target: "componentes"
    }

    // No modo seguro nenhum componente roda.
    Variants {
        id: processos

        model: Preferencias.pronto && !Preferencias.seguro ? Preferencias.componentes : []

        Process {
            id: componente

            required property string modelData

            command: ["/usr/lib/cxos/componente", "rodar", modelData]
            running: true
            stdinEnabled: true
            stdout: SplitParser {
                onRead: linha => {
                    let m;
                    try {
                        m = JSON.parse(linha);
                    } catch (e) {
                        return;
                    }
                    if (m.vista)
                        root.guardar(componente.modelData, { vista: m.vista, pausado: "", erro: "" });
                    else if (m.erro)
                        root.guardar(componente.modelData, { erro: m.erro, nome: m.nome ?? componente.modelData, vista: [] });
                    else if (m.pausado) {
                        root.guardar(componente.modelData, { pausado: m.pausado, nome: m.nome, vista: [] });
                        aviso.command = ["notify-send", "-a", "Cx OS", "-t", "30000", "-A", qsTr("sim=Ligar de novo"), qsTr("Pausei o componente %1").arg(m.nome), m.pausado];
                        aviso.running = false;
                        aviso.running = true;
                    }
                }
            }

            property Process aviso: Process {
                stdout: StdioCollector {
                    onStreamFinished: if (text.trim() === "sim") root.religar(componente.modelData)
                }
            }
        }
    }
}
