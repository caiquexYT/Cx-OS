#!/usr/bin/env bash
# No runner (com KVM): liga cada imagem N vezes, sem gravar nela, alternando os desktops na
# mesma máquina, e guarda serial, capturas de tela e tempos.
set -euo pipefail
O=$(realpath "${1:?pasta com shell/root.img e plasma/root.img}")
AQUI=$(dirname "$(realpath "$0")")
falhou=0
lscpu | grep -E 'Model name|^CPU\(s\)'
for n in $(seq "${EXECUCOES:-3}"); do
  for d in ${DESKTOPS:-shell plasma}; do
    D="$O/$d"; R="$D/resultado/execucao-$n"; mkdir -p "$R"
    M="/tmp/cx-mon-$d-$n"; T="/dev/shm/cx-$d-$n"  # as amostras da tela ficam na memória
    tecla=meta_l-a; [ "$d" = plasma ] && tecla=meta_l  # abre o menu; o tempo conta da tecla solta
    t0=$(date +%s.%N)
    qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 -snapshot \
      -kernel "$D/vmlinuz-linux" -initrd "$D/initramfs-linux.img" -append "root=/dev/vda rw console=tty0" \
      -drive "file=$D/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1920,yres=1080 \
      -nic user,model=virtio-net-pci -display none -serial "file:$R/serial.log" \
      -monitor "unix:$M,server,nowait" -daemonize -pidfile "$M.pid"
    python3 -I "$AQUI/tela.py" boot "$M" "$T" "$t0" || falhou=1
    for _ in $(seq 90); do grep -qE 'CX-(FIM|SEM-SHELL|TIMEOUT)' "$R/serial.log" 2>/dev/null && break; sleep 10; done
    echo "screendump $R/tela.png -f png" | socat - "UNIX-CONNECT:$M" >/dev/null || true
    sleep 3
    tela=$(python3 -I "$AQUI/tela.py" menu "$M" "$T" "$tecla" 2>&1) || falhou=1
    cp "$T/menu-frio.ppm" "$R/menu.ppm" 2>/dev/null || true
    rm -rf "$T"
    kill "$(cat "$M.pid")" || true
    echo "===== $d, execucao $n"; cat "$R/serial.log" || true
    echo "$tela" | tee "$R/tela.txt"
    # As capturas vão para o log em base64: é o único jeito de lê-las sem baixar o artefato.
    if [ "$n" = 1 ]; then
      for img in tela.png menu.ppm; do
        [ -s "$R/$img" ] || continue
        convert "$R/$img" -resize 960x540 -quality 60 "$R/${img%.*}.jpg"
        echo "--- BASE64 $d-${img%.*}"; base64 -w 120 "$R/${img%.*}.jpg"; echo "--- FIM-BASE64"
      done
    fi
    rm -f "$R/menu.ppm"
    grep -q CX-FIM "$R/serial.log" || falhou=1
  done
done
exit $falhou
