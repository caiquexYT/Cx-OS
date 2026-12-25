# Papel de parede padrão (preto) e a tela de ligar. Desenhos próprios, em formas chapadas.
# Uso (na raiz do repositório): python3 distro/arte/papel-preto.py SIMBOLO_BRANCO_256.png
import math
import sys

from PIL import Image, ImageDraw

L, A, S = 2560, 1440, 2
img = Image.new("RGB", (L * S, A * S), (11, 12, 15))
d = ImageDraw.Draw(img)
# Três serras suaves, cada uma um pouco mais clara, só no terço de baixo.
for base, amp, fase, comprimento, cor in ((0.74, 60, 0.4, 1500, (16, 17, 21)), (0.83, 70, 2.3, 1150, (20, 21, 26)), (0.92, 45, 4.1, 900, (25, 26, 32))):
    pontos = [(x * S, (A * base - amp * math.sin(x / comprimento * 2 * math.pi + fase) - amp * 0.35 * math.sin(x / (comprimento * 0.43) * 2 * math.pi + fase * 2)) * S) for x in range(0, L + 8, 8)]
    d.polygon(pontos + [(L * S, A * S), (0, A * S)], fill=cor)
img.resize((L, A), Image.LANCZOS).save("shell/assets/wallpaper.webp", quality=92, method=6)

boot = Image.new("RGB", (1920, 1080), (0, 0, 0))
marca = Image.open(sys.argv[1]).convert("RGBA").resize((128, 128), Image.LANCZOS)
boot.paste(marca, ((1920 - 128) // 2, 150), marca)
boot.save("shell/assets/boot.png", optimize=True)
