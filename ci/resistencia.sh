#!/usr/bin/env bash
# No runner (com KVM): liga a imagem de teste com a memória pedida e deixa o desktop sendo usado por horas.
set -euo pipefail
D=$(realpath "${1:?pasta com root.img}"); MEM=${2:?memória em MiB}; MIN=${3:?minutos}
R="$D/resultado"; mkdir -p "$R"; S="$R/serial.log"; M=/tmp/cx-mon-res
qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m "$MEM" -snapshot \
  -kernel "$D/vmlinuz-linux" -initrd "$D/initramfs-linux.img" -append "root=/dev/vda rw console=tty0 cx.${CHAVE:-resistencia}=$MIN ${EXTRA:-}" \
  -drive "file=$D/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1920,yres=1080 \
  -nic user,model=virtio-net-pci -display none -serial "file:$S" \
  -audiodev none,id=som -device intel-hda -device hda-duplex,audiodev=som \
  -monitor "unix:$M,server,nowait" -daemonize -pidfile "$M.pid"
linhas=0
limite=$(($(date +%s) + (MIN + 25) * 60))
while [ "$(date +%s)" -lt "$limite" ]; do
  sleep 60
  total=$(wc -l <"$S")
  head -n "$total" "$S" | tail -n +$((linhas + 1)) | tr -d '\r' | grep -aE '^(AM,|REPOUSO|SOBROU|ERRO|CICLO|ABRIU|ACORDA|TIMER|memoria_total)' || true
  linhas=$total
  grep -aq '^CX-FIM' "$S" && break
  kill -0 "$(cat "$M.pid")" 2>/dev/null || break
done
echo "screendump $R/fim.png -f png" | socat - "UNIX-CONNECT:$M" >/dev/null || true
sleep 3
kill "$(cat "$M.pid")" 2>/dev/null || true
echo "=== resumo ($MEM MiB, $MIN min)"
tr -d '\r' <"$S" | grep -a '^REPOUSO' || true
tr -d '\r' <"$S" | sed -n '/^--- avisos da interface/,/^CX-FIM/p'
echo "=== fim do log da VM"; tail -40 "$S" | tr -d '\r'
[ -f "$R/fim.png" ] && { convert "$R/fim.png" -resize 960x540 -quality 60 "$R/fim.jpg"; echo "--- BASE64 fim"; base64 -w 120 "$R/fim.jpg"; echo "--- FIM-BASE64"; }
grep -aq '^CX-FIM' "$S" || { echo "ERRO o teste não chegou ao fim"; exit 1; }
! grep -aqE '^ERRO (a interface caiu|a barra)' "$S"
