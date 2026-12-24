#!/usr/bin/env bash
# No runner (com KVM): liga a imagem com a interface leve e usa o desktop só pelo teclado, como uma
# pessoa faria, guardando uma captura depois de cada passo.
set -euo pipefail
D=$(realpath "${1:?pasta com root.img}")
R="$D/resultado/desktop"; mkdir -p "$R"
M=/tmp/cx-mon-leve; S="$R/serial.log"
qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 -snapshot \
  -kernel "$D/vmlinuz-linux" -initrd "$D/initramfs-linux.img" -append "root=/dev/vda rw console=tty0" \
  -drive "file=$D/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1920,yres=1080 \
  -nic user,model=virtio-net-pci -display none -serial "file:$S" \
  -monitor "unix:$M,server,nowait" -daemonize -pidfile "$M.pid"

esperar() { for _ in $(seq "$2"); do grep -qE "$1" "$S" 2>/dev/null && return 0; sleep 2; done; echo "faltou: $1"; return 1; }
monitor() { echo "$1" | socat - "UNIX-CONNECT:$M" >/dev/null; }
tecla() { monitor "sendkey $1 60"; sleep "${2:-3}"; }
foto() { monitor "screendump $R/$1.png -f png"; sleep 1; }
digitar() { local i; for ((i = 0; i < ${#1}; i++)); do tecla "${1:i:1}" 0.3; done; }

falhou=0
esperar '^CX-PRONTO' 150 || falhou=1
foto 01-area
tecla meta_l 5;    foto 02-menu
digitar mouse;     sleep 2; foto 03-busca
tecla ret 8;       foto 04-editor
tecla meta_l-e 8;  foto 05-arquivos
tecla meta_l-left; foto 06-encaixe
tecla meta_l-up;   foto 07-maximizada
tecla meta_l-d 4;  foto 08-mostrar-area
tecla meta_l-d 4;  foto 09-restauradas
tecla alt-f4 4;    foto 10-fechada
tecla alt-f4 4
tecla meta_l-n 3;  foto 11-notificacao
tecla meta_l-l 4;  foto 12-bloqueio
digitar errada;    tecla ret 4; foto 13-senha-errada
digitar teste123;  tecla ret 4; foto 14-destravada
# Os dez apps: abre pelo menu, espera, captura e fecha.
n=15
for app in firefox writer thunar mousepad foot image document calculator mpv archive; do
  tecla meta_l 3; digitar "$app"; sleep 1; tecla ret 20; foto "$n-app-$app"; tecla alt-f4 5
  n=$((n + 1))
done
esperar '^CX-FIM' 300 || falhou=1
kill "$(cat "$M.pid")" || true
cat "$S"
for png in "$R"/*.png; do
  convert "$png" -resize 960x540 -quality 60 "${png%.png}.jpg"
  echo "--- BASE64 $(basename "${png%.png}")"; base64 -w 120 "${png%.png}.jpg"; echo "--- FIM-BASE64"
done
exit $falhou
