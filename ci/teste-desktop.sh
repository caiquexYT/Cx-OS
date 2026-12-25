#!/usr/bin/env bash
# Só na imagem de teste do desktop (ci/leve.sh): login automático, medição, atalhos que o teste usa
# e uma senha conhecida. Nada disso vai para a ISO.
set -euo pipefail
R=${1:?raiz}

mkdir -p "$R/etc/systemd/system/getty@tty1.service.d" "$R/usr/local/bin"
printf '[Service]\nExecStart=\nExecStart=-/usr/bin/agetty --autologin cx --noclear %%I $TERM\n' > "$R/etc/systemd/system/getty@tty1.service.d/autologin.conf"
echo '[[ $(tty) == /dev/tty1 ]] && exec start-hyprland' > "$R/home/cx/.bash_profile"
install -m755 /repo/medir-linha-de-base.sh "$R/usr/local/bin/"
install -m755 /repo/ci/resistencia-dentro.sh "$R/usr/local/bin/cx-resistencia"

cat >> "$R/home/cx/.config/hypr/hyprland.lua" <<'LUA'
-- Só na imagem de teste: medição, e uma tecla que manda uma notificação.
hl.on("hyprland.start", function() hl.exec_cmd("/usr/local/bin/cx-medir") end)
hl.bind("SUPER + Z", hl.dsp.exec_cmd("notify-send 'Cx OS' 'Há uma atualização disponível.'"))
hl.bind("SUPER + J", hl.dsp.exec_cmd("/usr/local/bin/cx-abertas"))
hl.bind("SUPER + Y", hl.dsp.exec_cmd("/usr/local/bin/cx-geometria"))
hl.bind("SUPER + M", hl.dsp.exec_cmd("/usr/local/bin/cx-monitores"))
hl.bind("SUPER + F", hl.dsp.exec_cmd("touch /tmp/cx-fim"))
hl.bind("SUPER + R", hl.dsp.exec_cmd("/usr/local/bin/cx-material"))
hl.bind("SUPER + T", hl.dsp.exec_cmd("/usr/local/bin/cx-copiar"))
hl.bind("SUPER + U", hl.dsp.exec_cmd("/usr/local/bin/cx-secao"))
hl.bind("SUPER + O", hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call ajustes abrir aparencia"))
hl.bind("SUPER + W", hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call boasvindas abrir"))
hl.bind("SUPER + K", hl.dsp.exec_cmd("pkexec true"))
hl.bind("SUPER + G", hl.dsp.exec_cmd("/usr/local/bin/cx-portal"))
hl.bind("mouse:272", hl.dsp.exec_cmd("sh -c 'echo \"clique em $(hyprctl cursorpos)\" >/dev/ttyS0'"), { non_consuming = true })
hl.bind("SUPER + P", function()
  local m = hl.get_active_monitor()
  hl.monitor({ output = "", mode = "preferred", position = "auto", scale = m.scale == 1 and 1.5 or 1 })
end)
LUA
printf '%s\n' '#!/bin/sh' 'echo "abertas: $(hyprctl clients | sed -n "s/^\tclass: //p" | tr "\n" " ")" >/dev/ttyS0' > "$R/usr/local/bin/cx-abertas"
printf '%s\n' '#!/bin/sh' 'hyprctl activewindow | awk "/^\tat: /{split(\$2,a,\",\")} /^\tsize: /{split(\$2,s,\",\")} END{print \"geometria:\", a[1], a[2], s[1], s[2]}" >/dev/ttyS0' > "$R/usr/local/bin/cx-geometria"
chmod 755 "$R/usr/local/bin/cx-geometria"
# O que o portal conta aos apps sobre o visual (claro/escuro, cor, contraste).
cat > "$R/usr/local/bin/cx-portal" <<'SH'
#!/bin/sh
for k in color-scheme accent-color contrast; do
  echo "portal $k: $(gdbus call --session --dest org.freedesktop.portal.Desktop --object-path /org/freedesktop/portal/desktop \
    --method org.freedesktop.portal.Settings.ReadOne org.freedesktop.appearance $k 2>&1)" >/dev/ttyS0
done
SH
echo "cxos-compatibilidade >/dev/ttyS0" >>"$R/usr/local/bin/cx-portal"
chmod 755 "$R/usr/local/bin/cx-portal"
# Histórico ligado e um texto copiado, para a captura do Super+V.
cat > "$R/usr/local/bin/cx-copiar" <<'SH'
#!/bin/sh
pkill -x qs; sleep 1
echo '{"historicoCopia":true}' > "$HOME/.config/cxos/ajustes.json"
qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d
sleep 6
printf 'Texto copiado no teste' | wl-copy
SH
chmod 755 "$R/usr/local/bin/cx-copiar"
# Materiais da barra (tingido, depois vidro, tema escuro): troca os Ajustes e reabre a interface.
cat > "$R/usr/local/bin/cx-material" <<'SH'
#!/bin/sh
n=$(cat /tmp/cx-material 2>/dev/null || echo 0); echo $((n + 1)) > /tmp/cx-material
case $n in
  0) j='{"material":"tingido","tema":"claro"}' ;;
  *) j='{"material":"vidro","tema":"escuro"}' ;;
