#!/usr/bin/env bash
# No runner (com KVM): liga a imagem com a interface leve e usa o desktop pelo teclado e pelo mouse,
# como uma pessoa faria, guardando uma captura depois de cada passo.
set -euo pipefail
D=$(realpath "${1:?pasta com root.img}")
R="$D/resultado/desktop"; mkdir -p "$R"
M=/tmp/cx-mon-leve; Q=/tmp/cx-qmp-leve; V=/tmp/cx-qmp-video; S="$R/serial.log"
AQUI=$(dirname "$(realpath "$0")")
truncate -s 64M /tmp/cx-pen.img; mkfs.vfat -n PENDRIVE /tmp/cx-pen.img >/dev/null # o pendrive do ci/real.sh
# Data da VM: sempre uma sexta-feira (o painel do relógio muda de lugar com o nome do dia) e depois de hoje,
# porque o systemd adianta um relógio anterior à data em que ele mesmo foi montado.
SEXTA=$(date -u -d 'next friday' +%F)T15:00:00
qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 -snapshot \
  -kernel "$D/vmlinuz-linux" -initrd "$D/initramfs-linux.img" -append "root=/dev/vda rw console=tty0" \
  -drive "file=$D/root.img,format=raw,if=virtio" -vga none -device virtio-gpu-pci,xres=1920,yres=1080 \
  -nic user,model=virtio-net-pci -display none -serial "file:$S" \
  -device virtio-tablet-pci -device qemu-xhci,id=xhci -qmp "unix:$Q,server,nowait" \
  -audiodev wav,id=som,path=/tmp/cx-som.wav -device intel-hda -device hda-duplex,audiodev=som \
  -rtc base="$SEXTA" \
  -monitor "unix:$M,server,nowait" -qmp "unix:$V,server,nowait" -daemonize -pidfile "$M.pid"

