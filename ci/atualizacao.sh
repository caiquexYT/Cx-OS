#!/usr/bin/env bash
# No runner (com KVM): liga o disco de teste (ci/atualizacao-disco.sh), confere os aceites da atualização
# pela porta serial (ci/atualizacao-dentro.py), digita a senha como a pessoa e guarda as telas.
set -euo pipefail
D=$(realpath "${1:?pasta com root.img}")
R="$D/resultado/atualizacao"; mkdir -p "$R"
M=/tmp/cx-mon-atu; P=/tmp/cx-serial-atu
AQUI=$(dirname "$(realpath "$0")")
qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 \
  -kernel "$D/vmlinuz-linux" -initrd "$D/initramfs-linux.img" -append "root=/dev/vda rootflags=subvol=@ rw console=tty0 console=ttyS0" \
  -drive "file=$D/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1920,yres=1080 \
  -nic user,model=virtio-net-pci -display none -serial "unix:$P,server,nowait" -device virtio-tablet-pci \
  -monitor "unix:$M,server,nowait" -daemonize -pidfile "$M.pid"

monitor() { echo "$1" | socat - "UNIX-CONNECT:$M" >/dev/null; }
foto() { sleep 1; monitor "screendump $R/$1.png -f png"; sleep 1; }
serial() { python3 -I "$AQUI/serial.py" "$P" teste123 "$@" 2>&1 | tee -a "$R/resultado.txt"; }
etapa() { serial "cx-atualiza $1" || echo "FALHOU etapa $1: a máquina não respondeu" | tee -a "$R/resultado.txt"; }
senha() { # depois de "Atualizar agora": a janela de autorização
  sleep 6; foto "$1"
  local i s=teste123
  for ((i = 0; i < ${#s}; i++)); do monitor "sendkey ${s:i:1}"; sleep 0.3; done
  monitor "sendkey ret"
}
reiniciou() { sleep 40; }

sleep 30
etapa inicio;                   foto 01-area
etapa desligada
etapa ligar;                    foto 02-aviso-de-versao
etapa amanha
etapa ver;                      foto 03-ver-o-que-muda
etapa nao;                      foto 04-nao-atualizar
etapa sem-assinatura-pedir;     senha 05-senha
etapa sem-assinatura-conferir;  foto 06-recusado-sem-assinatura
etapa trocado-pedir;            senha 07-senha
etapa trocado-conferir;         foto 08-recusado-byte-trocado
etapa parcial-pedir;            senha 09a-senha
etapa parcial-conferir;         foto 09a-a-volta-falhou
serial "s reboot" || true; reiniciou
etapa parcial-voltou
etapa meio-pedir;               senha 09-senha
etapa meio-conferir;            foto 10-voltou-para-a-copia
etapa falha-reiniciar-pedir;    senha 10b-senha
etapa falha-reiniciar-conferir; foto 10b-reiniciar-antes
serial "s reboot" || true; reiniciou
etapa voltou;                   foto 11-depois-de-voltar
for f in internet espaco arquivo ocupado sem-copia; do
  etapa "falha-$f-pedir";       senha "11-senha-$f"
  etapa "falha-$f-conferir";    foto "11-falha-$f"
done
etapa denovo-pedir;             senha 12-senha
etapa denovo-conferir;          foto 13-atualizado
etapa nucleo-preparar;          senha 14-senha
etapa nucleo-conferir;          foto 15-reinicio-pendente
etapa adiar;                    foto 16-adiado
etapa bateria
etapa noite-aberto;             foto 17-noite-com-programa
etapa noite-cancelar;           foto 18-noite-cancelada
etapa noite-reiniciar;          foto 19-noite-escolhida
sleep 150; foto 20-reiniciando; reiniciou
etapa noite-depois;             foto 21-depois-do-reinicio
etapa anterior-preparar
serial "s reboot" || true; reiniciou
etapa anterior-conferir;        foto 22-da-publicada-para-agora
echo "--- avisos da interface"
serial "qs -p /etc/xdg/quickshell/cxos/cx.qml log 2>&1 | grep -E 'WARN|ERROR' | tail -60" || true
kill "$(cat "$M.pid")" || true

# As telas vão também no registro, para quem não alcança os artefatos.
for f in "$R"/*.png; do
  echo "--- FOTO $(basename "${f%.png}")"; convert "$f" -resize 960x540 -quality 70 jpg:- | base64 -w 120; echo "--- FIM-FOTO"
done
echo "--- resumo"
grep -oE '(PASSOU|FALHOU|MEDIDA:|VERSAO:|MUDOU:|KERNEL) .*' "$R/resultado.txt" | tee "$R/resumo.txt"
if grep -q '^FALHOU' "$R/resumo.txt"; then exit 1; fi
# Uma etapa que morre sem dizer nada também reprova.
test "$(grep -c '^PASSOU' "$R/resumo.txt")" -ge 45
