#!/usr/bin/env python3
"""No host: olha a tela da VM pelo monitor do QEMU, para medir os dois desktops do mesmo jeito.

tela.py boot SOCKET PASTA T0      guarda o que a tela mostra nos primeiros 60 s (T0 = epoch de antes do QEMU)
tela.py menu SOCKET PASTA TECLA   com o desktop parado: diz quando ele apareceu no boot e mede o menu
tela.py teste
"""
import os, pickle, shutil, socket, sys, time

LIMIAR = 130  # amostras diferentes (0,1% da tela): ignora o cursor de texto e o relógio


def monitor(caminho):
    s = socket.socket(socket.AF_UNIX)
    s.connect(caminho)

    def cmd(comando=None):
        if comando:
            s.sendall(comando.encode() + b"\n")
        buf = b""
        while not buf.endswith(b"(qemu) "):
            d = s.recv(65536)
            if not d:
                raise SystemExit("monitor fechou")
            buf += d

    cmd()
    return cmd


def amostra(ppm):
    """(largura, altura, canal vermelho de 1 pixel a cada 4, em 1 linha a cada 4)."""
    with open(ppm, "rb") as f:
        assert f.readline() == b"P6\n"
        w, h = map(int, f.readline().split())
        f.readline()
        px = f.read()
    return w, h, b"".join(px[y * w * 3:(y + 1) * w * 3:12] for y in range(0, h, 4))


def dif(a, b):
    if a[:2] != b[:2]:
        return 10 ** 9
    return sum(x != y for x, y in zip(a[2], b[2]))


def analisar(antes, quadros):
    """quadros = [(segundos, amostra)]. Devolve (1a mudança, tela parada) ou None se nada mudou."""
    primeira = next((t for t, s in quadros if dif(s, antes) > LIMIAR), None)
    if primeira is None:
        return None
    final = quadros[-1][1]
    pronto = quadros[-1][0]
    for t, s in reversed(quadros):
        if dif(s, final) > LIMIAR:
            break
        pronto = t
    return primeira, pronto


def apareceu(final, quadros):
    """Primeiro instante em que a tela já está a menos de 1% da área de trabalho parada."""
    return next((t for t, s in quadros if dif(s, final) <= len(final[2]) // 100), None)


def foto(cmd, caminho):
    cmd(f"screendump {caminho}")
    return amostra(caminho)


def boot(cmd, pasta, t0):
    quadros = []
    while time.time() - t0 < 60:
        t = time.time() - t0
        s = foto(cmd, f"{pasta}/boot.ppm")
        if not quadros or s != quadros[-1][1]:
            quadros.append((t, s))
        time.sleep(0.1)
    with open(f"{pasta}/boot.pkl", "wb") as f:
        pickle.dump(quadros, f)


def abrir(cmd, pasta, nome, tecla):
    antes = foto(cmd, f"{pasta}/antes.ppm")
    cmd(f"sendkey {tecla} 10")
    t0 = time.monotonic() + 0.010  # a tecla é solta 10 ms depois, e o menu abre ao soltar
    tempos = []
    while time.monotonic() - t0 < 2.5:
        t = time.monotonic() - t0
        cmd(f"screendump {pasta}/{len(tempos):03}.ppm")
        tempos.append(t)
    quadros = [(t, amostra(f"{pasta}/{i:03}.ppm")) for i, t in enumerate(tempos)]
    shutil.copy(f"{pasta}/{len(tempos) - 1:03}.ppm", f"{pasta}/menu-{nome}.ppm")
    r = analisar(antes, quadros)
    if r is None:
        print(f"menu_{nome}: NAO ABRIU")
        return None
    passo = (tempos[-1] - tempos[0]) / (len(tempos) - 1)
    print(f"menu_{nome}_primeira_mudanca_ms: {r[0] * 1000:.0f}")
    print(f"menu_{nome}_aberto_ms: {r[1] * 1000:.0f}")
    print(f"menu_{nome}_intervalo_entre_amostras_ms: {passo * 1000:.0f}")
    return quadros[-1][1]


def menu(cmd, pasta, tecla):
    final = foto(cmd, f"{pasta}/parado.ppm")
    print(f"tela_resolucao: {final[0]}x{final[1]}")
    with open(f"{pasta}/boot.pkl", "rb") as f:  # arquivo escrito por boot(), nesta mesma máquina
        t = apareceu(final, pickle.load(f))
    print("tela_area_de_trabalho_s: " + (f"{t:.1f}" if t is not None else "nao apareceu em 60 s"))
    frio = abrir(cmd, pasta, "frio", tecla)  # primeira abertura depois do login
    cmd("sendkey esc")
    time.sleep(3)
    quente = abrir(cmd, pasta, "quente", tecla)
    cmd("sendkey esc")
    if frio is None or quente is None:
        raise SystemExit(1)
    print(f"menu_quente_igual_ao_frio: {'sim' if dif(frio, quente) <= 10 * LIMIAR else 'nao'}")


def teste():
    def q(b):
        return 1, 1, b
    v, a, b = q(bytes(20000)), q(bytes([1]) * 500 + bytes(19500)), q(bytes([2]) * 20000)
    assert analisar(v, [(0.1, v), (0.2, v)]) is None
    assert analisar(v, [(0.1, v), (0.2, a), (0.3, b), (0.4, b)]) == (0.2, 0.3)
    assert apareceu(b, [(1.0, v), (2.0, (2, 2, b"")), (3.0, b)]) == 3.0
    assert apareceu(b, [(1.0, v)]) is None
    print("teste ok")


if __name__ == "__main__":
    modo = sys.argv[1]
    if modo == "teste":
        teste()
    else:
        sock, pasta = sys.argv[2], sys.argv[3]
        os.makedirs(pasta, exist_ok=True)
        if modo == "boot":
            boot(monitor(sock), pasta, float(sys.argv[4]))
        else:
            menu(monitor(sock), pasta, sys.argv[4])
