// Tema num arquivo só (.cxtema): exportar o visual, ver o que um tema traz antes de aplicar, aplicar.
// Um tema é só dado: nada dele é executado, e "Desfazer" volta o que estava.
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.cx
import "../Regras.js" as Regras

ColumnLayout {
    id: temas

    readonly property string programa: "/usr/lib/cxos/tema"
    readonly property string documentos: "$(xdg-user-dir DOCUMENTS 2>/dev/null || echo \"$HOME/Documentos\")"
    property var arquivos: []
    property var proposta: null // { arquivo, fundo, ficha, aparencia, arquivoTema, avisos }
    property string mensagem: ""

    function exportar() {
        const aparencia = {};
        for (const c of Regras.TEMA_CHAVES)
            aparencia[c] = Preferencias[c];
        const nome = campoNome.text.trim() || qsTr("Meu tema");
        const dados = Object.assign({ cxtema: 1, nome: nome, autor: campoAutor.text.trim() || qsTr("Anônimo"), versao: "1.0", licenca: campoLicenca.text.trim() || "CC0-1.0", aparencia: aparencia }, Preferencias.temaUsuario);
        const arquivo = nome.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-z0-9]+/g, "-") || "tema";
        // O nome do arquivo de fundo não vai no tema, só a imagem.
        agir.fazer(["sh", "-c", `d="${documentos}"; mkdir -p "$d" && printf '%s' "$1" | ${programa} criar "$d/$2.cxtema" "$3"`, "sh", JSON.stringify(dados, null, 2), arquivo, Preferencias.papel], qsTr("Salvo em Documentos/%1.cxtema.").arg(arquivo));
    }

    function mostrar(texto, arquivo) {
        let r;
        try {
            r = JSON.parse(texto);
        } catch (e) {
            r = { erro: qsTr("Não consegui ler o tema.") };
        }
        if (r.erro) {
            mensagem = r.erro;
            proposta = null;
            return;
        }
        const tema = Preferencias.analisarTema(r.tema);
        mensagem = tema.erro ? qsTr("Este tema não pode ser aplicado. %1").arg(tema.erro) : "";
        proposta = tema.erro ? null : { arquivo: arquivo, fundo: r.fundo, ficha: tema.ficha, aparencia: tema.aparencia, arquivoTema: tema.arquivo, avisos: tema.avisos };
    }

    function aplicar(papel) {
        const valores = Object.assign({}, proposta.aparencia);
        if (papel)
            valores.papel = papel;
        Preferencias.aplicarTemaDeArquivo(valores, proposta.arquivoTema, proposta.ficha.nome);
        mensagem = qsTr("Tema %1 aplicado. Dá para voltar com Desfazer.").arg(proposta.ficha.nome);
        proposta = null;
    }

    Layout.fillWidth: true
    spacing: 0

    Comando {
        id: procurar

        command: ["sh", "-c", `ls -1 "${temas.documentos}"/*.cxtema 2>/dev/null`]
        onPronto: temas.arquivos = texto ? texto.split("\n") : []
    }

    Comando {
        id: ler

        property string arquivo

        running: false
        command: [temas.programa, "ler", arquivo]
        onPronto: temas.mostrar(texto, arquivo)
    }

    Comando {
        id: agir

        property string depois

        running: false
        onPronto: {
            temas.mensagem = depois;
            procurar.repetir();
        }

        function fazer(args, mensagem) {
            depois = mensagem;
            command = args;
            repetir();
        }
    }

    // Guarda a imagem do tema e só então aplica tudo de uma vez.
    Comando {
        id: imagem

        running: false
        command: [temas.programa, "fundo", temas.proposta?.arquivo ?? ""]
        onPronto: temas.aplicar(texto)
    }

    Secao {
        text: qsTr("Tema num arquivo")
    }

    Linha {
        visible: temas.mensagem !== ""
        nome: temas.mensagem
    }

    Linha {
        nome: qsTr("Exportar o seu visual")
        detalhe: qsTr("Nome, autor e licença vão dentro do arquivo, com as cores e o papel de parede. Notas, mensagem do bloqueio e privacidade não vão.")

        Acao {
            text: qsTr("Exportar")
            onClicked: temas.exportar()
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Campo {
            id: campoNome

            Layout.fillWidth: true
            placeholderText: qsTr("Nome do tema")
            maximumLength: 60
        }

        Campo {
            id: campoAutor

            Layout.fillWidth: true
            placeholderText: qsTr("Autor")
            maximumLength: 80
        }

        Campo {
            id: campoLicenca

            Layout.preferredWidth: 130
            placeholderText: qsTr("Licença (CC0-1.0)")
            maximumLength: 40
        }
    }

    Linha {
        visible: temas.proposta !== null
        nome: temas.proposta ? qsTr("%1 %2, de %3").arg(temas.proposta.ficha.nome).arg(temas.proposta.ficha.versao).arg(temas.proposta.ficha.autor) : ""
        detalhe: temas.proposta ? [qsTr("Licença: %1").arg(temas.proposta.ficha.licenca), qsTr("Muda %1 ajustes de aparência%2.").arg(Object.keys(temas.proposta.aparencia).length).arg(temas.proposta.fundo ? qsTr(" e o papel de parede") : "")].concat(temas.proposta.avisos).join("\n") : ""

        // Prévia: as cores que o tema traz.
        Repeater {
            model: temas.proposta ? [temas.proposta.aparencia.destaque, temas.proposta.aparencia.corFundo].filter(c => c) : []

            Rectangle {
                required property string modelData

                implicitWidth: 24
                implicitHeight: 24
                radius: 12
                color: modelData
                border.color: Tema.linhaForte
            }
        }

        Confirmar {
            rotulo: qsTr("Aplicar")
            pergunta: qsTr("Aplicar este tema?")
            onConfirmado: temas.proposta.fundo ? imagem.repetir() : temas.aplicar("")
        }

        Acao {
            text: qsTr("Fechar")
            onClicked: temas.proposta = null
        }
    }

    Repeater {
        model: temas.arquivos

        Linha {
            id: arquivo

            required property string modelData

            nome: modelData.slice(modelData.lastIndexOf("/") + 1)

            Acao {
                text: qsTr("Ver")
                onClicked: {
                    ler.arquivo = arquivo.modelData;
                    ler.repetir();
                }
            }
        }
    }
}
