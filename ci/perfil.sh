#!/usr/bin/env bash
# No runner (com KVM): liga a imagem do Cx OS uma vez por variante e mostra a memória de cada uma.
set -euo pipefail
D=$(realpath "${1:?pasta com root.img}")
R="$D/resultado/perfil"; mkdir -p "$R"
for var in ${VARIANTES:-base so-hyprland sem-papel sem-fundo sem-moldura laco-basico tudo}; do
  S="$R/$var.log"
  qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 -snapshot \
    -kernel "$D/vmlinuz-linux" -initrd "$D/initramfs-linux.img" -append "root=/dev/vda rw console=tty0 cx.var=$var" \
    -drive "file=$D/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1920,yres=1080 \
    -nic user,model=virtio-net-pci -display none -serial "file:$S" -daemonize -pidfile "/tmp/cx-perfil.pid"
  for _ in $(seq 60); do grep -qE '^CX-(FIM|TIMEOUT)' "$S" 2>/dev/null && break; sleep 5; done
  kill "$(cat /tmp/cx-perfil.pid)" || true
  sleep 2
  echo "===== $var"; sed -n '/^variante:/,/^CX-FIM/p' "$S"
done
