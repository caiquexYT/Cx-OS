#!/usr/bin/env bash
# No runner (com KVM): liga a imagem do Cx OS e captura cada tela quando a VM avisa "CX-FOTO nome".
set -euo pipefail
D=$(realpath "${1:?pasta com root.img}")
R="$D/resultado/telas"; mkdir -p "$R"
M=/tmp/cx-mon-fotos; S="$R/serial.log"
qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 -snapshot \
  -kernel "$D/vmlinuz-linux" -initrd "$D/initramfs-linux.img" -append "root=/dev/vda rw console=tty0" \
  -drive "file=$D/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1920,yres=1080 \
  -nic user,model=virtio-net-pci -display none -serial "file:$S" \
  -monitor "unix:$M,server,nowait" -daemonize -pidfile "$M.pid"
feitas=0
for _ in $(seq 600); do
  total=$(grep -c '^CX-FOTO ' "$S" 2>/dev/null || true)
  if [ "${total:-0}" -gt "$feitas" ]; then
    feitas=$((feitas + 1))
    nome=$(grep '^CX-FOTO ' "$S" | sed -n "${feitas}p" | awk '{print $2}' | tr -cd 'a-z')
    sleep 5  # a animação de abertura termina
    echo "screendump $R/$nome.png -f png" | socat - "UNIX-CONNECT:$M" >/dev/null
    continue
  fi
  grep -qE '^CX-(FIM|SEM-SHELL|TIMEOUT)' "$S" 2>/dev/null && break
  sleep 1
done
kill "$(cat "$M.pid")" || true
cat "$S"
for png in "$R"/*.png; do
  convert "$png" -resize 960x540 -quality 60 "${png%.png}.jpg"
  echo "--- BASE64 $(basename "${png%.png}")"; base64 -w 120 "${png%.png}.jpg"; echo "--- FIM-BASE64"
done
grep -q CX-FIM "$S"
