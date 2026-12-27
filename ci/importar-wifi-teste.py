#!/usr/bin/env python3
# D-06: o importar-wifi lê o XML que o "netsh wlan export profile key=clear" grava.
import os
import stat
import subprocess
import sys
import tempfile

SCRIPT = os.path.join(os.path.dirname(__file__), "..", "distro", "raiz", "usr", "lib", "cxos", "importar-wifi")


def xml(nome, tipo, cifra="AES", senha=None, protegida="false", extra=""):
    chave = f"<sharedKey><keyType>passPhrase</keyType><protected>{protegida}</protected><keyMaterial>{senha}</keyMaterial></sharedKey>" if senha else ""
    return (f'<?xml version="1.0"?><WLANProfile xmlns="http://www.microsoft.com/networking/WLAN/profile/v1"><name>{nome}</name>'
            f"<SSIDConfig><SSID><name>{nome}</name></SSID>{extra}</SSIDConfig><connectionType>ESS</connectionType><connectionMode>auto</connectionMode>"
            f"<MSM><security><authEncryption><authentication>{tipo}</authentication><encryption>{cifra}</encryption><useOneX>false</useOneX>"
            f"</authEncryption>{chave}</security></MSM></WLANProfile>")


with tempfile.TemporaryDirectory() as t:
    origem, destino = os.path.join(t, "Documentos [1]", "wifi"), os.path.join(t, "nm")
    os.makedirs(origem)
    os.makedirs(destino)
    casos = {
        "casa": xml("Casa do João", "WPA2PSK", senha=r" senha;com\barra &amp; espaço"),
        "nova": xml("Nova", "WPA3SAE", senha="outrasenha1", extra="<nonBroadcast>true</nonBroadcast>"),
        "cafe": xml("Cafe", "open", cifra="none"),
        "cifrada": xml("Cifrada", "WPA2PSK", senha="01000000D08C", protegida="true"),
        "empresa": xml("Empresa", "WPA2"),
        "wep": xml("Antiga", "open", cifra="WEP", senha="12345"),
    }
    for nome, texto in casos.items():
        with open(os.path.join(origem, f"Wi-Fi-{nome}.xml"), "w", encoding="utf-8") as f:
            f.write(texto)
    with open(os.path.join(origem, "outro.xml"), "w") as f:
        f.write("<nada/>")

    def rodar():
        return subprocess.run([sys.executable, "-I", SCRIPT, os.path.dirname(origem), os.path.join(t, "nao-existe")],
                              env={**os.environ, "CXOS_NM_DIR": destino}, capture_output=True, text=True, check=True).stdout

    saida = rodar()
    arquivos = sorted(os.listdir(destino))
    textos = {a: open(os.path.join(destino, a), encoding="utf-8").read() for a in arquivos}
    junto = "\n".join(textos.values())
    assert "trazidas: 3" in saida and len(arquivos) == 3, (saida, arquivos)
    assert all(stat.S_IMODE(os.stat(os.path.join(destino, a)).st_mode) == 0o600 for a in arquivos)
    assert "psk=\\ssenha;com\\\\barra & espaço\n" in junto and "key-mgmt=sae" in junto and "hidden=true" in junto, junto
    assert "ssid=67;97;102;101;\n" in junto and "Cifrada" not in junto and "Empresa" not in junto and "Antiga" not in junto
    assert "trazidas: 0" in rodar() and len(os.listdir(destino)) == 3  # repetir não duplica
print("PASSOU D-06: redes Wi-Fi exportadas do Windows viram conexões")
