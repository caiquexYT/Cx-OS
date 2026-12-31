#!/usr/bin/env bash
# No runner (com KVM): liga a imagem de teste, confere os aceites das camadas 1 e 2 da personalização
# pela porta serial (ci/personalizacao-dentro.py) e guarda as telas.
set -euo pipefail
D=$(realpath "${1:?pasta com root.img}")
R="$D/resultado/personalizacao"; mkdir -p "$R"
M=/tmp/cx-mon-pers; P=/tmp/cx-serial-pers
AQUI=$(dirname "$(realpath "$0")")
# Data da VM: sempre uma sexta-feira (o painel do relógio muda de lugar com o nome do dia) e depois de hoje,
# porque o systemd adianta um relógio anterior à data em que ele mesmo foi montado.
SEXTA=$(date -u -d 'next friday' +%F)T15:00:00
qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 -snapshot \
  -kernel "$D/vmlinuz-linux" -initrd "$D/initramfs-linux.img" -append "root=/dev/vda rw console=tty0 console=ttyS0 cx.personalizacao=1" \
  -drive "file=$D/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1920,yres=1080 \
  -nic user,model=virtio-net-pci -display none -serial "unix:$P,server,nowait" -device virtio-tablet-pci \
  -rtc base="$SEXTA" -monitor "unix:$M,server,nowait" -daemonize -pidfile "$M.pid"

monitor() { echo "$1" | socat - "UNIX-CONNECT:$M" >/dev/null; }
foto() { sleep 1; monitor "screendump $R/$1.png -f png"; sleep 1; }
serial() { python3 -I "$AQUI/serial.py" "$P" teste123 "$@" 2>&1 | tee -a "$R/resultado.txt"; }
etapa() { serial "cx-pers $1" || echo "FALHOU etapa $1: a máquina não respondeu" | tee -a "$R/resultado.txt"; }

etapa inicio;           foto 01-area
etapa separacao;        foto 02-depois-da-migracao
etapa reversao-mudar;   foto 03-historico
etapa reversao-voltar;  foto 04-historico-restaurado
etapa tecla-antes;      foto 05-antes-do-atalho; monitor "sendkey meta_l-ctrl-z"; sleep 4; foto 06-depois-do-atalho
etapa tecla-depois
etapa seguro-preparar
etapa seguro-esperar;   foto 07-modo-seguro
monitor "sendkey spc"; sleep 10 # Espaço no botão "Voltar à última que funcionou"
etapa seguro-depois;    foto 08-depois-do-modo-seguro
etapa contraste;        foto 09-recusa-de-contraste
etapa recusas;          foto 10-arquivos-recusados
etapa comp-exemplo;     foto 11-componente-na-barra
etapa comp-limites;     foto 12-componentes-pausados
etapa comp-tela;        foto 13-pagina-componentes
etapa tema-arquivo;     foto 14-tema-aplicado
etapa tema-desfazer
etapa api-script
etapa dev-ligar
echo "--- avisos da interface"
serial "qs -p /etc/xdg/quickshell/cxos/cx.qml log 2>&1 | grep -E 'WARN|ERROR' | tail -60" || true
kill "$(cat "$M.pid")" || true

# As telas vão também no registro, para quem não alcança os artefatos.
for f in "$R"/*.png; do
  echo "--- FOTO $(basename "${f%.png}")"; convert "$f" -resize 1280x -quality 72 jpg:- | base64 -w 120; echo "--- FIM-FOTO"
done
echo "--- resumo"
# O terminal da VM põe códigos antes da primeira linha de cada comando: pegar só a partir da palavra.
grep -oE '(PASSOU|FALHOU) .*' "$R/resultado.txt" | tee "$R/resumo.txt"
if grep -q '^FALHOU' "$R/resumo.txt"; then exit 1; fi
# Uma etapa que morre sem dizer nada também reprova.
test "$(grep -c '^PASSOU' "$R/resumo.txt")" -ge 75