# Se o teste parar no meio, o registro da máquina e a última tela vão para o registro do CI (senão não há o que ver).
trap 'c=$?; if [ "$c" != 0 ]; then echo "--- parou (saída $c); fim do registro da VM:"; tail -80 "$S" | tr -d "\r" | cut -c1-300 || true
  ultima=$(ls -t "$R"/*.png 2>/dev/null | head -1 || true)
  if [ -n "$ultima" ]; then convert "$ultima" -resize 960x540 -quality 70 "${ultima%.png}.jpg" && { echo "--- BASE64 $(basename "${ultima%.png}")"; base64 -w 120 "${ultima%.png}.jpg"; echo "--- FIM-BASE64"; }; fi; fi' EXIT
esperar() { for _ in $(seq "$2"); do grep -qE "$1" "$S" 2>/dev/null && return 0; sleep 2; done; echo "faltou: $1"; return 1; }
monitor() { echo "$1" | socat - "UNIX-CONNECT:$M" >/dev/null; }
tecla() { monitor "sendkey $1 60"; sleep "${2:-3}"; }
foto() { monitor "screendump $R/$1.png -f png"; sleep 1; }
digitar() { local i; for ((i = 0; i < ${#1}; i++)); do tecla "${1:i:1}" 0.3; done; }
usar() { python3 -I "$AQUI/entrada.py" "$Q" "$@"; sleep 3; }

falhou=0
esperar '^CX-PRONTO' 150 || falhou=1
# O QEMU entrega os botões ao último mouse ativado; garantir que seja o tablet (posição absoluta).
ratos=$(echo "info mice" | socat - "UNIX-CONNECT:$M" | tr -d '\r'); echo "$ratos"
tablet=$(echo "$ratos" | sed -n 's/.*Mouse #\([0-9]*\):.*Tablet.*/\1/p' | head -1)
[ -n "$tablet" ] && monitor "mouse_set $tablet"
if [ -n "${LEVEZA:-}" ]; then
  . "$AQUI/leveza.sh"
  kill "$(cat "$M.pid")" || true
  grep -aE "LEVEZA|WARN|ERROR" "$S" | tr -d '\r' || true
  for png in "$R"/l-*.png; do
    convert "$png" -resize 960x540 -quality 70 "${png%.png}.jpg"
    echo "--- BASE64 $(basename "${png%.png}")"; base64 -w 120 "${png%.png}.jpg"; echo "--- FIM-BASE64"
  done
  exit $falhou
fi
if [ -n "${NOTCH:-}" ]; then
  . "$AQUI/notch.sh"
  kill "$(cat "$M.pid")" || true
  grep -av "^.\{100,\}$" "$S" | grep -aE "^[A-Z0-9-]+:|WARN|ERROR|PORTAL" | tr -d '\r' || true
  sed -n '/^--- BASE64 /,/^--- FIM-BASE64/p' "$S" | tr -d '\r'
  for png in "$R"/*.png; do
    convert "$png" -resize 960x540 -quality 70 "${png%.png}.jpg"
    echo "--- BASE64 $(basename "${png%.png}")"; base64 -w 120 "${png%.png}.jpg"; echo "--- FIM-BASE64"
    # O alto da tela no tamanho real, para o notch ser visto nítido.
    convert "$png" -gravity North -crop 960x360+0+0 +repage -quality 80 "${png%.png}-alto.jpg"
    echo "--- BASE64 $(basename "${png%.png}")-alto"; base64 -w 120 "${png%.png}-alto.jpg"; echo "--- FIM-BASE64"
  done
  exit $falhou
fi
if [ -n "${MEDIR:-}" ]; then
  sleep 60
  for n in 1 2 3 4; do tecla meta_l-ctrl-alt-shift-r 1; esperar "^MEDIDO $n" 90 || falhou=1; done
  kill "$(cat "$M.pid")" || true
  grep -aE "^(MEDIDA|PROC|SERVICO|Mem|Swap| +total)" "$S" | tr -d '\r' || true
  exit $falhou
fi
if [ -n "${TOUR:-}" ]; then
  . "$AQUI/tour.sh"
  kill "$(cat "$M.pid")" || true
  exit 0
fi
foto 01-area
tecla meta_l 5;    foto 02-menu
digitar editor;    sleep 2; foto 03-busca
tecla ret 8;       foto 04-editor
tecla meta_l-e 8;  foto 05-arquivos
tecla meta_l-left; foto 06-encaixe
tecla meta_l-up;   foto 07-maximizada
tecla meta_l-d 4;  foto 08-mostrar-area
tecla meta_l-d 4;  foto 09-restauradas
tecla alt-f4 4;    foto 10-fechada
tecla alt-f4 4
tecla meta_l-ctrl-alt-z 3;  foto 11-notificacao
tecla meta_l-n 3;  foto 11-central; tecla esc 2
tecla meta_l-a 3;  foto 11-rapidas; tecla esc 2
tecla meta_l-l 4;  foto 12-bloqueio
digitar errada;    tecla ret 4; foto 13-senha-errada
digitar teste123;  tecla ret 4; foto 14-destravada
# Mouse: botão do menu, barra de título, borda, barra de tarefas e encaixe arrastando.
# Barra central: iniciar em x 680, editor (5º fixado) em x 1144; o menu abre com o 1º resultado em y 441.
usar clicar 680 1054;             foto 15-mouse-menu
digitar text; sleep 2
usar clicar 960 441; sleep 5;     foto 16-mouse-abriu
# Botão direito e mouse parado no ícone do editor: menu do app e miniaturas.
usar direito 1144 1054; sleep 1;  foto 16b-menu-app; usar clicar 100 500; sleep 1
usar mover 1144 1054; sleep 3;    foto 16c-miniaturas; usar mover 100 500; sleep 1
# A posição da janela vem da própria VM: X Y largura altura (a barra de título fica 36 px acima).
janela() {
  local antes depois
  antes=$(grep -c '^geometria:' "$S" || true)
  tecla meta_l-ctrl-alt-y 2
  depois=$(grep '^geometria:' "$S" | sed -n "$((antes + 1))p" | tr -d '\r')
  read -r _ X Y W H <<<"$depois"
  CX=$((X + W / 2)); TY=$((Y - 18))
  echo "$depois"
}
janela; usar arrastar "$CX" "$TY" "$((CX + 300))" "$((TY + 100))";  foto 17-mouse-arrastada
janela; usar arrastar "$((X + W + 3))" "$((Y + H / 2))" "$((X + W + 203))" "$((Y + H / 2))"; foto 18-mouse-redimensionada
janela; usar duplo "$CX" "$TY";                        foto 19-mouse-duplo-maximiza
janela; usar duplo 600 "$TY";                          foto 20-mouse-duplo-restaura
janela; usar clicar "$((X + W - 76))" "$TY";           foto 21-mouse-minimizar
usar clicar 1144 1054;                                 foto 22-mouse-barra-devolve
janela; usar arrastar "$CX" "$TY" 0 500;               foto 23-mouse-metade
janela; usar arrastar "$CX" "$TY" 960 0;               foto 24-mouse-topo
janela; usar arrastar 600 "$TY" 1919 0;                foto 25-mouse-quarto
janela; usar clicar "$((X + W - 20))" "$TY";           foto 26-mouse-fechar
tecla meta_l-ctrl-alt-j

# Alt+Tab com prévia, áreas de trabalho e visão geral.
tecla meta_l 3; digitar text; sleep 1; tecla ret 8
tecla meta_l-e 8
usar baixar alt tocar tab;        foto 27-alttab
usar soltar alt;                  foto 28-alttab-escolhido
tecla meta_l-ctrl-shift-right 4;  foto 29-para-area-2
tecla meta_l-tab 4;               foto 30-visao-geral
tecla esc 2; tecla meta_l-ctrl-left 3; foto 31-area-1
tecla alt-f4 3; tecla meta_l-ctrl-right 3; tecla alt-f4 3; tecla meta_l-ctrl-left 3

# Escala fracionária e segundo monitor (virtual, sem hardware).
tecla meta_l-ctrl-alt-p 6;                 foto 32-escala-150
tecla meta_l-ctrl-alt-p 6
tecla meta_l-ctrl-alt-m 12

# Ajustes: cada seção (Super+U abre a próxima), o tema escuro pelo mouse, a senha e as boas-vindas.
# A janela (1020x700) abre no centro da área acima da barra (x 450, y 168).
k=1
for secao in sistema tela som notificacoes energia armazenamento desempenho bluetooth mouse teclado impressoras rede aparencia barra instalados apps inicio contas hora idioma acessibilidade privacidade atalhos atualizacoes sobre; do
  tecla meta_l-ctrl-alt-u 5; foto "$((100 + k))-ajustes-$secao"; k=$((k + 1))
done
tecla alt-f4 4
tecla meta_l-i 6;                 foto 50-ajustes-abrir
tecla meta_l-ctrl-alt-o 5;                 foto 51-ajustes-aparencia
# Tema: abre a lista, escolhe "Escuro" e depois volta para "Automático".
usar clicar 1305 332; tecla down 1; tecla down 1; tecla ret 3; foto 62-tema-escuro
tecla meta_l-ctrl-alt-x 3 # no registro serial: o que o portal diz no tema escuro
usar clicar 1305 332; tecla up 1; tecla up 1; tecla ret 3
tecla alt-f4 4
tecla meta_l-ctrl-alt-k 6;                 foto 63-senha-admin
tecla esc 3; tecla alt-f4 3
tecla meta_l-ctrl-alt-w 6;                 foto 64-boas-vindas
# "Próximo" fica no canto de baixo, à direita: passa por todos os passos.
janela; for p in 2 3 4 5 6 7; do usar clicar "$((X + W - 54))" "$((Y + H - 28))"; sleep 3; foto "64-boas-vindas-$p"; done
tecla alt-f4 4

# Os dez apps: abre pelo menu, espera, captura, fecha e anota o que ficou aberto.
n=33
for app in firefox writer nautilus text foot loupe papers calculator mpv fileroller; do
  tecla meta_l 3; digitar "$app"; sleep 1; tecla ret 20; foto "$n-app-$app"; tecla alt-f4 5
  [ "$app" = writer ] && { foto "$n-app-$app-depois-de-fechar"; tecla alt-f4 5; }
  tecla esc 1
  tecla meta_l-ctrl-alt-j 2
  n=$((n + 1))
done
# Fundo animado, com o mouse mexendo para não contar como parado.
tecla meta_l-ctrl-alt-g 40; foto 70-fundo-a; sleep 8; foto 71-fundo-b
for i in $(seq 8); do sleep 55; usar mover $((900 + i * 10)) 200; done
esperar '^CX-FUNDO' 60 || falhou=1
tecla meta_l-e 8; tecla meta_l-ctrl-alt-h 3 # janela comum, sem maximizar
esperar '^CX-COBERTO' 60 || falhou=1
foto 72-fundo-coberto
tecla alt-f4 4
tecla meta_l-ctrl-alt-b 60; foto 75-video
tecla alt-f4 4
# Cores do fundo e do texto conforme o tema (1: preto de fábrica); dia e hora sobre uma foto e desligados.
for i in 1 2 3 4 5; do tecla meta_l-ctrl-alt-c 10; foto "79-cor-$i"; done
tecla meta_l-ctrl-alt-c 10; foto 76-dia-sobre-foto
tecla meta_l-ctrl-alt-c 10; foto 78-sem-dia
# Materiais: tingido (claro) e vidro (escuro), com o menu aberto.
for m in 80-tingido 81-vidro; do tecla meta_l-ctrl-alt-r 10; tecla meta_l 3; foto "$m"; tecla esc 2; done
# Histórico da área de transferência e captura de uma área.
tecla meta_l-ctrl-alt-t 12; tecla meta_l-v 3; foto 82-copiados; tecla esc 2
tecla meta_l-shift-s 2; usar arrastar 200 200 800 600; sleep 3; foto 83-captura
. "$AQUI/atalhos.sh"
. "$AQUI/real.sh"
. "$AQUI/captura.sh"
. "$AQUI/janelas.sh"
. "$AQUI/p0.sh"
. "$AQUI/v11.sh"
# Suspender e voltar: o desktop continua e pede a senha. Fica por último: a placa virtual virtio não
# volta a mostrar imagem depois (PROBLEMAS-CONHECIDOS) e as capturas seguintes sairiam pretas.
tecla meta_l-ctrl-alt-v 15; monitor "system_wakeup"; sleep 30; foto 131-depois-de-suspender
esperar '^ACORDOU:' 60 || true
confere "suspender e voltar: o desktop continua" "$(grep '^ACORDOU:' "$S" | tail -1 | tr -d '\r')" 'qs=[1-9][0-9]* hypr=1'
digitar teste123; tecla ret 5; foto 132-depois-de-destravar
tecla meta_l-ctrl-alt-f 2
esperar '^CX-FIM' 120 || falhou=1
# antes de reiniciar e no fim: nenhum erro de QML/JS no registro da interface
confere "interface: nenhum erro de QML/JS durante os testes" "$(grep -a '^LOG-SHELL:' "$S" | tr -d '\r' | tr '\n' ';')" '^(LOG-SHELL: instancias=[1-9][0-9]* linhas=[1-9][0-9]* erros=0;){2,}$'
kill "$(cat "$M.pid")" || true
# O som saiu mesmo pela placa de som da máquina virtual? (o tom do a.mp3; o vídeo do mpv roda mudo)
sleep 2
pico=$(python3 -I -c 'import array,sys; d=open(sys.argv[1],"rb").read()[44:]; print(max(map(abs, array.array("h", d[:len(d)//2*2])), default=0))' /tmp/cx-som.wav)
if [ "$pico" -gt 1000 ]; then echo "PASSOU som: saiu áudio pela placa (pico $pico)"; else echo "FALHOU som: nada saiu pela placa (pico $pico)"; falhou=1; fi
cat "$S"
for png in "$R"/*.png; do # 100+: ajustes; 33-42: apps
  convert "$png" -resize 960x540 -quality 60 "${png%.png}.jpg"
  echo "--- BASE64 $(basename "${png%.png}")"; base64 -w 120 "${png%.png}.jpg"; echo "--- FIM-BASE64"
done
exit $falhou
