# Temporário: placa virtio prova o wf-recorder; placa qxl prova a tela depois de suspender.
# shellcheck disable=SC2154
sleep 20
case ${GPU:-virtio} in
  virtio*) tecla meta_l-ctrl-alt-dot 5; esperar '^CX-PROVAS' 200 || true; grep -a -A4 -E "^PROVA" "$S" ;;
  qxl*) tecla meta_l-e 8; foto d0-antes; tecla meta_l-ctrl-alt-v 15; monitor "system_wakeup"; sleep 30; foto d1-acordou
    digitar teste123; tecla ret 8; foto d2-destravado; tecla meta_l-ctrl-alt-comma 6
    grep -a -E "ACORDOU|^DIAG|dpms|^Monitor" "$S" ;;
esac
for f in "$R"/d*.png; do [ -e "$f" ] || continue; convert "$f" -resize 960x540 -quality 70 "${f%.png}.jpg"; echo "--- BASE64 $(basename "${f%.png}")"; base64 -w 120 "${f%.png}.jpg"; echo "--- FIM-BASE64"; done
