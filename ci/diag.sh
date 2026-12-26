# Temporário: por que a gravação de área e os últimos momentos falharam, e a tela depois de suspender.
# shellcheck disable=SC2154
diag() { tecla meta_l-ctrl-alt-comma 4; }
sleep 20; tecla meta_l-e 8
tecla meta_l-shift-r 4; usar arrastar 200 200 1000 700; tecla ret 6; diag
tecla meta_l-alt-m 4; diag
tecla meta_l-shift-r 12; diag
tecla meta_l-ctrl-alt-5 20; diag; tecla meta_l-alt-g 10; diag; tecla meta_l-ctrl-alt-5 4
tecla meta_l-ctrl-alt-6 8
tecla meta_l-ctrl-alt-v 15; monitor "system_wakeup"; sleep 30; foto d1-acordou
digitar teste123; tecla ret 8; foto d2-destravado; diag
tecla meta_l-ctrl-alt-f 2; esperar '^CX-FIM' 120 || true
grep -a -E "OCR|^DIAG|ACORDOU" "$S"; sed -n '/^DIAG/,/^CX-DIAG/p' "$S"; grep -a -A80 -- '--- log do shell' "$S" || true
for f in "$R"/d*.png; do convert "$f" -resize 960x540 -quality 70 "${f%.png}.jpg"; echo "--- BASE64 $(basename "${f%.png}")"; base64 -w 120 "${f%.png}.jpg"; echo "--- FIM-BASE64"; done
