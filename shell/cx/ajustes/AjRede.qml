import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Networking
import qs.cx

Pagina {
    id: pagina

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var cabos: Networking.devices.values.filter(d => d.type === DeviceType.Wired)
    readonly property var redes: wifi ? wifi.networks.values.slice().sort((a, b) => b.connected - a.connected || b.known - a.known || b.signalStrength - a.signalStrength) : []

    titulo: qsTr("Rede")

    // A conexão em uso, para o DNS e o IP.
    readonly property string ativa: "c=$(nmcli -g UUID,TYPE connection show --active | awk -F: '$2 !~ /loopback/ { print $1; exit }'); [ -n \"$c\" ] || exit 1; "

    // Procura redes só enquanto a página está aberta.
    Binding {
        target: pagina.wifi
        property: "scannerEnabled"
        value: true
        when: pagina.wifi !== null
    }

    Repeater {
        model: pagina.cabos

        Linha {
            required property var modelData

            nome: qsTr("Cabo de rede")
            detalhe: modelData.connected ? qsTr("Conectado") : qsTr("Desconectado")
        }
    }

    Linha {
        nome: qsTr("Wi-Fi")
        detalhe: pagina.wifi ? "" : qsTr("Nenhuma placa de Wi-Fi encontrada")

        Chave {
            visible: pagina.wifi !== null
            checked: Networking.wifiEnabled
            onToggled: Networking.wifiEnabled = checked
        }
    }

    // M-18: a lista leva alguns segundos; sem isto a página parece vazia.
    Linha {
        visible: pagina.wifi !== null && Networking.wifiEnabled && pagina.redes.length === 0
        nome: qsTr("Procurando redes…")
    }

    Repeater {
        model: pagina.redes

        Linha {
            id: rede

            required property var modelData
            property bool pedindo: false
            property string falha

            nome: modelData.name
            alerta: falha !== ""
            detalhe: falha || (modelData.connected ? qsTr("Conectada") : modelData.stateChanging ? qsTr("Conectando…") : (modelData.security === WifiSecurityType.Open ? qsTr("Aberta") : qsTr("Com senha")) + " · " + qsTr("sinal") + " " + Math.round(modelData.signalStrength * 100) + "%")

            Connections {
                target: rede.modelData

                function onConnectionFailed(motivo) {
                    rede.falha = qsTr("Não foi possível conectar. Confira a senha.");
                    rede.pedindo = true;
                }
            }

            Campo {
                id: senha

                visible: rede.pedindo
                implicitWidth: 200
                echoMode: TextInput.Password
                placeholderText: qsTr("Senha da rede")
                onVisibleChanged: {
                    if (visible)
                        forceActiveFocus();
                }
                onAccepted: {
                    rede.falha = "";
                    rede.pedindo = false;
                    rede.modelData.connectWithPsk(text);
                }
            }

            Acao {
                text: rede.modelData.connected ? qsTr("Desconectar") : qsTr("Conectar")
                onClicked: {
                    const n = rede.modelData;
                    if (n.connected)
                        n.disconnect();
                    else if (rede.pedindo)
                        senha.accepted();
                    else if (n.known || n.security === WifiSecurityType.Open)
                        n.connect();
                    else
                        rede.pedindo = true;
                }
            }

            Acao {
                visible: rede.modelData.known
                text: qsTr("Esquecer")
                onClicked: rede.modelData.forget()
            }
        }
    }

    Secao {
        text: qsTr("Mais opções")
    }

    Comando {
        id: radios

        command: ["nmcli", "-t", "-f", "WIFI-HW,WIFI", "radio"]
    }

    Comando {
        id: vpns

        command: ["sh", "-c", "nmcli -t -f NAME,TYPE,ACTIVE connection show | awk -F: '$2 == \"vpn\" || $2 == \"wireguard\" { print $1 \"\\t\" $3 }'"]
    }

    Comando {
        id: proxy

        command: ["gsettings", "get", "org.gnome.system.proxy", "mode"]
    }

    Acionar {
        id: rede2

        onFeito: {
            radios.repetir();
            vpns.repetir();
        }
    }

    Linha {
        visible: rede2.resultado !== "" || rede2.running
        nome: rede2.running ? qsTr("Aguarde…") : rede2.resultado
        alerta: rede2.falhou
    }

    Liga {
        nome: qsTr("Modo avião")
        detalhe: qsTr("Desliga o Wi-Fi e a rede móvel.")
        ligado: radios.texto.endsWith(":disabled")
        onMudou: v => rede2.rodar(["nmcli", "radio", "all", v ? "off" : "on"])
    }

    Opcao {
        nome: qsTr("Servidor de nomes (DNS)")
        detalhe: qsTr("Vale para a conexão em uso.")
        valores: ["", "1.1.1.1 1.0.0.1", "8.8.8.8 8.8.4.4", "9.9.9.9 149.112.112.112"]
        nomes: [qsTr("Automático"), "Cloudflare", "Google", "Quad9"]
        valor: undefined
        onEscolhido: v => rede2.rodar(["sh", "-c", "c=$(nmcli -g UUID,TYPE connection show --active | awk -F: '$2 !~ /loopback/ { print $1; exit }'); [ -n \"$c\" ] && nmcli connection modify \"$c\" ipv4.ignore-auto-dns \"$([ -n \"$0\" ] && echo yes || echo no)\" ipv4.dns \"$0\" && nmcli connection up \"$c\"", v])
    }

    Linha {
        nome: qsTr("Endereço IP")
        detalhe: qsTr("Automático serve para quase todos. Manual: endereço/máscara e roteador.")

        Campo {
            id: ip

            implicitWidth: 170
            placeholderText: "192.168.0.50/24"
        }

        Campo {
            id: roteador

            implicitWidth: 140
            placeholderText: "192.168.0.1"
        }

        Acao {
            enabled: /^(\d{1,3}\.){3}\d{1,3}\/\d{1,2}$/.test(ip.text) && /^(\d{1,3}\.){3}\d{1,3}$/.test(roteador.text)
            text: qsTr("Usar")
            onClicked: rede2.rodar(["sh", "-c", pagina.ativa + "d=$(nmcli -g ipv4.dns connection show \"$c\"); [ -n \"$d\" ] || d=$(nmcli -g IP4.DNS connection show \"$c\" | sed 's/ *| */,/g'); nmcli connection modify \"$c\" ipv4.method manual ipv4.addresses \"$0\" ipv4.gateway \"$1\" ipv4.dns \"${d:-$1}\" && nmcli connection up \"$c\"", ip.text, roteador.text])
        }

        Acao {
            text: qsTr("Automático")
            onClicked: rede2.rodar(["sh", "-c", pagina.ativa + "[ \"$(nmcli -g ipv4.ignore-auto-dns connection show \"$c\")\" = yes ] || nmcli connection modify \"$c\" ipv4.dns ''; nmcli connection modify \"$c\" ipv4.method auto ipv4.addresses '' ipv4.gateway '' && nmcli connection up \"$c\""])
        }
    }

    Linha {
        nome: qsTr("Importar VPN")
        detalhe: qsTr("Arquivo .ovpn (OpenVPN) ou .conf (WireGuard) que a empresa ou o serviço mandou.")

        Acao {
            text: qsTr("Escolher arquivo…")
            onClicked: rede2.rodar(["sh", "-c", "f=$(zenity --file-selection --file-filter='VPN | *.ovpn *.conf') || exit 126; case $f in *.ovpn) t=openvpn ;; *) t=wireguard ;; esac; nmcli connection import type $t file \"$f\""])
        }
    }

    Opcao {
        nome: qsTr("Proxy")
        detalhe: qsTr("Só se a sua empresa ou escola pedir.")
        valores: ["'none'", "'manual'"]
        nomes: [qsTr("Sem proxy"), qsTr("Proxy manual")]
        valor: proxy.texto
        onEscolhido: v => {
            proxy.texto = v;
            Quickshell.execDetached(["gsettings", "set", "org.gnome.system.proxy", "mode", v]);
        }
    }

    Linha {
        visible: proxy.texto === "'manual'"
        nome: qsTr("Endereço e porta do proxy")

        Campo {
            id: servidorProxy

            implicitWidth: 180
            placeholderText: "proxy.exemplo.com"
        }

        Campo {
            id: portaProxy

            implicitWidth: 80
            placeholderText: "8080"
        }

        Acao {
            enabled: servidorProxy.text !== "" && /^[0-9]{1,5}$/.test(portaProxy.text)
            text: qsTr("Salvar")
            onClicked: Quickshell.execDetached(["sh", "-c", "for t in http https; do gsettings set org.gnome.system.proxy.$t host \"$0\"; gsettings set org.gnome.system.proxy.$t port \"$1\"; done", servidorProxy.text, portaProxy.text])
        }
    }

    Repeater {
        model: vpns.texto ? vpns.texto.split("\n").map(l => l.split("\t")) : []

        Linha {
            id: vpn

            required property var modelData

            nome: qsTr("VPN %1").arg(modelData[0])
            detalhe: modelData[1] === "yes" ? qsTr("Conectada") : ""

            Acao {
                text: vpn.modelData[1] === "yes" ? qsTr("Desconectar") : qsTr("Conectar")
                onClicked: rede2.rodar(["nmcli", "connection", vpn.modelData[1] === "yes" ? "down" : "up", "id", vpn.modelData[0]])
            }
        }
    }

    Linha {
        visible: pagina.wifi !== null
        nome: qsTr("Compartilhar a internet por Wi-Fi")
        detalhe: qsTr("Senha com 8 caracteres ou mais.")

        Campo {
            id: nomePonto

            implicitWidth: 140
            placeholderText: qsTr("Nome")
        }

        Campo {
            id: senhaPonto

            implicitWidth: 140
            echoMode: TextInput.Password
            placeholderText: qsTr("Senha")
        }

        Acao {
            enabled: nomePonto.text !== "" && senhaPonto.text.length >= 8
            text: qsTr("Ligar")
            onClicked: rede2.rodar(["nmcli", "device", "wifi", "hotspot", "ssid", nomePonto.text, "password", senhaPonto.text])
        }
    }
}
