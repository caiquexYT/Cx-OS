#!/usr/bin/env bash
# Mede RAM (PSS) e CPU do compositor + shell (com os filhos) e da sessão inteira, e o tempo de boot.
# Uso, dentro da sessao grafica e apos 5 min parado: bash medir-linha-de-base.sh [segundos] [regex_de_nomes]
set -euo pipefail
secs=${1:-60}
names=${2:-'^(Hyprland|qs|quickshell)$'}

tree_todos() { echo "$1"; local c; for c in $(pgrep -P "$1" || true); do tree_todos "$c"; done; }
tree() { [ "$1" = "$$" ] && return 0; echo "$1"; local c; for c in $(pgrep -P "$1" || true); do tree "$c"; done; }
pids=$(for p in $(pgrep "$names" || true); do tree "$p"; done | sort -un)
[ -n "$pids" ] || { echo "nenhum processo casa com $names" >&2; exit 1; }

ticks() { local t=0 p v; for p in $pids; do
  v=$(sed 's/.*) //' "/proc/$p/stat" 2>/dev/null | awk '{print $12+$13}') || v=0; t=$((t + ${v:-0})); done; echo "$t"; }
pss() { local t=0 p v; for p in $pids; do
  v=$(awk '/^Pss:/{print $2}' "/proc/$p/smaps_rollup" 2>/dev/null) || v=0; t=$((t + ${v:-0})); done; echo "$t"; }

a=$(ticks); sleep "$secs"; b=$(ticks)
echo "data: $(date -Iseconds)"
echo "processos: $(for p in $pids; do cat "/proc/$p/comm" 2>/dev/null || true; done | tr '\n' ' ')"
awk -v k="$(pss)" 'BEGIN{printf "ram_pss_mib: %.1f\n", k/1024}'
for p in $pids; do k=$(awk '/^Pss:/{print $2}' "/proc/$p/smaps_rollup" 2>/dev/null) || continue
  awk -v k="${k:-0}" -v n="$(cat "/proc/$p/comm" 2>/dev/null)" 'BEGIN{printf "  pss_de %s: %.1f\n", n, k/1024}'; done
awk -v d=$((b - a)) -v h="$(getconf CLK_TCK)" -v s="$secs" 'BEGIN{printf "cpu_ociosa_pct_de_um_nucleo: %.2f\n", 100*d/h/s}'
awk '/^MemTotal/{t=$2}/^MemAvailable/{a=$2}END{printf "ram_usada_sistema_mib: %.0f\n",(t-a)/1024}' /proc/meminfo
# A sessão inteira (tudo do usuário, menos a própria medição): é a comparação justa entre desktops.
fora=$(tree_todos "$PPID"; echo "$$")
pids=$(pgrep -u "$(id -u)" | grep -vxF "$fora" || true)
a=$(ticks); sleep "$secs"; b=$(ticks)
awk -v k="$(pss)" 'BEGIN{printf "ram_pss_sessao_mib: %.1f\n", k/1024}'
awk -v d=$((b - a)) -v h="$(getconf CLK_TCK)" -v s="$secs" 'BEGIN{printf "cpu_ociosa_sessao_pct_de_um_nucleo: %.2f\n", 100*d/h/s}'
echo "sessao: $(for p in $pids; do cat "/proc/$p/comm" 2>/dev/null || true; done | tr '\n' ' ')"
echo "boot: $(systemd-analyze time 2>/dev/null | head -1 || echo indisponivel)"
