#!/usr/bin/env bash
# Capturas do site em 1280, 500 e 360 px com o Chrome sem janela; falha se alguma página passar da largura.
# Cada captura sai no registro em JPG (base64), entre "--- FOTO nome" e "--- FIM-FOTO".
# Uso: capturas-site.sh PASTA-DO-SITE   (a pasta montada por site/gerar.py)
set -euo pipefail
S=$(realpath "$1")
O=$(mktemp -d)
falhas=0
(cd "$S" && exec python3 -m http.server 8765 >/dev/null 2>&1) &
servidor=$!
trap 'kill $servidor; rm -f "$S/_quadro.html"' EXIT
sleep 2
chrome() { google-chrome --headless=new --disable-gpu --hide-scrollbars --virtual-time-budget=5000 "$@" 2>/dev/null; }
quadro=http://localhost:8765/_quadro.html
for p in "$S"/[a-z]*.html; do
  n=$(basename "$p" .html)
  for w in 1280 500 360; do
    # A página dentro de um quadro da largura pedida: o Chrome sem janela não abre abaixo de 500 px.
    cat >"$S/_quadro.html" <<H
<!DOCTYPE html><body style="margin:0;background:#000"><iframe id="f" src="$n.html" style="border:0;display:block;width:${w}px;height:900px"></iframe>
<script>f.onload=()=>{const d=f.contentDocument.documentElement;f.style.height=d.scrollHeight+'px';document.title='M '+d.scrollHeight+' '+d.scrollWidth}</script>
H
    read -r _ h l < <(chrome --window-size=1300,900 --dump-dom "$quadro" | grep -o '<title>M [0-9]* [0-9]*' | sed 's/<title>//')
    echo "$n ${w}px: altura $h, largura do conteúdo $l"
    [ "$l" -le "$w" ] || { echo "FALHOU $n passa da largura em ${w}px"; falhas=$((falhas + 1)); }
    chrome --window-size=$((w > 500 ? w : 500)),"$h" --screenshot="$O/$n-$w.png" "$quadro"
    [ "$w" = 360 ] && continue # 360 px: só a conferência de largura e a da página inicial
    convert "$O/$n-$w.png" -crop "${w}x+0+0" +repage -quality 72 "$O/$n-$w.jpg"
  done
done
convert "$O/index-360.png" -crop 360x+0+0 +repage -quality 72 "$O/index-360.jpg"
for f in "$O"/*.jpg; do
  echo "--- FOTO $(basename "$f" .jpg)"
  base64 -w 200 "$f"
  echo "--- FIM-FOTO"
done
echo "capturas: $falhas falha(s)"
[ "$falhas" = 0 ]
