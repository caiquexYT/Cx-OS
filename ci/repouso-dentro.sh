#!/usr/bin/env bash
# M-02: na sessão gráfica da VM de teste, deixa o desktop parado por cx.repouso=MIN minutos e conta
# quanto cada programa usou do processador e quantas vezes acordou. Prefixos: REPOUSO, ACORDA, TIMER.
exec >/dev/ttyS0 2>&1
set -u
minutos=$(sed -n 's/.*cx\.repouso=\([0-9]*\).*/\1/p' /proc/cmdline)

for _ in $(seq 180); do hyprctl layers 2>/dev/null | grep -q cxos-barra && break; sleep 1; done
hyprctl layers | grep -q cxos-barra || { echo "ERRO a barra não apareceu"; echo CX-FIM; exit 1; }
pkill -x hypridle # pior caso: a tela não apaga e a área de trabalho fica à vista o tempo todo
# Consumo do notch (D-01, D-04, T-06), com cx.notch=: "desligado-parado", "ligado-parado",
# "desligado-ativo" e "ligado-ativo". "Ativo" = música, gravação, notificação urgente e carregador.
variante=$(sed -n 's/.*cx\.notch=\([a-z-]*\).*/\1/p' /proc/cmdline)
painel() { qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call "$@" 2>/dev/null; }
case $variante in desligado*) painel aparencia mudar notch false ;; esac
case $variante in
*ativo)
  sudo /usr/local/bin/cx-bateria-falsa >/dev/null # a interface reabre para enxergar a bateria
  pkill -x quickshell; pkill -x qs; sleep 3; hyprctl dispatch 'hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d")' >/dev/null; sleep 15
  ffmpeg -loglevel error -y -f lavfi -i sine=frequency=220:duration=600 -metadata title="Faixa de teste" /tmp/m.mp3
  setsid -f mpv --really-quiet --no-video --loop=inf /tmp/m.mp3 >/dev/null 2>&1
  setsid -f notify-send -a Teste -u critical "Urgente de teste" "nada" >/dev/null 2>&1
  painel captura rapida
  setsid -f sh -c 'while sleep 30; do sudo /usr/local/bin/cx-bateria-falsa tomada; sleep 30; sudo /usr/local/bin/cx-bateria-falsa solta; done' >/dev/null 2>&1 ;;
esac
sleep 180         # deixar a sessão assentar

# pid|nome|centésimos de processador|vezes que acordou (soma das linhas de execução); sem as do kernel.
amostra() {
  local d t w
  for d in /proc/[0-9]*; do
    [ -n "$(tr -d '\0' 2>/dev/null <"$d/cmdline")" ] || continue
    t=$(sed 's/.*) //' "$d/stat" 2>/dev/null | awk '{print $12 + $13}')
    w=$(cat "$d"/task/*/status 2>/dev/null | awk '/^voluntary_ctxt_switches/ {s += $2} END {print s + 0}')
    echo "${d#/proc/}|$(cat "$d/comm" 2>/dev/null)|${t:-0}|$w"
  done
}
# A mesma conta por linha de execução dos dois que mais acordam, para saber o que é.
linhas() {
  local p t
  for p in $(pgrep -x 'qs|quickshell|Hyprland'); do
    for t in /proc/"$p"/task/*; do
      echo "${t##*/}|$(cat "/proc/$p/comm"):$(cat "$t/comm" 2>/dev/null)|$(awk '/^voluntary_ctxt_switches/ {print $2}' "$t/status" 2>/dev/null)"
    done
  done
}
cpu() { awk '/^cpu / {t = 0; for (i = 2; i <= 9; i++) t += $i; print t, $5 + $6}' /proc/stat; }
uso() { printf '%s\n%s\n' "$1" "$2" | awk 'NR == 1 {t = $1; o = $2} NR == 2 {printf "%.2f", 100 * (1 - ($2 - o) / ($1 - t))}'; }

amostra >/tmp/antes
linhas >/tmp/linhas-antes
inicio=$(cpu) ultima=$inicio
echo "REPOUSO,inicio,memoria_usada=$(free -m | awk '/^Mem/ {print $3}') MiB, processadores=$(nproc), placa=$(set -- /dev/dri/renderD*; [ -e "$1" ] && echo sim || echo nao)"
for i in $(seq $((minutos / 10))); do
  sleep 600
  agora=$(cpu)
  echo "REPOUSO,minuto=$((i * 10)),cpu=$(uso "$ultima" "$agora")%"
  [ -z "$variante" ] || echo "REPOUSO,notch,$(painel notch estado) rede=$(ss -Htunp | grep -cE '"(qs|quickshell)"')"
  ultima=$agora
done
sleep $((minutos % 10 * 60))
fim=$(cpu)
amostra >/tmp/depois
p=$(pgrep -x 'qs|quickshell' | head -1)
echo "REPOUSO,variante=${variante:-nenhuma},interface_pss=$(awk '/^Pss:/ {printf "%d", $2 / 1024}' "/proc/$p/smaps_rollup") MiB,gravando=$(/usr/lib/cxos/gravar estado | tr ' ' '_')"
linhas >/tmp/linhas-depois
echo "REPOUSO,total,minutos=$minutos,cpu_media=$(uso "$inicio" "$fim")%,memoria_usada=$(free -m | awk '/^Mem/ {print $3}') MiB"
awk -F'|' -v m="$minutos" 'NR == FNR {t[$1 "|" $2] = $3; w[$1 "|" $2] = $4; next}
  ($1 "|" $2) in t {k = $1 "|" $2; dw = $4 - w[k]; dt = $3 - t[k]; if (dw > 0 || dt > 0) printf "%.1f|%.2f|%s\n", dw / m, dt / 100, $2}' \
  /tmp/antes /tmp/depois | sort -t'|' -k1,1 -rn | head -30 |
  awk -F'|' '{printf "ACORDA,%s,por_minuto=%s,cpu_s=%s\n", $3, $1, $2}'
# A interface sozinha, mesmo que não esteja entre os que mais acordam.
[ -z "$variante" ] || awk -F'|' '$2 ~ /^(qs|quickshell)$/ {if (NR == FNR) {t += $3; w += $4} else {u += $3; x += $4}} END {printf "REPOUSO,interface,cpu_s=%.2f,acordou=%d\n", (u - t) / 100, x - w}' /tmp/antes /tmp/depois
awk -F'|' -v m="$minutos" 'NR == FNR {w[$1] = $3; next} $1 in w && $3 > w[$1] {s[$2] += $3 - w[$1]}
  END {for (n in s) printf "%.1f|%s\n", s[n] / m, n}' /tmp/linhas-antes /tmp/linhas-depois | sort -t'|' -k1,1 -rn | head -15 |
  awk -F'|' '{printf "ACORDA,linha %s,por_minuto=%s\n", $2, $1}'
systemctl list-timers --all --no-pager --plain | sed -n 's/^/TIMER,sistema,/p' | head -20
systemctl --user list-timers --all --no-pager --plain | sed -n 's/^/TIMER,sessao,/p' | head -20
echo "REPOUSO,audio,analisadores=$(pgrep -c 'cava|aubio' || true)"
echo CX-FIM
