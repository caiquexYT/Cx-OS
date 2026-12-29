import QtQuick
import QtQuick.Controls.Basic
import Quickshell.Services.UPower
import qs.cx

Pagina {
    id: pagina

    readonly property var bateria: UPower.displayDevice
    readonly property var minutos: [1, 2, 5, 10, 15, 30, 60, 0]

    function rotulo(m) {
        return m ? qsTr("%1 min").arg(m) : qsTr("Nunca");
    }

    titulo: qsTr("Energia")

    Comando {
        id: limite

        command: ["sh", "-c", "cat /sys/class/power_supply/BAT*/charge_control_end_threshold 2>/dev/null | head -1"]
    }

    Comando {
        id: hibernacao

        command: ["/usr/lib/cxos/hibernar", "estado"]
    }

    Acionar {
        id: hibernar

        onFeito: hibernacao.repetir()
    }

    Acionar {
        id: gravarLimite

        onFeito: limite.repetir()
    }

    Linha {
        visible: pagina.bateria?.isLaptopBattery ?? false
        nome: qsTr("Bateria")
        detalhe: `${Math.round((pagina.bateria?.percentage ?? 0) * 100)}%`
    }

    // Só aparece em computadores que aceitam limite de carga (vários ThinkPad, Dell, Framework).
    Liga {
        visible: limite.texto !== ""
        nome: qsTr("Parar de carregar em 80%")
        detalhe: qsTr("A bateria dura mais anos. Desligue antes de uma viagem, para carregar até 100%.")
        ligado: Number(limite.texto) <= 80
        onMudou: v => gravarLimite.rodar(["pkexec", "/usr/lib/cxos/bateria", v ? "80" : "100"])
    }

    // Só em notebook com o disco em btrfs; desligado até a pessoa pedir.
    Liga {
        visible: hibernacao.texto === "ligado" || hibernacao.texto === "desligado"
        nome: qsTr("Hibernar quando a bateria estiver no fim")
        detalhe: hibernar.running ? qsTr("Preparando… pode demorar um minuto.") : hibernar.falhou ? qsTr("Não deu certo. Confira o espaço livre no disco.") : qsTr("Em teste, ainda não conferido num notebook. Usa de 4 a 16 GB do disco e vale depois de reiniciar.")
        ligado: hibernacao.texto === "ligado"
        onMudou: v => hibernar.rodar(["pkexec", "/usr/lib/cxos/hibernar", v ? "ligar" : "desligar"])
    }

    Linha {
        nome: qsTr("Modo de energia")

        Escolha {
            readonly property var modos: PowerProfiles.hasPerformanceProfile ? [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance] : [PowerProfile.PowerSaver, PowerProfile.Balanced]

            implicitWidth: 220
            model: [qsTr("Economia de energia"), qsTr("Equilibrado"), qsTr("Desempenho")].slice(0, modos.length)
            atual: modos.indexOf(PowerProfiles.profile)
            onActivated: i => PowerProfiles.profile = modos[i]
        }
    }

    Opcao {
        nome: qsTr("Economia automática na bateria")
        detalhe: qsTr("Abaixo desse nível, liga o modo de economia; volta sozinho na tomada.")
        valores: [10, 20, 30, 40, 0]
        nomes: valores.map(v => v ? qsTr("Abaixo de %1%").arg(v) : qsTr("Nunca"))
        valor: Preferencias.economiaNivel
        onEscolhido: v => Preferencias.economiaNivel = v
    }

    Linha {
        nome: qsTr("Bloquear a tela depois de")

        Escolha {
            implicitWidth: 220
            model: pagina.minutos.map(pagina.rotulo)
            atual: pagina.minutos.indexOf(Preferencias.bloquearMin)
            onActivated: i => {
                Preferencias.bloquearMin = pagina.minutos[i];
                Preferencias.aplicarEnergia();
            }
        }
    }

    Opcao {
        nome: qsTr("Suspender o computador depois de")
        valores: [15, 30, 60, 120, 0]
        nomes: valores.map(pagina.rotulo)
        valor: Preferencias.suspenderMin
        onEscolhido: v => {
            Preferencias.suspenderMin = v;
            Preferencias.aplicarEnergia();
        }
    }

    Linha {
        nome: qsTr("Desligar a tela depois de")

        Escolha {
            implicitWidth: 220
            model: pagina.minutos.map(pagina.rotulo)
            atual: pagina.minutos.indexOf(Preferencias.telaMin)
            onActivated: i => {
                Preferencias.telaMin = pagina.minutos[i];
                Preferencias.aplicarEnergia();
            }
        }
    }
}
