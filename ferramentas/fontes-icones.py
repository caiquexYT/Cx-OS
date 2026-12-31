#!/usr/bin/env python3
"""Monta as fontes de símbolos do Cx OS (shell/assets/fontes/cx-fluent*.otf) com os desenhos do Fluent UI
System Icons. A interface escreve o nome do símbolo (ex.: "wifi"); a fonte troca pelo desenho.

Uso: fontes-icones.py FLUENT/icons   (pacote npm @fluentui/svg-icons 1.1.348, MIT)
Precisa de fontTools e skia-pathops. O mapa nome do símbolo -> ícone está em design/icones.json.
"""
import json
import pathlib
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


def desenho(arquivo):
    raiz = ET.parse(arquivo).getroot()
    x, y, largura, altura = (float(v) for v in raiz.get("viewBox").split())
    escala = 1000 / max(largura, altura)
    base = Transform().translate(0, 1000).scale(escala, -escala).translate(-x, -y)
    caneta = T2CharStringPen(1000, None)
    for e in raiz.iter():
        if e is raiz:
            continue
        # Os desenhos do Fluent são só caminhos: outra coisa quer dizer que este leitor não basta mais.
        if e.tag != SVG + "path" or e.get("transform"):
            sys.exit(f"{arquivo.name}: {e.tag} não tratado")
        regra = pathops.FillType.EVEN_ODD if e.get("fill-rule") == "evenodd" else pathops.FillType.WINDING
        forma = pathops.Path(fillType=regra)
        so = ET.Element(SVG + "svg")
        ET.SubElement(so, SVG + "path", d=e.get("d"))
        SVGPath.fromstring(ET.tostring(so)).draw(TransformPen(forma.getPen(), base))
        forma.simplify(fix_winding=True)
        forma.draw(caneta)
    return caneta.getCharString()


def achar(pasta, nome, estilos):
    lugares = [pasta / f"{nome}_{n}_{e}.svg" for e in estilos for n in (20, 24, 16)]
    return next((c for c in lugares if c.is_file()), None)


def montar(arquivo, familia, pasta, mapa, estilos):
    nomes = sorted(mapa)
    glifos = [".notdef"] + [f"c{ord(c)}" for c in LETRAS] + [f"i_{n}" for n in nomes]
    letras = {ord(c): f"c{ord(c)}" for c in LETRAS}
    letras.update({0xE000 + i: f"i_{n}" for i, n in enumerate(nomes)})
    desenhos = {g: T2CharStringPen(1000, None).getCharString() for g in glifos}
    for n in nomes:
        svg = achar(pasta, mapa[n], estilos)
        if not svg:
            sys.exit(f"sem desenho para {n}")
        desenhos[f"i_{n}"] = desenho(svg)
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
    destino = RAIZ / f"shell/assets/fontes/{arquivo}.otf"
    destino.parent.mkdir(parents=True, exist_ok=True)
    fb.save(destino)
    print(f"{familia}: {len(nomes)} símbolos")


if __name__ == "__main__":
    fluent = pathlib.Path(sys.argv[1])
    mapa = json.loads((RAIZ / "design/icones.json").read_text())
    montar("cx-fluent", "Cx Fluent", fluent, mapa, ["regular"])
    # "Símbolos preenchidos": o desenho cheio, e o normal quando o Fluent não tem o cheio.
    montar("cx-fluent-cheio", "Cx Fluent Cheio", fluent, mapa, ["filled", "regular"])
