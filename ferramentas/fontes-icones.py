#!/usr/bin/env python3
"""Monta as fontes de símbolos dos visuais prontos (shell/assets/fontes/cx-*.otf) a partir de ícones SVG
de conjuntos abertos. A interface escreve o nome do símbolo (ex.: "wifi"); a fonte troca pelo desenho.

Uso: fontes-icones.py FLUENT/icons ADWAITA/symbolic BREEZE
  Fluent: pacote npm @fluentui/svg-icons 1.1.348 (MIT). Adwaita: adwaita-icon-theme 46 (LGPL-3.0 ou
  CC-BY-SA-3.0). Breeze: breeze-icons 5.115 (LGPL-3.0+). Precisa de fontTools e skia-pathops.
Sem o desenho num conjunto, usa o do Fluent e avisa.
"""
import json
import math
import pathlib
import re
import sys
import xml.etree.ElementTree as ET

import pathops
from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.fontBuilder import FontBuilder
from fontTools.misc.transform import Transform
from fontTools.pens.t2CharStringPen import T2CharStringPen
from fontTools.pens.transformPen import TransformPen
from fontTools.svgLib import SVGPath

RAIZ = pathlib.Path(__file__).resolve().parent.parent
LETRAS = "abcdefghijklmnopqrstuvwxyz0123456789_ "
SVG = "{http://www.w3.org/2000/svg}"


def invisivel(e):
    estilo = e.get("style", "").replace(" ", "")
    return (e.get("fill") == "none" and "fill:" not in estilo) or "fill:none" in estilo \
        or e.get("opacity") == "0" or "display:none" in estilo or e.get("display") == "none"


def limpar(no):
    for filho in list(no):
        if filho.tag in (SVG + "defs", SVG + "style", SVG + "metadata", SVG + "clipPath", SVG + "mask") or invisivel(filho):
            no.remove(filho)
        else:
            limpar(filho)


def matriz(texto):
    """A transformação de um elemento SVG (translate, scale, rotate, matrix), na ordem em que vem."""
    t = Transform()
    for nome, args in re.findall(r"(\w+)\s*\(([^)]*)\)", texto or ""):
        a = [float(v) for v in re.findall(r"-?\d*\.?\d+(?:e-?\d+)?", args)]
        if nome == "translate":
            t = t.translate(a[0], a[1] if len(a) > 1 else 0)
        elif nome == "scale":
            t = t.scale(a[0], a[1] if len(a) > 1 else a[0])
        elif nome == "matrix":
            t = t.transform(Transform(*a))
        elif nome == "rotate":
            cx, cy = (a[1], a[2]) if len(a) == 3 else (0, 0)
            t = t.translate(cx, cy).rotate(math.radians(a[0])).translate(-cx, -cy)
        else:
            sys.exit(f"transformação não tratada: {nome}")
    return t


def desenhar(no, t, par_impar, caneta):
    t = t.transform(matriz(no.get("transform")))
    estilo = no.get("style", "").replace(" ", "")
    par_impar = par_impar or "evenodd" in (no.get("fill-rule") or "") + estilo
    if no.tag.removeprefix(SVG) in ("path", "rect", "circle", "ellipse", "polygon", "polyline", "line"):
        so = ET.Element(SVG + "svg")
        ET.SubElement(so, no.tag, {k: v for k, v in no.attrib.items() if k != "transform"})
        forma = pathops.Path(fillType=pathops.FillType.EVEN_ODD if par_impar else pathops.FillType.WINDING)
        SVGPath.fromstring(ET.tostring(so)).draw(TransformPen(forma.getPen(), t))
        forma.simplify(fix_winding=True)
        forma.draw(caneta)
    for filho in no:
        desenhar(filho, t, par_impar, caneta)


