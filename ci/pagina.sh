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
sleep 30; canto; foto 01-area
tecla meta_l 5; foto 02-menu; tecla esc 2
tecla meta_l 3; digitar tela; sleep 2; foto 03-busca; tecla esc 2
cena arquivos 10; tecla meta_l-left 4; cena texto 10; tecla meta_l-right 4; canto; foto 04-janelas
tecla meta_l 5; canto; foto 00-inicio; tecla esc 3
cena writer 35; tecla meta_l-up 5; canto; foto 05-writer
usar baixar alt tocar tab; sleep 1; foto 06-alttab; usar soltar alt
tecla meta_l-tab 4; foto 07-visao; tecla esc 3
cena fechar 6
tecla meta_l-a 4; canto; foto 08-rapidas; tecla esc 3
cena avisos 12; tecla meta_l-n 4; canto; foto 09-avisos; tecla esc 3
tecla meta_l-c 6; canto; foto 10-modelos; tecla esc 3
cena editor 7; canto; foto 11-editor; tecla esc 2; tecla esc 3
cena claro 14; canto; foto 12-claro
tecla meta_l 5; foto 13-claro-menu; tecla esc 3
cena orbita 14; canto; foto 14-orbita
cena padrao 10
cena sistema 7; canto; foto 15-ajustes-sistema
cena aparencia 5; foto 16-ajustes-aparencia
cena historico 5; foto 17-ajustes-historico
cena atalhos 5; foto 18-ajustes-atalhos
cena atualizacoes 8; foto 18b-ajustes-atualizacoes
tecla alt-f4 4
tecla meta_l-shift-s 4; foto 19-captura-escolha; tecla esc 3
cena arquivos 10; tecla meta_l-print 5; sleep 8; cena editar-captura 8; canto; foto 20-captura-editor
tecla esc 3; tecla alt-f4 3; cena fechar 5
cena compat 8; canto; foto 21-este-computador; tecla alt-f4 3; tecla esc 3
cena exe 8; canto; foto 22-programa-windows; tecla alt-f4 3; tecla esc 3
cena bloqueio 10; canto; foto 23-bloqueio

kill "$(cat "$M.pid")" || true
grep -a '^CENA\|^CX-' "$S" | head -80 || true
for png in "$R"/*.png; do
  jpg="${png%.png}.jpg"; convert "$png" -quality 90 "$jpg"
  echo "--- BASE64 $(basename "${png%.png}")"; base64 -w 4000 "$jpg"; echo "--- FIM-BASE64"
done
