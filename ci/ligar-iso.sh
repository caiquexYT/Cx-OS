#!/usr/bin/env bash
# No runner (com KVM): liga a ISO em BIOS (SeaBIOS) e em UEFI (OVMF), como CD e como pendrive (o que se faz
# num computador de verdade), e captura a tela ao vivo.
set -euo pipefail
D=$(realpath "${1:?pasta com a ISO}")
R="$D/resultado"
ISO=$(ls "$D"/*.iso)
cat "$R/SHA256SUMS" "$R/iso-tamanho.txt"

ligar() { # nome, opções de firmware...
  local nome=$1 m=/tmp/cx-mon-$1
  shift
  local midia=(-cdrom "$ISO" -boot d)
  [[ $nome == pendrive* ]] && midia=(-device qemu-xhci -drive "id=pen,file=$ISO,format=raw,if=none,readonly=on" -device "usb-storage,drive=pen,bootindex=1")
  qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 "$@" "${midia[@]}" \
    -vga none -device virtio-gpu-pci,xres=1920,yres=1080 -nic user,model=virtio-net-pci \
    -display none -serial "file:$R/$nome-serial.log" \
    -monitor "unix:$m,server,nowait" -daemonize -pidfile "$m.pid"
  for t in 40 80 150; do
    sleep $((t - ${antes:-0})); antes=$t
    echo "screendump $R/$nome-$t.png -f png" | socat - "UNIX-CONNECT:$m" >/dev/null
    sleep 1
  done
  unset antes
  kill "$(cat "$m.pid")" || true
}

ligar bios
cp /usr/share/OVMF/OVMF_VARS_4M.fd /tmp/ovmf-vars.fd
UEFI=(-machine q35 -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd
  -drive if=pflash,format=raw,file=/tmp/ovmf-vars.fd)
ligar uefi "${UEFI[@]}"
ligar pendrive-bios
cp /usr/share/OVMF/OVMF_VARS_4M.fd /tmp/ovmf-vars.fd
ligar pendrive-uefi "${UEFI[@]}"

for png in "$R"/*.png; do
  convert "$png" -resize 960x540 -quality 60 "${png%.png}.jpg"
  echo "--- BASE64 $(basename "${png%.png}")"; base64 -w 120 "${png%.png}.jpg"; echo "--- FIM-BASE64"
done
