#!/usr/bin/env bash
# Só no ramo de fotos: liga a imagem numa VM 1600x900 e fotografa as telas da página do projeto.
set -euo pipefail
D=$(realpath "${1:?pasta com root.img}")
R="$D/resultado/pagina"; mkdir -p "$R"
M=/tmp/cx-mon-pag; Q=/tmp/cx-qmp-pag; S="$R/serial.log"
AQUI=$(dirname "$(realpath "$0")")
truncate -s 40G "$D/extra.img" # um segundo disco vazio, como o de um computador comum
qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -m 6144 -snapshot \
  -kernel "$D/vmlinuz-linux" -initrd "$D/initramfs-linux.img" -append "root=/dev/vda rw console=tty0" \
  -drive "file=$D/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1600,yres=900 \
  -nic user,model=virtio-net-pci -display none -serial "file:$S" \
  -device virtio-tablet-pci -device qemu-xhci,id=xhci -qmp "unix:$Q,server,nowait" \
  -rtc base=2026-12-31T13:12:00 \
  -drive "file=$D/extra.img,format=raw,if=virtio" \
  -audiodev none,id=som -device intel-hda -device hda-duplex,audiodev=som \
  -monitor "unix:$M,server,nowait" -daemonize -pidfile "$M.pid"

monitor() { echo "$1" | socat - "UNIX-CONNECT:$M" >/dev/null; }
tecla() { monitor "sendkey $1 60"; sleep "${2:-3}"; }
foto() { monitor "screendump $R/$1.png -f png"; sleep 1; echo "foto $1"; }
digitar() { local i; for ((i = 0; i < ${#1}; i++)); do tecla "${1:i:1}" 0.3; done; }
# entrada.py fala em 1920x1080; a tela aqui é 1600x900 (fator 1,2).
usar() { python3 -I "$AQUI/entrada.py" "$Q" "$@"; sleep 2; }
letras=(a b c d e f g h i q r s t u v w x y)
nomes=(arquivos texto writer fechar avisos editor claro orbita padrao sistema aparencia historico atalhos editar-captura compat exe bloqueio atualizacoes)
cena() { local i; for i in "${!nomes[@]}"; do [ "${nomes[$i]}" = "$1" ] && { tecla "meta_l-ctrl-alt-shift-${letras[$i]}" "${2:-5}"; return; }; done; echo "cena desconhecida: $1"; return 1; }
canto() { usar mover 1919 640; }

for _ in $(seq 150); do grep -q '^CX-PRONTO' "$S" 2>/dev/null && break; sleep 2; done
ratos=$(echo "info mice" | socat - "UNIX-CONNECT:$M" | tr -d '\r')
tablet=$(echo "$ratos" | sed -n 's/.*Mouse #\([0-9]*\):.*Tablet.*/\1/p' | head -1)
[ -n "$tablet" ] && monitor "mouse_set $tablet"
sleep 30; canto
# Só os avisos: um é o aviso de verdade da captura de tela, o outro um lembrete de exemplo.
tecla meta_l-print 8; cena avisos 12; tecla meta_l-n 4; canto; foto 09-avisos; tecla esc 3

kill "$(cat "$M.pid")" || true
grep -a '^CENA\|^CX-' "$S" | head -80 || true
for png in "$R"/*.png; do
  jpg="${png%.png}.jpg"; convert "$png" -quality 90 "$jpg"
  echo "--- BASE64 $(basename "${png%.png}")"; base64 -w 4000 "$jpg"; echo "--- FIM-BASE64"
done
