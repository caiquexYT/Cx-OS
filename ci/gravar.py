#!/usr/bin/env python3
"""Grava a tela da VM em quadros, para o vídeo do teste.

gravar.py SOQUETE_QMP PASTA
  PASTA/legenda  texto mostrado a partir de agora
  PASTA/fator    acelera o trecho (8 = oito vezes mais rápido)
  PASTA/parar    quando existir, escreve PASTA/lista.txt e PASTA/legendas.srt e sai
A VM pode ser desligada e ligada de novo no meio; o tempo desligada não entra no vídeo.
"""
import json
import os
import socket
import sys
import time

from PIL import Image

INTERVALO = 0.25


def ler(pasta, nome, padrao=""):
    try:
        with open(os.path.join(pasta, nome), encoding="utf-8") as f:
            return f.read().strip() or padrao
    except OSError:
        return padrao


def marca(t):
    ms = round(t * 1000)
    return f"{ms // 3600000:02}:{ms // 60000 % 60:02}:{ms // 1000 % 60:02},{ms % 1000:03}"


def escrever(pasta, quadros):
    """quadros: [(arquivo, duração no vídeo, legenda)]"""
    with open(os.path.join(pasta, "lista.txt"), "w", encoding="utf-8") as f:
        for arquivo, dura, _ in quadros:
            f.write(f"file '{arquivo}'\nduration {dura:.3f}\n")
        if quadros:  # o ffmpeg só respeita a duração do último se ele vier de novo
            f.write(f"file '{quadros[-1][0]}'\n")
    trechos, t = [], 0.0
    for _, dura, legenda in quadros:
        if trechos and trechos[-1][2] == legenda:
            trechos[-1][1] = t + dura
        else:
            trechos.append([t, t + dura, legenda])
        t += dura
    with open(os.path.join(pasta, "legendas.srt"), "w", encoding="utf-8") as f:
        for n, (de, ate, texto) in enumerate((x for x in trechos if x[2]), 1):
            f.write(f"{n}\n{marca(de)} --> {marca(ate)}\n{texto}\n\n")
    return t


def conectar(soquete):
    s = socket.socket(socket.AF_UNIX)
    s.settimeout(10)
    s.connect(soquete)
    f = s.makefile("rw")
    f.readline()  # saudação
    comando(f, "qmp_capabilities")
    return f


def comando(f, nome, **argumentos):
    f.write(json.dumps({"execute": nome, "arguments": argumentos}) + "\n")
    f.flush()
    while True:
        linha = f.readline()
        if not linha:
            raise OSError("QEMU fechou")
        resposta = json.loads(linha)
        if "error" in resposta:
            raise OSError(resposta["error"])
        if "return" in resposta:
            return


def main(soquete, pasta):
    quadros, f, anterior, n = [], None, None, 0
    tela = os.path.join(pasta, "tela.ppm")
    while not os.path.exists(os.path.join(pasta, "parar")):
        inicio = time.time()
        try:
            f = f or conectar(soquete)
            comando(f, "screendump", filename=tela)
            imagem = Image.open(tela).convert("RGB")
        except (OSError, ValueError):
            f, anterior = None, None
            time.sleep(1)
            continue
        n += 1
        arquivo = f"q{n:06}.jpg"
        imagem.resize((1280, 720), Image.LANCZOS).save(os.path.join(pasta, arquivo), quality=90)
        fator = max(1.0, float(ler(pasta, "fator", "1")))
        if anterior:
            quadros.append((anterior[0], min(inicio - anterior[1], 2.0) / fator, anterior[2]))
        anterior = (arquivo, inicio, ler(pasta, "legenda"))
        time.sleep(max(0.0, INTERVALO - (time.time() - inicio)))
    if anterior:
        quadros.append((anterior[0], 2.0, anterior[2]))
    total = escrever(pasta, quadros)
    print(f"gravados {len(quadros)} quadros, {total:.0f} s de vídeo")


if __name__ == "__main__":
    if sys.argv[1:] == ["--testar"]:
        import tempfile
        with tempfile.TemporaryDirectory() as d:
            assert escrever(d, [("a", 1.0, "um"), ("b", 1.0, "um"), ("c", 0.5, "")]) == 2.5
            assert open(os.path.join(d, "legendas.srt"), encoding="utf-8").read() == "1\n00:00:00,000 --> 00:00:02,000\num\n\n"
            assert marca(3661.5) == "01:01:01,500"
        print("ok")
    else:
        main(sys.argv[1], sys.argv[2])
