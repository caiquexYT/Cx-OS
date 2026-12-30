#!/usr/bin/env bash
# Só no disco de teste (ci/opcoes.sh), como o usuário da sessão: muda ajustes e mostra o efeito no sistema.
export XDG_RUNTIME_DIR=/run/user/$(id -u) WAYLAND_DISPLAY=wayland-1
export DBUS_SESSION_BUS_ADDRESS=unix:path=$XDG_RUNTIME_DIR/bus
HYPRLAND_INSTANCE_SIGNATURE=$(ls -t "$XDG_RUNTIME_DIR/hypr" | head -1); export HYPRLAND_INSTANCE_SIGNATURE
cx=/etc/xdg/quickshell/cxos/cx.qml
ipc() { qs -p $cx ipc call "$@"; }
gs() { gsettings get "org.gnome.desktop.$1" "$2" | tr -d "'"; }
case $1 in
mudar) shift; for par in "$@"; do ipc aparencia mudar "${par%%=*}" "${par#*=}"; sleep 0.4; done ;;
restaurar) shift; for p in "$@"; do ipc aparencia restaurar "$p"; sleep 1; done ;;
ipc) shift; ipc "$@" ;;
avisar) notify-send -a Teste "um aviso" ;;
avisos) echo "avisos=$(hyprctl layers | grep -c cxos-avisos)" ;;
gravar) # escolhas sem comando próprio: com a interface fechada, grava no arquivo dela e reabre
  shift; qs -p $cx kill; sleep 2
  python3 -I -c 'import json,os,sys
p = os.path.expanduser("~/.config/cxos/ajustes.json"); d = json.load(open(p)) if os.path.exists(p) else {}
d.update((k, json.loads(v)) for k, v in (a.split("=", 1) for a in sys.argv[1:])); json.dump(d, open(p, "w"))' "$@"
  hyprctl dispatch "hl.dsp.exec_cmd('qs -p $cx -n -d')"; sleep 10 ;;
reabrir) # reabre a interface; com argumento, VARIAVEL=valor para ela
  shift; qs -p $cx kill; sleep 2; hyprctl dispatch "hl.dsp.exec_cmd('env $* qs -p $cx -n -d')"; sleep 8 ;;
direita) hyprctl clients -j | python3 -I -c 'import json,sys
[print("direita=%d" % (w["at"][0] + w["size"][0])) for w in json.load(sys.stdin) if w["title"] == "Ajustes"]' ;;
escutar) : >/tmp/avisos.txt; setsid -f stdbuf -oL dbus-monitor --session "interface=org.freedesktop.Notifications,member=Notify" >>/tmp/avisos.txt 2>&1 ;;
ouvidos) echo "avisou=$(grep -c 'para instalar' /tmp/avisos.txt)" ;;
abrir) shift; hyprctl dispatch "hl.dsp.exec_cmd('$*')" ;;
janelas) hyprctl clients -j | python3 -I -c 'import json,sys
for w in json.load(sys.stdin): print("janela", w["class"], w["address"], w["workspace"]["name"])' ;;
mover) hyprctl dispatch "hl.dsp.window.move({ window = \"address:$2\", workspace = \"$3\", follow = false })" ;;
focar) hyprctl dispatch "hl.dsp.focus({ window = \"address:$2\" })" ;;
pausados) # cada grupo de programa: se o kernel confirma a pausa, a memória na RAM (RSS somado) e de quais programas
  for u in $(systemctl --user list-units --plain --no-legend 'cxos-pausado-*' 'run-*.scope' | awk '{print $1}'); do
    g=/sys/fs/cgroup$(systemctl --user show -p ControlGroup --value "$u")
    p=$(cat "$g/cgroup.procs")
    rss=$(for i in $p; do awk '/^VmRSS/{print $2}' "/proc/$i/status"; done | awk '{s += $1} END {print s + 0}')
    echo "grupo $u $(grep frozen "$g/cgroup.events") rss=$rss $(for i in $p; do cat "/proc/$i/comm"; done | sort -u | tr '\n' ' ')"
  done
  echo "zram=$(awk '/zram/ {print $3, $4}' /proc/swaps)" ;;
ler)
  for o in decoration:rounding decoration:shadow:enabled decoration:blur:enabled decoration:active_opacity \
    general:border_size general:col.active_border animations:enabled plugin:hyprbars:bar_height \
    plugin:hyprbars:bar_text_align plugin:hyprbars:bar_buttons_alignment plugin:hyprbars:bar_text_font; do
    echo "$o = $(hyprctl getoption "$o" | head -1 | tr -s ' \t' ' ')"
  done
  for k in color-scheme accent-color icon-theme font-name text-scaling-factor cursor-size; do echo "$k = $(gs interface $k)"; done
  echo "high-contrast = $(gs a11y.interface high-contrast)"
  portal() { gdbus call --session -d org.freedesktop.portal.Desktop -o /org/freedesktop/portal/desktop -m org.freedesktop.portal.Settings.ReadOne "$@" 2>&1; }
  echo "portal-contraste = $(portal org.freedesktop.appearance contrast)"
  echo "portal-animacoes = $(portal org.gnome.desktop.interface enable-animations)"
  echo "reservado = $(hyprctl monitors -j | python3 -c 'import json,sys; print(*json.load(sys.stdin)[0]["reserved"])')"
  p=$(pgrep -f '[c]x\.qml' | head -1)
  echo "XCURSOR_SIZE = $(tr '\0' '\n' <"/proc/$p/environ" | sed -n 's/^XCURSOR_SIZE=//p')"
  grep -E '^cx_(titulo|cursor) ' ~/.config/hypr/cxos-usuario.lua ;;
esac
