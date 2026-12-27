#!/usr/bin/env bash
# No runner (com KVM): liga a imagem com a interface leve e usa o desktop pelo teclado e pelo mouse,
# como uma pessoa faria, guardando uma captura depois de cada passo.
set -euo pipefail
D=$(realpath "${1:?pasta com root.img}")
R="$D/resultado/desktop"; mkdir -p "$R"
M=/tmp/cx-mon-leve; Q=/tmp/cx-qmp-leve; V=/tmp/cx-qmp-video; S="$R/serial.log"
AQUI=$(dirname "$(realpath "$0")")
truncate -s 64M /tmp/cx-pen.img; mkfs.vfat -n PENDRIVE /tmp/cx-pen.img >/dev/null # o pendrive do ci/real.sh
qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 -snapshot \
  -kernel "$D/vmlinuz-linux" -initrd "$D/initramfs-linux.img" -append "root=/dev/vda rw console=tty0" \
  -drive "file=$D/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1920,yres=1080 \
  -nic user,model=virtio-net-pci -display none -serial "file:$S" \
  -device virtio-tablet-pci -device qemu-xhci,id=xhci -qmp "unix:$Q,server,nowait" \
  -audiodev wav,id=som,path=/tmp/cx-som.wav -device intel-hda -device hda-duplex,audiodev=som \
  -rtc base=2026-12-25T15:00:00 \
  -monitor "unix:$M,server,nowait" -qmp "unix:$V,server,nowait" -daemonize -pidfile "$M.pid"

esperar() { for _ in $(seq "$2"); do grep -qE "$1" "$S" 2>/dev/null && return 0; sleep 2; done; echo "faltou: $1"; return 1; }
monitor() { echo "$1" | socat - "UNIX-CONNECT:$M" >/dev/null; }
tecla() { monitor "sendkey $1 60"; sleep "${2:-3}"; }
foto() { monitor "screendump $R/$1.png -f png"; sleep 1; }
digitar() { local i; for ((i = 0; i < ${#1}; i++)); do tecla "${1:i:1}" 0.3; done; }
usar() { python3 -I "$AQUI/entrada.py" "$Q" "$@"; sleep 3; }

falhou=0
esperar '^CX-PRONTO' 150 || falhou=1
# O QEMU entrega os botões ao último mouse ativado; garantir que seja o tablet (posição absoluta).
ratos=$(echo "info mice" | socat - "UNIX-CONNECT:$M" | tr -d '\r'); echo "$ratos"
tablet=$(echo "$ratos" | sed -n 's/.*Mouse #\([0-9]*\):.*Tablet.*/\1/p' | head -1)
falhou=0
esperar '^CX-PRONTO' 150 || falhou=1
sleep 5; tecla meta_l-ctrl-alt-9 1
esperar 'SONDA FOTO1' 30 || true; tecla meta_l-l 4; foto 01-super-l; digitar teste123; tecla ret 4; foto 01b-destravado
esperar 'SONDA FOTO2' 60 || true; foto 02-ipc-sem-digital; usar mover 960 600 || true; foto 02b-ipc-depois-do-mouse; digitar teste123; tecla ret 4; foto 02c-depois-da-senha
esperar 'SONDA FOTO3' 90 || true; foto 03-ipc-com-digital
esperar 'SONDA FOTO4' 30 || true; foto 04-dedo-errado
esperar 'SONDA FOTO5' 30 || true; foto 05-dedo-certo
esperar 'SONDA SONDA-FIM' 60 || true
echo "--- serial"; grep -a "SONDA\|WARN\|ERROR\|rror\|lock\|Lock\|pam" "$S" | tr -d '\r' | tail -150
for p in "$R"/*.png; do convert "$p" -resize 640x360 -quality 55 "${p%.png}.jpg"; echo "--- BASE64 $(basename "${p%.png}")"; base64 -w 120 "${p%.png}.jpg"; echo "--- FIM-BASE64"; done
