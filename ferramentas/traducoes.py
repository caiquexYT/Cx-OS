#!/usr/bin/env python3
"""Traduções da interface (distro/idioma/cx_*.ts). O português é o original, dentro do código.

traducoes.py listar          mostra cada texto sem repetir, numerado
traducoes.py preencher ARQ   põe nos .ts as linhas "número|inglês|espanhol" do arquivo
traducoes.py checar          falha se algum texto ficou sem tradução ou perdeu um %1
"""
import pathlib
import re
import sys
import xml.etree.ElementTree as ET

PASTA = pathlib.Path(__file__).resolve().parent.parent / "distro/idioma"
LINGUAS = ("en", "es")


def textos():
    vistos = {}
    for m in ET.parse(PASTA / "cx_en.ts").iter("message"):
        vistos.setdefault(m.findtext("source"), None)
    return list(vistos)


def linha(texto):
    return texto.replace("\\", "\\\\").replace("\n", "\\n")


def voltar(texto):
    return re.sub(r"\\(n|\\)", lambda m: "\n" if m[1] == "n" else "\\", texto)


if __name__ == "__main__":
    comando = sys.argv[1]
    if comando == "listar":
        for i, t in enumerate(textos()):
            print(f"{i}|{linha(t)}")
    elif comando == "preencher":
        lista, feito = textos(), {}
        for l in pathlib.Path(sys.argv[2]).read_text().splitlines():
            if l.strip():
                i, *t = l.split("|")
                feito[lista[int(i)]] = [voltar(x) for x in t]
        for n, lingua in enumerate(LINGUAS):
            arvore = ET.parse(PASTA / f"cx_{lingua}.ts")
            # O mesmo texto em outra tela reaproveita a tradução que já existe.
            prontos = {m.findtext("source"): m.findtext("translation") for m in arvore.iter("message")
                       if m.findtext("translation") and m.find("translation").get("type") != "unfinished"}
            for m in arvore.iter("message"):
                t, origem = m.find("translation"), m.findtext("source")
                novo = feito[origem][n] if origem in feito else (prontos.get(origem) if not t.text or t.get("type") == "unfinished" else None)
                if novo:
                    t.text = novo
                    t.attrib.pop("type", None)
            arvore.write(PASTA / f"cx_{lingua}.ts", encoding="utf-8", xml_declaration=True)
    elif comando == "checar":
        ruins = []
        for lingua in LINGUAS:
            for m in ET.parse(PASTA / f"cx_{lingua}.ts").iter("message"):
                origem, t = m.findtext("source"), m.find("translation")
                if not t.text or t.get("type") == "unfinished":
                    ruins.append(f"{lingua}: sem tradução: {origem!r}")
                elif sorted(re.findall(r"%\d", origem)) != sorted(re.findall(r"%\d", t.text)):
                    ruins.append(f"{lingua}: os %N não batem: {origem!r}")
        if ruins:
            sys.exit("\n".join(ruins[:40]) + f"\n{len(ruins)} problemas")
        print("traduções completas")
