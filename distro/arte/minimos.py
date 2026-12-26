#!/usr/bin/env python3
# Papéis de parede mínimos do Cx OS (preto e grafite), desenho próprio, sem imagem de terceiros.
# Uso, na raiz do repositório: python3 distro/arte/minimos.py
import math

from PIL import Image, ImageDraw, ImageFilter

L, A = 3840, 2160  # 4K; o Cx OS reduz para a tela
PASTA = "shell/assets"


def fundo(topo, base):
    faixa = Image.new("L", (1, A))
    faixa.putdata([round(topo + (base - topo) * y / (A - 1)) for y in range(A)])
    return faixa.resize((L, A))


def salvar(img, nome):
    img.convert("RGB").save(f"{PASTA}/{nome}.webp", quality=90, method=6)


def orbita():
    """Um planeta escuro com um anel fino, como o símbolo, baixo e à direita."""
    img = fundo(9, 16)
    d = ImageDraw.Draw(img)
    cx, cy, r = L * 0.68, A * 0.62, A * 0.24
    brilho = Image.new("L", (L, A), 0)
    ImageDraw.Draw(brilho).ellipse((cx - r * 1.04, cy - r * 1.04, cx + r * 1.04, cy + r * 0.9), fill=70)
    img.paste(58, mask=brilho.filter(ImageFilter.GaussianBlur(60)))
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=13)
    anel = Image.new("L", (L, A), 0)
    ImageDraw.Draw(anel).ellipse((cx - r * 1.9, cy - r * 0.5, cx + r * 1.9, cy + r * 0.5), outline=255, width=5)
    anel = anel.rotate(14, center=(cx, cy), resample=Image.BICUBIC)
    # A metade de trás do anel some atrás do planeta.
    atras = Image.new("L", (L, A), 0)
    ImageDraw.Draw(atras).pieslice((cx - r, cy - r, cx + r, cy + r), 180 - 14, 360 - 14, fill=255)
    anel.paste(0, mask=atras)
    img.paste(120, mask=anel)
    return img


def dunas():
    """Camadas de curvas largas, cada uma um tom."""
    img = fundo(8, 14)
    d = ImageDraw.Draw(img)
    for i, tom in enumerate((20, 17, 14, 11, 9)):
        base = A * (0.52 + 0.11 * i)
        pontos = [(x, base + math.sin(x / L * math.pi * (1.2 + 0.35 * i) + i * 1.9) * A * 0.07) for x in range(0, L + 16, 16)]
        d.polygon(pontos + [(L, A), (0, A)], fill=tom)
        d.line(pontos, fill=tom + 14, width=3)
    return img


def horizonte():
    """Uma linha de luz baixa, como o começo do dia visto de longe."""
    img = fundo(7, 12)
    luz = Image.new("L", (L // 4, A // 4), 0)
    d = ImageDraw.Draw(luz)
    d.ellipse((L // 16, A // 4 * 0.70, L // 4 - L // 16, A // 4 * 0.86), fill=120)
    luz = luz.filter(ImageFilter.GaussianBlur(28)).resize((L, A), Image.BICUBIC)
    img.paste(96, mask=luz)
    ImageDraw.Draw(img).rectangle((0, round(A * 0.78), L, A), fill=9)
    ImageDraw.Draw(img).line((0, round(A * 0.78), L, round(A * 0.78)), fill=42, width=2)
    return img


def pontos():
    """Uma grade de pontos que se apaga para as bordas."""
    img = fundo(11, 11)
    d = ImageDraw.Draw(img)
    for y in range(60, A, 72):
        for x in range(60, L, 72):
            dist = math.hypot((x - L / 2) / (L / 2), (y - A / 2) / (A / 2))
            tom = round(11 + 65 * max(0.0, 1 - dist))
            d.ellipse((x - 3, y - 3, x + 3, y + 3), fill=tom)
    return img


for nome, desenho in (("orbita", orbita), ("dunas", dunas), ("horizonte", horizonte), ("pontos", pontos)):
    salvar(desenho(), nome)
    print(nome)
