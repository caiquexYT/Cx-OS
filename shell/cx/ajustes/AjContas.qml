import QtQuick
import Quickshell
import qs.cx

Pagina {
    id: pagina

    readonly property string eu: Quickshell.env("USER") ?? ""
    readonly property var pessoas: lista.texto ? lista.texto.split("\n").map(l => l.split(":")) : []
    readonly property var admins: grupo.texto.split(":").pop().split(",")

    titulo: qsTr("Contas")

    Comando {
        id: lista

        command: ["sh", "-c", "getent passwd | awk -F: '$3 >= 1000 && $3 < 60000 { print $1 \":\" $5 }'"]
    }

    Comando {
        id: grupo

        command: ["getent", "group", "wheel"]
    }

    Acionar {
        id: acao

        onFeito: {
            lista.repetir();
            grupo.repetir();
        }
    }

    Linha {
        visible: acao.resultado !== "" || acao.running
        nome: acao.running ? qsTr("Aguarde…") : acao.resultado
        alerta: acao.falhou
    }

    Linha {
        nome: qsTr("Seu nome")
        detalhe: qsTr("Usuário: %1").arg(pagina.eu)

        Campo {
            id: meuNome

            implicitWidth: 220
            text: pagina.pessoas.find(p => p[0] === pagina.eu)?.[1]?.split(",")[0] ?? ""
        }

        Acao {
            text: qsTr("Salvar")
            onClicked: acao.rodar(["pkexec", "usermod", "-c", meuNome.text.replace(/[:,\n]/g, " "), pagina.eu])
        }
    }

    Secao {
        text: qsTr("Trocar sua senha")
    }

    Linha {
        nome: qsTr("Nova senha")
        detalhe: qsTr("Pelo menos 6 caracteres.")

        Campo {
            id: senha1

            implicitWidth: 220
            echoMode: TextInput.Password
        }
    }

    Linha {
        nome: qsTr("Repita a nova senha")
        detalhe: senha2.text && senha1.text !== senha2.text ? qsTr("As senhas estão diferentes.") : ""
        alerta: true

        Campo {
            id: senha2

            implicitWidth: 220
            echoMode: TextInput.Password
        }

        Acao {
            enabled: senha1.text.length >= 6 && senha1.text === senha2.text
            text: qsTr("Trocar")
            onClicked: {
                acao.rodar(["pkexec", "chpasswd"], `${pagina.eu}:${senha1.text}\n`);
                senha1.text = "";
                senha2.text = "";
            }
        }
    }

    Secao {
        text: qsTr("Outras pessoas neste computador")
    }

    Repeater {
        model: pagina.pessoas.filter(p => p[0] !== pagina.eu)

        Linha {
            id: pessoa

            required property var modelData

            nome: modelData[1]?.split(",")[0] || modelData[0]
            detalhe: modelData[0]

            Chave {
                text: qsTr("Administrador")
                checked: pagina.admins.includes(pessoa.modelData[0])
                onToggled: acao.rodar(["pkexec", "gpasswd", checked ? "-a" : "-d", pessoa.modelData[0], "wheel"])
            }

            Confirmar {
                rotulo: qsTr("Remover")
                pergunta: qsTr("Apagar a conta %1 e todos os arquivos dela?").arg(pessoa.modelData[0])
                onConfirmado: acao.rodar(["pkexec", "userdel", "-r", pessoa.modelData[0]])
            }
        }
    }

    Linha {
        nome: qsTr("Nova pessoa: nome")

        Campo {
            id: novoNome

            implicitWidth: 220
        }
    }

    Linha {
        nome: qsTr("Nova pessoa: usuário")
        detalhe: qsTr("Letras minúsculas, sem espaços.")

        Campo {
            id: novoUsuario

            implicitWidth: 220
        }
    }

    Linha {
        nome: qsTr("Nova pessoa: senha")

        Campo {
            id: novaSenha

            implicitWidth: 220
            echoMode: TextInput.Password
        }

        Acao {
            enabled: /^[a-z][a-z0-9_-]{0,30}$/.test(novoUsuario.text) && novaSenha.text.length >= 6
            text: qsTr("Criar")
            onClicked: {
                const usuario = novoUsuario.text;
                acao.rodar(["pkexec", "sh", "-c", "useradd -m -c \"$1\" \"$0\" && chpasswd", usuario, novoNome.text.replace(/[:,\n]/g, " ")], `${usuario}:${novaSenha.text}\n`);
                novoUsuario.text = "";
                novoNome.text = "";
                novaSenha.text = "";
            }
        }
    }
}
