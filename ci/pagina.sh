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
  -qmp "unix:/tmp/cx-qmp-rec,server,nowait" \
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
letras=(a b c d e f g h i q r s t u v w x y o)
nomes=(arquivos texto writer fechar avisos editor claro orbita padrao sistema aparencia historico atalhos editar-captura compat exe bloqueio atualizacoes visual)
cena() { local i; for i in "${!nomes[@]}"; do [ "${nomes[$i]}" = "$1" ] && { tecla "meta_l-ctrl-alt-shift-${letras[$i]}" "${2:-5}"; return; }; done; echo "cena desconhecida: $1"; return 1; }
canto() { usar mover 1919 640; }

for _ in $(seq 150); do grep -q '^CX-PRONTO' "$S" 2>/dev/null && break; sleep 2; done
ratos=$(echo "info mice" | socat - "UNIX-CONNECT:$M" | tr -d '\r')
tablet=$(echo "$ratos" | sed -n 's/.*Mouse #\([0-9]*\):.*Tablet.*/\1/p' | head -1)
[ -n "$tablet" ] && monitor "mouse_set $tablet"
sleep 30; canto
# Demonstração animada: grava a tela enquanto o Cx OS é usado pelo teclado.
G=/tmp/cx-tour; mkdir -p "$G"
sed 's/^INTERVALO = 0.25/INTERVALO = 0.1/' "$AQUI/gravar.py" >/tmp/gravar-rapido.py
python3 /tmp/gravar-rapido.py /tmp/cx-qmp-rec "$G" & GRAVADOR=$!
sleep 2
tecla meta_l 1.2; digitar arq; sleep 1; tecla ret 2.5; tecla meta_l-left 1.5
cena texto 3; tecla meta_l-right 2
usar baixar alt tocar tab; usar soltar alt
cena fechar 2
tecla meta_l-a 2; tecla esc 1
tecla meta_l-c 2.5; tecla esc 1
cena claro 4; tecla meta_l 2; tecla esc 1
cena orbita 3.5
cena padrao 3
tecla meta_l-l 3; digitar teste123; tecla ret 3
touch "$G/parar"; wait "$GRAVADOR"
corte="fps=10,scale=1280:-2:flags=lanczos"
ffmpeg -loglevel error -y -f concat -safe 0 -i "$G/lista.txt" -vf "$corte,format=yuv420p" -c:v libx264 -preset slow -crf 25 -movflags +faststart "$R/tour.mp4"
ffmpeg -loglevel error -y -f concat -safe 0 -i "$G/lista.txt" -vf "$corte" -c:v libwebp_anim -q:v 72 -compression_level 6 -loop 0 "$R/tour.webp"
ls -l "$R"/tour.*
# Três visuais diferentes, cada um com o menu aberto.
for n in 1 2 3; do cena visual 14; canto; tecla meta_l 5; foto "30-visual-$n"; tecla esc 3; done
for v in tour.mp4 tour.webp; do echo "--- BASE64 ${v/./-}"; base64 -w 4000 "$R/$v"; echo "--- FIM-BASE64"; done

kill "$(cat "$M.pid")" || true
grep -a '^CENA\|^CX-' "$S" | head -80 || true
for png in "$R"/*.png; do
  jpg="${png%.png}.jpg"; convert "$png" -quality 90 "$jpg"
  echo "--- BASE64 $(basename "${png%.png}")"; base64 -w 4000 "$jpg"; echo "--- FIM-BASE64"
done
