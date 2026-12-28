#!/usr/bin/env python3
"""Gera os sons do Cx OS em shell/assets/sons: dois conjuntos, sintetizados aqui do zero (GPL-3.0, como o projeto).

Só a biblioteca padrão. Rodar de novo dá os mesmos arquivos.
"""
import math
import pathlib
import random
import struct
import wave

TAXA = 22050
DESTINO = pathlib.Path(__file__).resolve().parent.parent / "shell/assets/sons"


def nota(freq, dura, forma, ataque=0.006, queda=5.0, volume=0.32):
    """Uma nota: sobe rápido e some aos poucos."""
    n = int(TAXA * dura)
    saida = []
    for i in range(n):
        t = i / TAXA
        env = min(1.0, t / ataque) * math.exp(-queda * t / dura) * min(1.0, (dura - t) / 0.01)
        saida.append(volume * env * forma(freq * t))
    return saida


def suave(fase):  # senoide com um pouco da oitava
    return 0.85 * math.sin(2 * math.pi * fase) + 0.15 * math.sin(4 * math.pi * fase)


def nitido(fase):  # triangular: mais brilhante
    return 4 * abs(fase - math.floor(fase + 0.5)) - 1


def juntar(*notas):
    """(atraso em segundos, amostras), somadas."""
    total = max(int(a * TAXA) + len(s) for a, s in notas)
    saida = [0.0] * total
    for atraso, s in notas:
        base = int(atraso * TAXA)
        for i, v in enumerate(s):
            saida[base + i] += v
    return saida


def clique(dura, volume, semente):
    r = random.Random(semente)
    n = int(TAXA * dura)
    return [volume * r.uniform(-1, 1) * math.exp(-8 * i / n) for i in range(n)]


def conjunto(forma, oitava, queda):
    do, mi, sol, do2, mi1 = (523.25 * oitava, 659.26 * oitava, 783.99 * oitava, 1046.5 * oitava, 329.63 * oitava)
    return {
        "entrada": juntar((0.0, nota(do, 0.6, forma, queda=queda)), (0.12, nota(sol, 0.6, forma, queda=queda)),
                          (0.24, nota(do2, 0.8, forma, queda=queda))),
        "avisos": juntar((0.0, nota(sol, 0.25, forma, queda=queda)), (0.09, nota(do2, 0.4, forma, queda=queda))),
        "captura": juntar((0.0, clique(0.035, 0.35, 1)), (0.07, clique(0.05, 0.3, 2))),
        "volume": nota(mi * 1.5, 0.09, forma, queda=queda, volume=0.25),
        "erro": juntar((0.0, nota(mi1, 0.18, forma, queda=2.5)), (0.14, nota(do / 2, 0.28, forma, queda=2.5))),
    }


def main():
    DESTINO.mkdir(parents=True, exist_ok=True)
    for nome, sons in (("suave", conjunto(suave, 1, 5.0)), ("nitido", conjunto(nitido, 2, 7.0))):
        for evento, amostras in sons.items():
            with wave.open(str(DESTINO / f"{nome}-{evento}.wav"), "wb") as w:
                w.setnchannels(1)
                w.setsampwidth(2)
                w.setframerate(TAXA)
                w.writeframes(b"".join(struct.pack("<h", int(32767 * max(-1.0, min(1.0, v)))) for v in amostras))


if __name__ == "__main__":
    main()