esac
pkill -x qs; sleep 1
echo "$j" > "$HOME/.config/cxos/ajustes.json"
echo "material: $j" >/dev/ttyS0
qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d
SH
chmod 755 "$R/usr/local/bin/cx-material"
cat > "$R/usr/local/bin/cx-monitores" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
hyprctl output create headless cx2
sleep 5
echo "--- dois monitores"; hyprctl monitors | grep ^Monitor; hyprctl layers | grep -E '^Monitor|cxos'
hyprctl output remove cx2
SH
# Abre a próxima seção dos Ajustes a cada toque (todas, sem depender de onde estão na lista).
cat > "$R/usr/local/bin/cx-secao" <<'SH'
#!/bin/sh
n=$(cat /tmp/cx-secao 2>/dev/null || echo 0); echo $((n + 1)) > /tmp/cx-secao
secao=$(echo sistema tela som notificacoes energia armazenamento desempenho bluetooth mouse teclado impressoras rede aparencia barra instalados apps inicio contas hora idioma acessibilidade privacidade atalhos atualizacoes sobre | cut -d' ' -f$((n + 1)))
echo "secao: $secao" >/dev/ttyS0
exec qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call ajustes abrir "$secao"
SH
chmod 755 "$R/usr/local/bin/cx-abertas" "$R/usr/local/bin/cx-monitores" "$R/usr/local/bin/cx-secao"
mkdir -p "$R/home/cx/.config/cxos" && touch "$R/home/cx/.config/cxos/boas-vindas"
# Aqui quem usa o desktop é o host, pelo teclado; a VM só mede antes e conta o que viu depois.
cat > "$R/usr/local/bin/cx-medir" <<'SH'
#!/usr/bin/env bash
exec >/dev/ttyS0 2>&1
grep -q 'cx\.resistencia=' /proc/cmdline && exec bash /usr/local/bin/cx-resistencia
ok=nao
for _ in $(seq 180); do hyprctl layers 2>/dev/null | grep -q 'cxos-barra' && { ok=sim; break; }; sleep 1; done
echo "shell_visivel: $ok"
sleep 60
bash /usr/local/bin/medir-linha-de-base.sh 30 '^(Hyprland|qs|quickshell)$'
echo "--- erros de configuracao"; hyprctl configerrors
echo "--- plugins"; hyprctl plugin list
echo "--- ponteiros"; hyprctl devices | sed -n '/^mice:/,/^Keyboards:/p'
echo CX-PRONTO
# Cada vez que a janela ativa muda, registra qual é e se está flutuando.
ultima=
for _ in $(seq 600); do
[ -e /tmp/cx-fim ] && break
atual=$(hyprctl activewindow 2>/dev/null | awk '/^\tclass:/{c=$2} /^\tfloating:/{f=$2} /^\tsize:/{s=$2} END{if (c) print c" floating="f" tamanho="s}')
if [ -n "$atual" ] && [ "${atual%% *}" != "${ultima%% *}" ]; then echo "janela: $atual"; ultima=$atual; fi
sleep 2
done
echo "--- log do shell"; qs -p /etc/xdg/quickshell/cxos/cx.qml log 2>&1 | grep -E "WARN|ERROR|Error" | tail -80
[ "$ok" = sim ] && echo CX-FIM || echo CX-SEM-SHELL
SH
cat > "$R/etc/systemd/system/cx-limite.service" <<'CONF'
[Unit]
ConditionKernelCommandLine=!cx.resistencia
[Service]
ExecStart=/bin/sh -c 'sleep 1500; journalctl -b --no-pager | tail -300 >/dev/ttyS0; echo CX-TIMEOUT >/dev/ttyS0'
[Install]
WantedBy=multi-user.target
CONF
chmod 755 "$R/usr/local/bin/cx-medir"
echo 'cx:teste123' | arch-chroot "$R" chpasswd # para destravar a tela e autorizar
arch-chroot "$R" systemctl enable cx-limite.service
arch-chroot "$R" chown -R cx:cx /home/cx
