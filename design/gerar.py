#!/usr/bin/env python3
"""Gera shell/cx/Tokens.qml a partir de design/tokens.json e confere o contraste (WCAG AA).

Sem argumento, grava o arquivo. Com --checar, só falha se ele estiver desatualizado.
"""
import json
import pathlib
import sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent


def luminancia(cor):
    canais = [int(cor[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    r, g, b = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in canais]
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contraste(a, b):
    claro, escuro = sorted((luminancia(a), luminancia(b)), reverse=True)
    return (claro + 0.05) / (escuro + 0.05)


def falhas(t):
    # Cada visual pronto troca só os neutros: o resto vem das cores de sempre e passa pela mesma conferência.
    for nome, estilo in t.get("estilos", {}).items():
        cores = {tema: {**t["cor"][tema], **estilo["cor"][tema]} for tema in t["cor"]}
        for f in falhas_de({**t, "cor": cores}):
            yield f"{nome}: {f}"
    yield from falhas_de(t)


def falhas_de(t):
    pares = []
    for tema, c in t["cor"].items():
        for fundo in ("fundo", "lateral", "cartao", "fundoAlto"):
            pares += [(tema, texto, fundo, c[texto], c[fundo], 4.5) for texto in ("texto", "textoFraco")]
        for fundo in ("fundo", "cartao"):
            pares += [(tema, nome, fundo, c[nome], c[fundo], 4.5) for nome in ("sucesso", "aviso", "perigo")]
            pares.append((tema, "linhaForte", fundo, c["linhaForte"], c[fundo], 3))
    for cor, _, nome, no_escuro in t["destaques"]:
        pares.append(("botão", "branco", nome, "#ffffff", cor, 4.5))
        pares.append(("claro", "foco " + nome, "cartao", cor, t["cor"]["claro"]["cartao"], 3))
        pares.append(("escuro", "foco " + nome, "cartao", no_escuro, t["cor"]["escuro"]["cartao"], 4.5))
    return [f"{tema}: {a} sobre {b} dá {contraste(x, y):.2f}, mínimo {m}" for tema, a, b, x, y, m in pares if contraste(x, y) < m]


def qml(t):
    linhas = ["pragma Singleton", "",
              "// GERADO por design/gerar.py a partir de design/tokens.json. Não edite aqui.",
              "import QtQuick", "import Quickshell", "", "Singleton {"]
    for tema, cores in t["cor"].items():
        linhas.append(f"    readonly property var {tema}: ({json.dumps(cores)})")
    linhas.append(f"    readonly property var estilos: ({json.dumps(t['estilos'])})")
    linhas.append(f"    readonly property var destaques: {json.dumps(t['destaques'], ensure_ascii=False)}")
    for grupo, prefixo in (("raio", "raio"), ("movimento", "tempo")):
        for nome, valor in t[grupo].items():
            linhas.append(f"    readonly property int {prefixo}{nome.capitalize()}: {valor}")
    linhas.append(f"    readonly property string familia: {json.dumps(t['fonte']['familia'])}")
    linhas.append(f"    readonly property var densidades: ({json.dumps(t['densidade'])})")
    return "\n".join(linhas + ["}", ""])


if __name__ == "__main__":
    tokens = json.loads((RAIZ / "design/tokens.json").read_text())
    ruins = list(falhas(tokens))
    if ruins:
        sys.exit("Contraste insuficiente:\n" + "\n".join(ruins))
    destino = RAIZ / "shell/cx/Tokens.qml"
    novo = qml(tokens)
    if "--checar" in sys.argv:
        if not destino.exists() or destino.read_text() != novo:
            sys.exit("shell/cx/Tokens.qml desatualizado: rode python3 design/gerar.py")
    else:
        destino.write_text(novo)
    print("tokens ok")
