#!/usr/bin/env python3
"""Entra pela porta serial da VM de teste e roda comandos: serial.py SOCKET SENHA 'comando' ...
Nos comandos, "s ..." roda como administrador."""
import re
import socket
import sys
import time

caminho, senha, comandos = sys.argv[1], sys.argv[2], sys.argv[3:]
s = socket.socket(socket.AF_UNIX)
s.connect(caminho)
s.settimeout(1)
buf = b""


def esperar(padrao, prazo=240):
    global buf
    fim = time.time() + prazo
    while time.time() < fim:
        achou = re.search(padrao, buf)
        if achou:
            antes, buf = buf[: achou.start()], buf[achou.end() :]
            return antes, achou
        try:
            buf += s.recv(4096)
        except TimeoutError:
            pass
    sys.exit(f"serial: não apareceu {padrao!r}; fim: {buf[-600:]!r}")


def mandar(texto):
    s.sendall(texto.encode() + b"\n")


mandar("")
_, achou = esperar(rb"login: |\$ $")
if b"login" in achou.group(0):
    mandar("cx")
    esperar(rb"(assword|enha): ")  # em pt-BR o login pergunta "Senha:"
    mandar(senha)
    esperar(rb"\$ ")
# a porta serial não é a sessão gráfica: sem isto wl-paste, hyprctl e gsettings falham, e um "não aparece" passaria à toa
mandar(f"stty -echo; export SYSTEMD_PAGER=cat XDG_RUNTIME_DIR=/run/user/$(id -u) WAYLAND_DISPLAY=wayland-1; "
       f"export DBUS_SESSION_BUS_ADDRESS=unix:path=$XDG_RUNTIME_DIR/bus HYPRLAND_INSTANCE_SIGNATURE=$(ls -t $XDG_RUNTIME_DIR/hypr 2>/dev/null | head -1); "
       f"s() {{ echo {senha} | sudo -S -p '' \"$@\"; }}; echo CX''PRONTO")
esperar(rb"CXPRONTO\r?\n")
falhas = 0
for comando in comandos:
    print(f"$ {comando}", flush=True)
    if comando.endswith("reboot"):  # a máquina cai antes de responder: não esperar (o teste usa o menu logo depois)
        mandar(comando)
        time.sleep(1)
        continue
    mandar(f"{comando}; echo CXFIM-$?")
    saida, achou = esperar(rb"CXFIM-(\d+)\r?\n", 600)
    # sem as sequências de terminal (cores e o contexto OSC 3008 do systemd), que grudavam na primeira linha
    print(re.sub(r"\x1b\][^\x07\x1b]*(?:\x07|\x1b\\)|\x1b\[[0-9;?]*[a-zA-Z]|\r", "", saida.decode(errors="replace")).rstrip())
    print(f"=> {achou.group(1).decode()}", flush=True)
    falhas += achou.group(1) != b"0"
sys.exit(1 if falhas else 0)
