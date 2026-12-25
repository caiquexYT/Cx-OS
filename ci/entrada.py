#!/usr/bin/env python3
"""Usa o mouse e o teclado da VM pelo QMP, como uma pessoa faria.

entrada.py SOQUETE ação ...
  clicar X Y | direito X Y | duplo X Y | mover X Y | arrastar X1 Y1 X2 Y2 | baixar TECLA | soltar TECLA
  | tocar TECLA | esperar S
"""
import json
import socket
import sys
import time

LARGURA, ALTURA = 1920, 1080


def absoluto(x, y):
    """Coordenadas de tela para a faixa 0..32767 do tablet do QEMU."""
    return round(x * 32767 / (LARGURA - 1)), round(y * 32767 / (ALTURA - 1))


assert absoluto(0, 0) == (0, 0) and absoluto(1919, 1079) == (32767, 32767)


def main(soquete, acoes):
    s = socket.socket(socket.AF_UNIX)
    s.connect(soquete)
    f = s.makefile("rw")

    def comando(nome, **argumentos):
        f.write(json.dumps({"execute": nome, "arguments": argumentos}) + "\n")
        f.flush()
        while True:
            resposta = json.loads(f.readline())
            if "error" in resposta:
                raise SystemExit(f"QMP: {resposta['error']}")
            if "return" in resposta:
                return

    f.readline()  # saudação
    comando("qmp_capabilities")

    def eventos(*lista):
        comando("input-send-event", events=list(lista))
        time.sleep(0.05)

    def mover(x, y):
        ax, ay = absoluto(x, y)
        eventos({"type": "abs", "data": {"axis": "x", "value": ax}}, {"type": "abs", "data": {"axis": "y", "value": ay}})

    def botao(baixo, qual="left"):
        eventos({"type": "btn", "data": {"down": baixo, "button": qual}})

    def tecla(nome, baixo):
        eventos({"type": "key", "data": {"down": baixo, "key": {"type": "qcode", "data": nome}}})

    def clique():
        botao(True)
        botao(False)

    fila = iter(acoes)
    for acao in fila:
        if acao in ("clicar", "duplo"):
            mover(int(next(fila)), int(next(fila)))
            time.sleep(0.5)
            clique()
            if acao == "duplo":
                time.sleep(0.05)
                clique()
        elif acao == "direito":
            mover(int(next(fila)), int(next(fila)))
            time.sleep(0.5)
            botao(True, "right")
            botao(False, "right")
        elif acao == "mover":
            mover(int(next(fila)), int(next(fila)))
        elif acao == "arrastar":
            x1, y1, x2, y2 = (int(next(fila)) for _ in range(4))
            mover(x1, y1)
            time.sleep(0.6)  # fora do intervalo de clique duplo da barra de título
            botao(True)
            for i in range(1, 11):
                mover(x1 + (x2 - x1) * i // 10, y1 + (y2 - y1) * i // 10)
            time.sleep(0.3)
            botao(False)
        elif acao in ("baixar", "soltar", "tocar"):
            nome = next(fila)
            if acao != "soltar":
                tecla(nome, True)
            if acao != "baixar":
                tecla(nome, False)
        elif acao == "esperar":
            time.sleep(float(next(fila)))
        else:
            raise SystemExit(f"ação desconhecida: {acao}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
