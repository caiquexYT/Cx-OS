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
p = os.path.expanduser("~/.config/cxos/ajustes.json"); d = json.load(open(p))
d.update((k, json.loads(v)) for k, v in (a.split("=", 1) for a in sys.argv[1:])); json.dump(d, open(p, "w"))' "$@"
  hyprctl dispatch "hl.dsp.exec_cmd('qs -p $cx -n -d')"; sleep 10 ;;
reabrir) # reabre a interface; com argumento, VARIAVEL=valor para ela
  shift; qs -p $cx kill; sleep 2; hyprctl dispatch "hl.dsp.exec_cmd('env $* qs -p $cx -n -d')"; sleep 8 ;;
direita) hyprctl clients -j | python3 -I -c 'import json,sys
[print("direita=%d" % (w["at"][0] + w["size"][0])) for w in json.load(sys.stdin) if w["title"] == "Ajustes"]' ;;
escutar) : >/tmp/avisos.txt; setsid -f stdbuf -oL dbus-monitor --session "interface=org.freedesktop.Notifications,member=Notify" >>/tmp/avisos.txt 2>&1 ;;
ouvidos) echo "avisou=$(grep -c 'para instalar' /tmp/avisos.txt)" ;;
ler)
  for o in decoration:rounding decoration:shadow:enabled decoration:blur:enabled decoration:active_opacity \
    general:border_size general:col.active_border animations:enabled plugin:hyprbars:bar_height \
    plugin:hyprbars:bar_text_align plugin:hyprbars:bar_buttons_alignment plugin:hyprbars:bar_text_font; do
    echo "$o = $(hyprctl getoption "$o" | head -1 | tr -s ' \t' ' ')"
  done
  for k in color-scheme accent-color icon-theme font-name text-scaling-factor cursor-size; do echo "$k = $(gs interface $k)"; done
  echo "high-contrast = $(gs a11y.interface high-contrast)"
  echo "reservado = $(hyprctl monitors -j | python3 -c 'import json,sys; print(*json.load(sys.stdin)[0]["reserved"])')"
  p=$(pgrep -f '[c]x\.qml' | head -1)
  echo "XCURSOR_SIZE = $(tr '\0' '\n' <"/proc/$p/environ" | sed -n 's/^XCURSOR_SIZE=//p')"
  grep -E '^cx_(titulo|cursor) ' ~/.config/hypr/cxos-usuario.lua ;;
esac
