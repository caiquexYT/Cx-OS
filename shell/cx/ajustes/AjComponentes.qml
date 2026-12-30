// Componentes de outras pessoas: instalar de um arquivo, ver o que cada um pode, ligar e remover.
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.cx

Pagina {
    id: pagina

    readonly property string programa: "/usr/lib/cxos/componente"
    readonly property string documentos: "$(xdg-user-dir DOCUMENTS 2>/dev/null || echo \"$HOME/Documentos\")"
    property var instalados: []
    property var arquivos: []
    property var proposta: null // o que o pacote escolhido pede, antes de instalar
    property string mensagem: ""

    function ler(texto, senao) {
        try {
            return JSON.parse(texto);
        } catch (e) {
            return senao;
        }
    }

    function quemAssina(c) {
        return c.assinatura === "assinado" ? qsTr("assinado pela chave %1").arg(c.chave.slice(-16)) : qsTr("SEM ASSINATURA");
    }

    function atualizar() {
        listar.repetir();
        procurar.repetir();
    }

    function ligar(id, sim) {
        const outros = Preferencias.componentes.filter(c => c !== id);
        Preferencias.componentes = sim ? outros.concat([id]) : outros;
    }

    titulo: qsTr("Componentes")

    Comando {
        id: listar

        command: [pagina.programa, "listar"]
        onPronto: pagina.instalados = pagina.ler(texto, [])
    }

    Comando {
        id: procurar

        command: ["sh", "-c", `ls -1 "${pagina.documentos}"/*.cxcomponente 2>/dev/null`]
        onPronto: pagina.arquivos = texto ? texto.split("\n") : []
    }

    Comando {
        id: conferir

        property string arquivo

        running: false
        command: [pagina.programa, "conferir", arquivo]
        onPronto: {
            const r = pagina.ler(texto, null);
            pagina.mensagem = !r ? qsTr("Não consegui ler o pacote.") : r.erro ?? "";
            pagina.proposta = r && !r.erro ? Object.assign(r, { arquivo: arquivo }) : null;
        }
    }

    Comando {
        id: agir

        running: false
        onPronto: {
            pagina.mensagem = pagina.ler(texto, {})?.erro ?? "";
            pagina.proposta = null;
            pagina.atualizar();
        }

        function fazer(args) {
            command = args;
            repetir();
        }
    }

    Linha {
        nome: qsTr("Programas pequenos de outras pessoas, que mostram algo na barra")
        detalhe: qsTr("Cada um roda fechado: não vê seus arquivos, a tela nem a internet, a não ser o que estiver na lista dele. No máximo 100 MB de memória e 10% de um núcleo.")
    }

    Secao {
        text: qsTr("Instalados")
    }

    Linha {
        visible: pagina.instalados.length === 0
        nome: qsTr("Nenhum componente instalado.")
    }

    Repeater {
        model: pagina.instalados

        Linha {
            id: instalado

            required property var modelData
            readonly property string parado: Componentes.estado[modelData.id]?.pausado || Componentes.estado[modelData.id]?.erro || ""

            nome: modelData.erro ? modelData.nome : `${modelData.nome} ${modelData.versao}`
            detalhe: modelData.erro ?? [qsTr("%1 · %2 · %3").arg(modelData.autor).arg(modelData.licenca).arg(pagina.quemAssina(modelData)), qsTr("Pode: %1").arg(modelData.permissoes.join("; ")), parado ? qsTr("Parado: %1").arg(parado) : ""].filter(t => t).join("\n")
            alerta: !!modelData.erro || parado !== ""

            Chave {
                Accessible.name: qsTr("Ligar %1").arg(instalado.nome)
                enabled: !instalado.modelData.erro
                checked: Preferencias.componentes.includes(instalado.modelData.id)
                onToggled: pagina.ligar(instalado.modelData.id, checked)
            }

            Confirmar {
                rotulo: qsTr("Remover")
                pergunta: qsTr("Remover? Uma cópia fica guardada.")
                onConfirmado: {
                    pagina.ligar(instalado.modelData.id, false);
                    agir.fazer([pagina.programa, "remover", instalado.modelData.id]);
                }
            }
        }
    }

    Secao {
        text: qsTr("Instalar")
    }

    Linha {
        visible: pagina.mensagem !== ""
        nome: pagina.mensagem
        alerta: true
    }

    Linha {
        visible: pagina.proposta !== null
        nome: pagina.proposta ? qsTr("%1 %2, de %3").arg(pagina.proposta.nome).arg(pagina.proposta.versao).arg(pagina.proposta.autor) : ""
        detalhe: pagina.proposta ? [qsTr("Vai poder: %1").arg(pagina.proposta.permissoes.join("; ")), pagina.quemAssina(pagina.proposta), pagina.proposta.chave_mudou ? qsTr("ATENÇÃO: a chave de quem assina mudou em relação à versão instalada.") : ""].filter(t => t).join("\n") : ""
        alerta: pagina.proposta !== null && (pagina.proposta.assinatura !== "assinado" || pagina.proposta.chave_mudou)

        Confirmar {
            rotulo: qsTr("Instalar")
            pergunta: pagina.proposta?.assinatura === "assinado" ? qsTr("Instalar com essas permissões?") : qsTr("Sem assinatura não dá para saber quem fez. Instalar mesmo assim?")
            onConfirmado: agir.fazer([pagina.programa, "instalar", pagina.proposta.arquivo].concat(pagina.proposta.assinatura === "assinado" ? [] : ["--sem-assinatura"]))
        }

        Acao {
            text: qsTr("Fechar")
            onClicked: pagina.proposta = null
        }
    }

    Repeater {
        model: pagina.arquivos

        Linha {
            id: arquivo

            required property string modelData

            nome: modelData.slice(modelData.lastIndexOf("/") + 1)

            Acao {
                text: qsTr("Ver o que pede")
                onClicked: {
                    conferir.arquivo = arquivo.modelData;
                    conferir.repetir();
                }
            }
        }
    }

    Linha {
        nome: qsTr("Os arquivos .cxcomponente ficam na pasta Documentos")
        detalhe: qsTr("O exemplo é um relógio de outras cidades, para quem quiser ver como um componente é feito.")

        Acao {
            text: qsTr("Procurar de novo")
            onClicked: pagina.atualizar()
        }

        Acao {
            text: qsTr("Pôr o exemplo lá")
            onClicked: agir.fazer(["sh", "-c", `d="${pagina.documentos}"; mkdir -p "$d" && ${pagina.programa} empacotar /usr/share/cxos/exemplos/relogio-mundial "$d/relogio-mundial.cxcomponente"`])
        }
    }
}
