#!/usr/bin/env bash
# No runner (com KVM): liga a imagem N vezes, sem gravar nela, e guarda serial e captura de tela.
set -euo pipefail
O=$(realpath "${1:?pasta com root.img}")
falhou=0
for n in $(seq "${EXECUCOES:-3}"); do
  R="$O/resultado/execucao-$n"; mkdir -p "$R"
  qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 -snapshot \
    -kernel "$O/vmlinuz-linux" -initrd "$O/initramfs-linux.img" -append "root=/dev/vda rw console=tty0" \
    -drive "file=$O/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1920,yres=1080 \
    -nic user,model=virtio-net-pci -display none -serial "file:$R/serial.log" \
    -monitor "unix:/tmp/cx-mon-$n,server,nowait" -daemonize -pidfile "/tmp/cx-qemu-$n.pid"
  for _ in $(seq 90); do grep -qE 'CX-(FIM|SEM-SHELL|TIMEOUT)' "$R/serial.log" 2>/dev/null && break; sleep 10; done
  echo "screendump $R/tela.png -f png" | socat - "UNIX-CONNECT:/tmp/cx-mon-$n" >/dev/null || true
  sleep 3
  kill "$(cat "/tmp/cx-qemu-$n.pid")" || true
  echo "== execucao $n"; cat "$R/serial.log" || true
  # A tela vai para o log em base64: e o unico jeito de le-la sem baixar o artefato.
  if [ "$n" = 1 ] && [ -s "$R/tela.png" ]; then
    convert "$R/tela.png" -resize 960x540 -quality 60 "$R/tela.jpg"
    echo "--- TELA-BASE64"; base64 -w 120 "$R/tela.jpg"; echo "--- FIM-TELA"
  fi
  grep -q CX-FIM "$R/serial.log" || falhou=1
done
exit $falhou
