# Papel de parede padrão do Cx OS: amanhecer com serras em camadas. Desenho próprio, sem imagem de
# terceiros. Uso: python3 papel.py (grava papel.png, depois converter para shell/assets/wallpaper.webp).
import math, random
from PIL import Image, ImageDraw, ImageFilter
L, A, S = 2560, 1440, 2
random.seed(7)

def mistura(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))

def gradiente(paradas):
    g = Image.new('RGB', (1, A))
    for y in range(A):
        t = y / (A - 1)
        for (t0, c0), (t1, c1) in zip(paradas, paradas[1:]):
            if t0 <= t <= t1:
                g.putpixel((0, y), mistura(c0, c1, (t - t0) / (t1 - t0)))
                break
    return g.resize((L, A))

img = gradiente([(0, (38, 66, 140)), (0.34, (92, 134, 205)), (0.56, (188, 190, 226)), (0.68, (246, 196, 170)), (1, (250, 214, 180))])
# sol
halo = Image.new('L', (L, A), 0)
d = ImageDraw.Draw(halo)
cx, cy = int(L * 0.68), int(A * 0.56)
d.ellipse([cx - 260, cy - 260, cx + 260, cy + 260], fill=150)
halo = halo.filter(ImageFilter.GaussianBlur(120))
img.paste((255, 236, 205), (0, 0), halo)
ImageDraw.Draw(img).ellipse([cx - 92, cy - 92, cx + 92, cy + 92], fill=(255, 241, 218))

def serra(base, amp, rugos):
    pts = [base + random.uniform(-amp, amp) for _ in range(5)]
    passo = amp * 0.7
    for _ in range(8):
        novo = []
        for a, b in zip(pts, pts[1:]):
            novo += [a, (a + b) / 2 + random.uniform(-passo, passo)]
        novo.append(pts[-1])
        pts, passo = novo, passo * rugos
    return [(i * L * S / (len(pts) - 1), y * S) for i, y in enumerate(pts)]

camadas = [(0.63, 90, (164, 160, 205), (206, 176, 200)),
           (0.70, 100, (116, 128, 186), (170, 152, 190)),
           (0.78, 90, (76, 94, 158), (112, 112, 166)),
           (0.87, 80, (45, 63, 118), (66, 78, 132)),
           (0.95, 60, (24, 38, 80), (34, 48, 94))]
for base, amp, topo, baixo in camadas:
    contorno = serra(A * base, amp, 0.55)
    mascara = Image.new('L', (L * S, A * S), 0)
    ImageDraw.Draw(mascara).polygon(contorno + [(L * S, A * S), (0, A * S)], fill=255)
    mascara = mascara.resize((L, A), Image.LANCZOS)
    ini = int(min(y for _, y in contorno) / S)
    faixa = Image.new('RGB', (1, A), topo)
    for y in range(ini, A):
        faixa.putpixel((0, y), mistura(topo, baixo, min(1, (y - ini) / (A * 0.22))))
    img.paste(faixa.resize((L, A)), (0, 0), mascara)

img.save('papel.png')
img.resize((1920, 1080), Image.LANCZOS).save('papel-1080.png')
img.resize((1920, 1080), Image.LANCZOS).filter(ImageFilter.GaussianBlur(40)).save('papel-borrado.png')
