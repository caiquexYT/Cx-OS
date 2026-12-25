#!/usr/bin/env bash
# Dentro da VM de teste, na sessão gráfica: usa o desktop sem parar por horas e anota o que gasta.
# Prefixos na serial: AM (amostra por minuto), REPOUSO (parado, fim de cada ciclo), SOBROU, ABRIU, ERRO, CICLO.
exec >/dev/ttyS0 2>&1
set -u
ffmpeg -loglevel error -y -f lavfi -i testsrc=size=1280x720:rate=30 -t 60 -pix_fmt yuv420p /tmp/video.mp4 # vídeo de teste
minutos=$(sed -n 's/.*cx\.resistencia=\([0-9]*\).*/\1/p' /proc/cmdline)
QS=(qs -p /etc/xdg/quickshell/cxos/cx.qml)
SECOES="sistema tela som notificacoes energia armazenamento desempenho bluetooth mouse teclado impressoras rede aparencia barra instalados apps inicio contas hora idioma acessibilidade privacidade atalhos atualizacoes sobre"

dsp() { hyprctl dispatch "$1" >/dev/null; }
janelas() { hyprctl clients | grep -c '^Window'; }
fechar() {
  for _ in $(seq 15); do [ "$(janelas)" = 0 ] && return; dsp 'hl.dsp.window.close()'; sleep 2; done
  echo "ERRO janela não fechou: $(hyprctl clients | sed -n 's/^\tclass: //p' | tr '\n' ' ')"
  for p in $(hyprctl clients | sed -n 's/^\tpid: //p'); do kill "$p"; done; sleep 2
}
abrir() { # "comando" segundos
  dsp "hl.dsp.exec_cmd([[$1]])"; sleep "$2"
  echo "ABRIU $1 janelas=$(janelas)"
  fechar
}
# Tempo de processador (em centésimos de segundo) de um programa.
gasto() { local p t=0; for p in $(pgrep -x "$1"); do t=$((t + $(sed 's/.*) //' "/proc/$p/stat" 2>/dev/null | awk '{print $12 + $13}'))); done; echo "$t"; }

for _ in $(seq 180); do hyprctl layers 2>/dev/null | grep -q cxos-barra && break; sleep 1; done
hyprctl layers | grep -q cxos-barra || { echo "ERRO a barra não apareceu"; echo CX-FIM; exit 1; }
pkill -x hypridle # horas sem ninguém tocar em nada: sem tela apagada nem bloqueio
sleep 60
echo "memoria_total: $(awk '/^MemTotal/{print int($2 / 1024)}' /proc/meminfo) MiB"

echo inicio >/tmp/fase
(while :; do echo "AM,$(cat /tmp/fase),$(cxos medir)"; sleep 59; done) &
amostrador=$!

repouso() { # parado: a CPU tem de voltar a quase zero e a memória não pode crescer ciclo após ciclo
  echo repouso >/tmp/fase
  sleep 60
  local q h a b
  q=$(gasto 'qs|quickshell'); h=$(gasto Hyprland); a=$(head -1 /proc/stat)
  sleep 30
  b=$(head -1 /proc/stat)
  echo "REPOUSO,$1,cpu_total=$(printf '%s\n%s\n' "$a" "$b" | awk '{t = 0; for (i = 2; i <= 9; i++) t += $i; o = $5 + $6; if (NR == 1) { t1 = t; o1 = o } else printf "%.1f", 100 * (1 - (o - o1) / (t - t1))}'),cpu_interface_30s=$(($(gasto 'qs|quickshell') - q)),cpu_compositor_30s=$(($(gasto Hyprland) - h)),zumbis=$(ps -eo stat= | grep -c '^Z'),$(cxos medir)"
  echo "SOBROU,$1,$(ps -eo rss=,comm= --sort=-rss | awk '$1 > 15000 {n = $1; $1 = ""; sub(/^ /, ""); printf "%s:%d ", $0, n / 1024}')"
}

fim=$(($(date +%s) + minutos * 60))
ciclo=0
repouso 0
while [ "$(date +%s)" -lt "$fim" ]; do
  ciclo=$((ciclo + 1))
  echo menu >/tmp/fase
  for _ in $(seq 10); do "${QS[@]}" ipc call drawers toggle launcher; sleep 1; "${QS[@]}" ipc call drawers toggle launcher; sleep 1; done
  echo ajustes >/tmp/fase
  for s in $SECOES; do "${QS[@]}" ipc call ajustes abrir "$s"; sleep 1.5; done
  echo "ABRIU ajustes janelas=$(janelas)"
  fechar
  echo apps >/tmp/fase
  for a in nautilus gnome-text-editor gnome-calculator loupe papers file-roller foot; do abrir "$a" 6; done
  abrir firefox 20
  abrir 'libreoffice --writer' 15
  abrir gnome-software 20
  echo janelas >/tmp/fase
  dsp 'hl.dsp.exec_cmd([[nautilus --new-window]])'; dsp 'hl.dsp.exec_cmd([[gnome-calculator]])'; sleep 6
  for _ in 1 2 3; do dsp 'hl.dsp.global("cxos:visaoGeral")'; sleep 2; dsp 'hl.dsp.global("cxos:visaoGeral")'; sleep 1; done
  dsp 'hl.dsp.focus({ workspace = 2 })'; sleep 1; dsp 'hl.dsp.focus({ workspace = 1 })'; sleep 1
  fechar
  echo video >/tmp/fase
  dsp 'hl.dsp.exec_cmd([[mpv --no-audio --length=60 --log-file=/tmp/mpv.log /tmp/video.mp4]])'; sleep 30
  echo "ABRIU video janelas=$(janelas)"
  [ "$(janelas)" != 0 ] || { echo "ERRO o vídeo não abriu:"; grep -E '\[(e|f)\]|rror|ailed' /tmp/mpv.log | head -8; }
  sleep 35; fechar
  echo avisos >/tmp/fase
  for i in 1 2 3 4 5; do notify-send "Cx OS" "Aviso $i do ciclo $ciclo"; sleep 1; done
  pgrep -x 'qs|quickshell' >/dev/null || echo "ERRO a interface caiu no ciclo $ciclo"
  repouso "$ciclo"
  echo "CICLO $ciclo fim"
done

# Cinco minutos parado no fim: o que se encerra sozinho (a Loja) já tem de ter saído.
echo final >/tmp/fase; sleep 300; repouso final
kill "$amostrador"
echo "--- avisos da interface"; "${QS[@]}" log 2>&1 | grep -E 'WARN|ERROR|Error' | sort | uniq -c | sort -rn | head -30
echo "--- erros do sistema"; journalctl -b -p err --no-pager 2>&1 | tail -30
echo "--- travamentos"; coredumpctl list --no-pager 2>&1 | tail -10
echo CX-FIM
