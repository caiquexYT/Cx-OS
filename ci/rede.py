#!/usr/bin/env python3
"""O que a VM procurou e com quem falou, a partir das capturas do QEMU: nomes DNS, nomes TLS (SNI)
e endereços fora da rede da VM. Uso: rede.py captura.pcap ..."""
import struct
import sys


def pacotes(caminho):
    with open(caminho, "rb") as f:
        cab = f.read(24)
        ordem = "<" if cab[:4] in (b"\xd4\xc3\xb2\xa1", b"\x4d\x3c\xb2\xa1") else ">"
        while len(h := f.read(16)) == 16:
            tam = struct.unpack(ordem + "I", h[8:12])[0]
            yield f.read(tam)


def nome_dns(d):
    partes, i = [], 12
    while i < len(d) and d[i]:
        partes.append(d[i + 1 : i + 1 + d[i]].decode(errors="replace"))
        i += 1 + d[i]
    return ".".join(partes)


def sni(d):
    if len(d) < 44 or d[0] != 0x16 or d[5] != 1:
        return None
    i = 43  # registro (5) + handshake (4) + versão (2) + aleatório (32)
    i += 1 + d[i]  # sessão
    i += 2 + int.from_bytes(d[i : i + 2], "big")  # cifras
    i += 1 + d[i]  # compressão
    fim, i = i + 2 + int.from_bytes(d[i : i + 2], "big"), i + 2
    while i + 4 <= min(fim, len(d)):
        tipo, tam = struct.unpack(">HH", d[i : i + 4])
        if tipo == 0:
            n = int.from_bytes(d[i + 7 : i + 9], "big")
            return d[i + 9 : i + 9 + n].decode(errors="replace")
        i += 4 + tam
    return None


for caminho in sys.argv[1:]:
    dns, tls, destinos = set(), set(), set()
    for p in pacotes(caminho):
        if len(p) < 34 or p[12:14] != b"\x08\x00":
            continue
        ihl, proto, ip = (p[14] & 15) * 4, p[23], p[30:34]
        dados = p[14 + ihl : 14 + int.from_bytes(p[16:18], "big")]
        if len(dados) < 8:
            continue
        porta = int.from_bytes(dados[2:4], "big")
        externo = ip[0] not in (10, 127) and ip[0] < 224 and ip != b"\xff\xff\xff\xff"
        if proto == 17 and porta == 53:
            dns.add(nome_dns(dados[8:]))
        if proto == 6 and porta == 443 and len(dados) > (dados[12] >> 4) * 4:
            if nome := sni(dados[(dados[12] >> 4) * 4 :]):
                tls.add(nome)
        if externo and proto in (6, 17) and porta != 53:
            destinos.add(f"{'.'.join(map(str, ip))}:{porta}/{'tcp' if proto == 6 else 'udp'}")
    print(f"=== rede: {caminho.rsplit('/', 1)[-1]}")
    print("nomes procurados:", ", ".join(sorted(dns)) or "nenhum")
    print("conexões seguras:", ", ".join(sorted(tls)) or "nenhuma")
    print(f"endereços de fora: {len(destinos)}", ", ".join(sorted(destinos)[:40]))