def desenho(arquivo, folga):
    raiz = ET.parse(arquivo).getroot()
    limpar(raiz)
    caixa = [float(v) for v in (raiz.get("viewBox") or f"0 0 {raiz.get('width')} {raiz.get('height')}".replace("px", "")).split()]
    x, y, largura, altura = caixa
    escala = 1000 * (1 - 2 * folga) / max(largura, altura)
    base = Transform().translate(1000 * folga, 1000 * (1 - folga)).scale(escala, -escala).translate(-x, -y)
    caneta = T2CharStringPen(1000, None)
    desenhar(raiz, base, False, caneta)
    return caneta.getCharString()


def vazio():
    return T2CharStringPen(1000, None).getCharString()


def achar(estilo, pasta, nomes):
    if estilo == "fluent":
        lugares = [pasta / f"{nomes}_{n}_regular.svg" for n in (20, 24, 16)]
    elif estilo == "adwaita":
        lugares = [a for n in nomes.split() for a in sorted(pasta.glob(f"*/{n}-symbolic.svg"))]
    else:
        lugares = [pasta / cat / tam / f"{n}{suf}.svg"
                   for n in nomes.split() for suf in ("-symbolic", "")
                   for cat in ("actions", "status", "devices", "places", "apps", "preferences", "emblems", "categories", "applets")
                   for tam in ("22", "16", "24", "32")]
    return next((c for c in lugares if c.is_file()), None)


def montar(estilo, familia, pasta, fluent, mapa, coluna, folga):
    nomes = sorted(mapa)
    glifos = [".notdef"] + [f"c{ord(c)}" for c in LETRAS] + [f"i_{n}" for n in nomes]
    letras = {ord(c): f"c{ord(c)}" for c in LETRAS}
    letras.update({0xE000 + i: f"i_{n}" for i, n in enumerate(nomes)})
    desenhos = {g: vazio() for g in glifos}
    faltas = []
    for n in nomes:
        arquivo = achar(estilo, pasta, mapa[n][coluna])
        borda = folga
        if not arquivo:
            faltas.append(n)
            arquivo, borda = achar("fluent", fluent, mapa[n][0]), 0
        if not arquivo:
            sys.exit(f"sem desenho para {n}")
        desenhos[f"i_{n}"] = desenho(arquivo, borda)
    fb = FontBuilder(1000, isTTF=False)
    fb.setupGlyphOrder(glifos)
    fb.setupCharacterMap(letras)
    ps = familia.replace(" ", "")
    fb.setupCFF(ps, {"FullName": familia}, desenhos, {})
    fb.setupHorizontalMetrics({g: (1000, 0) for g in glifos})
    fb.setupHorizontalHeader(ascent=1000, descent=0)
    fb.setupNameTable({"familyName": familia, "styleName": "Regular", "psName": ps})
    fb.setupOS2(sTypoAscender=1000, sTypoDescender=0, usWinAscent=1000, usWinDescent=0)
    fb.setupPost()
    regras = "\n".join("sub " + " ".join(f"c{ord(c)}" for c in n) + f" by i_{n};" for n in nomes)
    addOpenTypeFeaturesFromString(fb.font, "languagesystem DFLT dflt;\nlanguagesystem latn dflt;\nfeature liga {\n" + regras + "\n} liga;")
    destino = RAIZ / f"shell/assets/fontes/cx-{estilo}.otf"
    destino.parent.mkdir(parents=True, exist_ok=True)
    fb.save(destino)
    print(f"{familia}: {len(nomes)} símbolos, {len(faltas)} do Fluent: {' '.join(faltas)}")


if __name__ == "__main__":
    fluent, adwaita, breeze = (pathlib.Path(a) for a in sys.argv[1:4])
    mapa = json.loads((RAIZ / "design/icones.json").read_text())
    # A folga deixa o desenho do mesmo tamanho visual dos outros (o Adwaita vem sem margem).
    montar("fluent", "Cx Fluent", fluent, fluent, mapa, 0, 0)
    montar("adwaita", "Cx Adwaita", adwaita, fluent, mapa, 1, 0.08)
    montar("breeze", "Cx Breeze", breeze, fluent, mapa, 2, 0)
