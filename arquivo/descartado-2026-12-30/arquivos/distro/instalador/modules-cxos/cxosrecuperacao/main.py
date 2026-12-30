#!/usr/bin/env python3
"""Chave de recuperação do disco criptografado (N-12 da lista de 29/12): uma segunda senha gerada aqui,
acrescentada ao disco e mostrada na sessão até a pessoa confirmar que anotou. Nada é guardado nem enviado."""

import os
import secrets
import subprocess
import tempfile
import time

import libcalamares

# sem 0/o, 1/i/l: a chave é copiada à mão. Letras, números e hífen ficam no mesmo lugar no teclado dos EUA,
# que é o do pedido de senha na inicialização.
LETRAS = "abcdefghjkmnpqrstuvwxyz23456789"


def pretty_name():
    return "Chave de recuperação do disco: anote a chave na janela que abre"


def chave_nova():
    return "-".join("".join(secrets.choice(LETRAS) for _ in range(4)) for _ in range(6))


def acrescentar(dispositivo, senha, chave):
    with tempfile.NamedTemporaryFile("w", dir="/run") as atual, tempfile.NamedTemporaryFile("w", dir="/run") as nova:
        atual.write(senha)
        atual.flush()
        nova.write(chave)
        nova.flush()
        subprocess.run(["cryptsetup", "luksAddKey", "--batch-mode", "--key-file", atual.name, dispositivo, nova.name], check=True)


def confirmar(chave, usuario):
    """Mostra a chave na sessão de quem instala e espera o "Anotei". Devolve False se não der para mostrar."""
    base = os.environ.get("XDG_RUNTIME_DIR") or "/tmp"
    arquivo = os.path.join(base, "cxos-recuperacao")
    with open(os.open(arquivo, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "w") as f:
        f.write(chave + "\n")
    como = ["runuser", "-u", usuario, "--"] if usuario else []
    if usuario:
        subprocess.run(["chown", usuario, arquivo], check=True)
    falhas = 0
    try:
        while True:
            with open(arquivo) as f:
                if f.read().startswith("confirmado"):
                    return True
            r = subprocess.run(como + ["qs", "-p", "/etc/xdg/quickshell/cxos/cx.qml", "ipc", "call", "recuperacao", "mostrar", arquivo])
            falhas = falhas + 1 if r.returncode else 0
            if falhas > 5:
                return False
            time.sleep(3)  # janela fechada sem confirmar: abre de novo
    finally:
        os.remove(arquivo)


def run():
    discos = [p for p in libcalamares.globalstorage.value("partitions") or [] if p.get("luksMapperName") and p.get("luksPassphrase")]
    if not discos:
        return None
    chave = chave_nova()
    for p in discos:
        acrescentar(p["device"], p["luksPassphrase"], chave)
    if not confirmar(chave, os.environ.get("SUDO_USER")):
        return ("Não deu para mostrar a chave de recuperação",
                "O disco foi criptografado com a sua senha, mas a chave de recuperação não pôde ser mostrada. Instale de novo.")
    return None
