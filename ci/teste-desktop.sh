#!/usr/bin/env bash
# Só na imagem de teste do desktop (ci/leve.sh): login automático, medição, atalhos que o teste usa
# e uma senha conhecida. Nada disso vai para a ISO.
set -euo pipefail
R=${1:?raiz}

mkdir -p "$R/etc/systemd/system/getty@tty1.service.d" "$R/usr/local/bin"
printf '[Service]\nExecStart=\nExecStart=-/usr/bin/agetty --autologin cx --noclear %%I $TERM\n' > "$R/etc/systemd/system/getty@tty1.service.d/autologin.conf"
echo '[[ $(tty) == /dev/tty1 ]] && exec start-hyprland' > "$R/home/cx/.bash_profile"
install -m755 /repo/medir-linha-de-base.sh "$R/usr/local/bin/"
install -m755 /repo/ci/log-shell.sh "$R/usr/local/bin/cx-log-shell"
install -m755 /repo/ci/resistencia-dentro.sh "$R/usr/local/bin/cx-resistencia"
install -m755 /repo/ci/repouso-dentro.sh "$R/usr/local/bin/cx-repouso"
install -Dm644 /repo/ci/atspi.py "$R/usr/local/share/cx-teste/atspi.py"
install -Dm644 /repo/ci/portal-tela.py "$R/usr/local/share/cx-teste/portal-tela.py"
install -m755 /repo/ci/notch-dentro.sh "$R/usr/local/bin/cx-notch"
# Personalização (ci/personalizacao.sh): as etapas dos aceites e a parte que precisa de root.
install -m755 /repo/ci/personalizacao-dentro.py "$R/usr/local/bin/cx-pers"
cat > "$R/usr/local/bin/cx-pers-root" <<'SH'
#!/bin/sh
# Só na imagem de teste: troca padrões instalados (como uma atualização faria) ou faz a interface travar.
set -eu
p=/etc/xdg/quickshell/cxos/cx/Preferencias.qml
c=/etc/xdg/quickshell/cxos/cx.qml
case $1 in
  padrao-novo)
    cp "$p" /root/Preferencias.qml.original
    sed -i 's/property string destaque: "#2b2d31"/property string destaque: "#27793f"/; s/property bool barraCentro: true/property bool barraCentro: false/' "$p"
    grep -q 'property string destaque: "#27793f"' "$p"
    grep -q 'property bool barraCentro: false' "$p" ;;
  padrao-velho) cp /root/Preferencias.qml.original "$p" ;;
  travar)
    cp "$c" /root/cx.qml.original
    sed -i '/^ShellRoot {/a\    readonly property bool travaDeTeste: { if (Preferencias.bloqueioMensagem === "TRAVAR") while (true) {} return true; }' "$c"
    grep -q travaDeTeste "$c" ;;
  destravar) cp /root/cx.qml.original "$c" ;;
  api-nova) # como um Cx OS seguinte, com uma API menor a mais
    cp /usr/lib/cxos/componente /root/componente.original
    sed -i 's/^API = (1, 0)$/API = (1, 1)/' /usr/lib/cxos/componente
    grep -q '^API = (1, 1)$' /usr/lib/cxos/componente ;;
  api-atual) cp /root/componente.original /usr/lib/cxos/componente ;;
esac
SH
chmod 755 "$R/usr/local/bin/cx-pers-root"
# M-18 e T-01: bateria de mentira (um UPower falso) e rede ligada e desligada pelo teste.
cat >"$R/usr/local/bin/cx-bateria-falsa" <<'SH'
#!/bin/sh
u="gdbus call --system -d org.freedesktop.UPower -o /org/freedesktop/UPower -m org.freedesktop.DBus.Mock"
tela=/org/freedesktop/UPower/devices/DisplayDevice
if [ "${1:-}" = baixa ]; then exec $u.SetDeviceProperties $tela "{'Percentage': <10.0>}"; fi
# ci/notch.sh: ligar e tirar o carregador.
case ${1:-} in
tomada) $u.SetDeviceProperties $tela "{'State': <uint32 1>}"
  exec $u.UpdateProperties org.freedesktop.UPower "{'OnBattery': <false>}" ;;
solta) $u.SetDeviceProperties $tela "{'State': <uint32 2>}"
  exec $u.UpdateProperties org.freedesktop.UPower "{'OnBattery': <true>}" ;;
esac
systemctl mask --runtime upower; systemctl stop upower
setsid -f python3 -m dbusmock --system --template upower -p '{"OnBattery": true}' >/tmp/upower-falso.log 2>&1
gdbus wait --system --timeout 20 org.freedesktop.UPower
$u.SetupDisplayDevice 2 2 80.0 80.0 100.0 5.0 14400 0 true battery-good-symbolic 1
gdbus call --system -d org.freedesktop.UPower -o $tela -m org.freedesktop.DBus.Mock.AddProperty org.freedesktop.UPower.Device PowerSupply "<true>"
SH
cat >"$R/usr/local/bin/cx-bateria-real" <<'SH'
#!/bin/sh
pkill -f 'dbusmock --system --template upower'; systemctl unmask --runtime upower; systemctl start upower
SH
chmod 755 "$R/usr/local/bin/cx-bateria-falsa" "$R/usr/local/bin/cx-bateria-real"
# um programa que demora a abrir, para a barra mostrar "Abrindo" (M-18)
printf '[Desktop Entry]\nType=Application\nName=Programa Lento\nIcon=org.gnome.Calculator\nExec=sh -c "sleep 8; exec gnome-calculator"\n' >"$R/usr/share/applications/cx-teste-lento.desktop"
# no barramento do sistema, chamar os métodos de teste do UPower falso precisa de permissão
mkdir -p "$R/etc/dbus-1/system.d"
echo '<busconfig><policy user="root"><allow send_destination="org.freedesktop.UPower"/></policy></busconfig>' >"$R/etc/dbus-1/system.d/cx-teste-upower.conf"
mkdir -p "$R/etc/sudoers.d"
echo 'cx ALL=(root) NOPASSWD: /usr/local/bin/cx-bateria-falsa, /usr/local/bin/cx-bateria-real, /usr/bin/nmcli, /usr/lib/cxos/importar-wifi, /usr/local/bin/cx-pers-root' >"$R/etc/sudoers.d/cx-teste"
chmod 440 "$R/etc/sudoers.d/cx-teste"

cat >> "$R/home/cx/.config/hypr/hyprland.lua" <<'LUA'
-- Só na imagem de teste: medição, e uma tecla que manda uma notificação.
-- Super+Ctrl+Alt: combinação que o Windows não usa, para não atropelar os atalhos de verdade.
hl.on("hyprland.start", function() hl.exec_cmd("/usr/local/bin/cx-medir") end)
hl.bind("SUPER + CTRL + ALT + Z", hl.dsp.exec_cmd("notify-send 'Cx OS' 'Há uma atualização disponível.'"))
hl.bind("SUPER + CTRL + ALT + J", hl.dsp.exec_cmd("/usr/local/bin/cx-abertas"))
hl.bind("SUPER + CTRL + ALT + Y", hl.dsp.exec_cmd("/usr/local/bin/cx-geometria"))
hl.bind("SUPER + CTRL + ALT + M", hl.dsp.exec_cmd("/usr/local/bin/cx-monitores"))
hl.bind("SUPER + CTRL + ALT + F", hl.dsp.exec_cmd("touch /tmp/cx-fim"))
hl.bind("SUPER + CTRL + ALT + R", hl.dsp.exec_cmd("/usr/local/bin/cx-material"))
hl.bind("SUPER + CTRL + ALT + T", hl.dsp.exec_cmd("/usr/local/bin/cx-copiar"))
hl.bind("SUPER + CTRL + ALT + U", hl.dsp.exec_cmd("/usr/local/bin/cx-secao"))
hl.bind("SUPER + CTRL + ALT + O", hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call ajustes abrir aparencia"))
hl.bind("SUPER + CTRL + ALT + W", hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call boasvindas abrir"))
hl.bind("SUPER + CTRL + ALT + K", hl.dsp.exec_cmd("pkexec true"))
hl.bind("SUPER + CTRL + ALT + G", hl.dsp.exec_cmd("/usr/local/bin/cx-fundo"))
hl.bind("SUPER + CTRL + ALT + B", hl.dsp.exec_cmd("/usr/local/bin/cx-video"))
hl.bind("SUPER + CTRL + ALT + C", hl.dsp.exec_cmd("/usr/local/bin/cx-cores"))
hl.bind("SUPER + CTRL + ALT + H", hl.dsp.exec_cmd("/usr/local/bin/cx-coberto"))
hl.bind("SUPER + CTRL + ALT + X", hl.dsp.exec_cmd("/usr/local/bin/cx-portal"))
hl.bind("mouse:272", hl.dsp.exec_cmd("sh -c 'echo \"clique em $(hyprctl cursorpos)\" >/dev/ttyS0'"), { non_consuming = true })
hl.bind("SUPER + CTRL + ALT + P", function()
  local m = hl.get_active_monitor()
  hl.monitor({ output = "", mode = "preferred", position = "auto", scale = m.scale == 1 and 1.5 or 1 })
end)
hl.bind("SUPER + CTRL + ALT + E", hl.dsp.exec_cmd("/usr/local/bin/cx-estado"))
hl.bind("SUPER + CTRL + ALT + A", hl.dsp.exec_cmd("/usr/local/bin/cx-gravado"))
hl.bind("SUPER + CTRL + ALT + S", hl.dsp.exec_cmd("/usr/local/bin/cx-reabrir"))
hl.bind("SUPER + CTRL + ALT + I", hl.dsp.exec_cmd("sh -c '/usr/local/bin/cx-log-shell >/dev/ttyS0; systemctl reboot'"))
hl.bind("SUPER + CTRL + ALT + D", hl.dsp.exec_cmd("/usr/local/bin/cx-pendrive"))
hl.bind("SUPER + CTRL + ALT + Q", hl.dsp.exec_cmd("/usr/local/bin/cx-impressora"))
hl.bind("SUPER + CTRL + ALT + N", hl.dsp.exec_cmd("/usr/local/bin/cx-wifi"))
hl.bind("SUPER + CTRL + ALT + V", hl.dsp.exec_cmd("/usr/local/bin/cx-suspender"))
hl.bind("SUPER + CTRL + ALT + L", hl.dsp.exec_cmd("/usr/local/bin/cx-arquivos"))
-- Números e não F1..F7: Ctrl+Alt+F troca de terminal virtual e tira a sessão da tela.
hl.bind("SUPER + CTRL + ALT + 1", hl.dsp.exec_cmd("/usr/local/bin/cx-cap"))
hl.bind("SUPER + CTRL + ALT + SHIFT + J", hl.dsp.exec_cmd("/usr/local/bin/cx-janelas"))
hl.bind("SUPER + CTRL + ALT + SHIFT + K", hl.dsp.exec_cmd("/usr/local/bin/cx-p0"))
hl.bind("SUPER + CTRL + ALT + SHIFT + L", hl.dsp.exec_cmd("/usr/local/bin/cx-ativa"))
hl.bind("SUPER + CTRL + ALT + SHIFT + M", hl.dsp.exec_cmd("/usr/local/bin/cx-restaurar"))
hl.bind("SUPER + CTRL + ALT + SHIFT + N", hl.dsp.exec_cmd("sh -c 'echo ENERGIA: $(powerprofilesctl get) >/dev/ttyS0'"))
hl.bind("SUPER + CTRL + ALT + SHIFT + P", hl.dsp.exec_cmd("/usr/local/bin/cx-v11"))
hl.bind("SUPER + CTRL + ALT + SHIFT + Q", hl.dsp.exec_cmd("/usr/local/bin/cx-notch"))
hl.bind("SUPER + CTRL + ALT + SHIFT + R", hl.dsp.exec_cmd("/usr/local/bin/cx-memoria"))
hl.bind("SUPER + CTRL + ALT + SHIFT + W", hl.dsp.exec_cmd("/usr/local/bin/cx-lingua"))
hl.bind("SUPER + CTRL + ALT + SHIFT + V", hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call aparencia mudar desenho '\"placa\"'"))
hl.bind("SUPER + CTRL + ALT + SHIFT + U", hl.dsp.exec_cmd("/usr/local/bin/cx-ip"))
hl.bind("SUPER + CTRL + ALT + SHIFT + S", hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call ajustes abrir desempenho"))
hl.bind("SUPER + CTRL + ALT + SHIFT + T", hl.dsp.exec_cmd("sh -c 'qs -p /etc/xdg/quickshell/cxos/cx.qml log 2>&1 | grep -E \"WARN|ERROR\" | tail -30 | sed \"s/^/LEVEZA: /\" >/dev/ttyS0'"))
hl.bind("SUPER + CTRL + ALT + 2", hl.dsp.exec_cmd("mpv --really-quiet --no-video 'av://lavfi:sine=frequency=880:duration=25'"))
hl.bind("SUPER + CTRL + ALT + 3", hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call captura pausar"))
hl.bind("SUPER + CTRL + ALT + 4", hl.dsp.exec_cmd("/usr/local/bin/cx-editar"))
hl.bind("SUPER + CTRL + ALT + 5", hl.dsp.exec_cmd("/usr/local/bin/cx-fundo-cap"))
hl.bind("SUPER + CTRL + ALT + 6", hl.dsp.exec_cmd("/usr/local/bin/cx-ocr"))
hl.bind("SUPER + CTRL + ALT + 7", hl.dsp.exec_cmd("/usr/local/bin/cx-rede"))
hl.bind("SUPER + CTRL + ALT + 8", hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call ajustes abrir captura"))
hl.bind("SUPER + CTRL + ALT + 9", hl.dsp.exec_cmd("/usr/local/bin/cx-escala"))
hl.bind("SUPER + CTRL + ALT + 0", hl.dsp.exec_cmd("/usr/local/bin/cx-duas"))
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
# Grava ajustes no formato da pessoa (só o que difere do padrão). 2º argumento: contraste aceito de propósito.
cat > "$R/usr/local/bin/cx-ajustes" <<'SH'
#!/bin/sh
mkdir -p "$HOME/.config/cxos/usuario"
printf '{"formato":2,"mudancas":%s,"excecoes":%s}\n' "$1" "${2:-{\}}" > "$HOME/.config/cxos/usuario/ajustes.json"
SH
chmod 755 "$R/usr/local/bin/cx-ajustes"
# Histórico ligado e um texto copiado, para a captura do Super+V.
cat > "$R/usr/local/bin/cx-copiar" <<'SH'
#!/bin/sh
pkill -x qs; sleep 1
cx-ajustes '{"historicoCopia":true}'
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
cx-ajustes "$j"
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
# Fundo animado: a VM não tem 3D, então o processador desenha (pior caso). Mede no começo e 7 minutos
# depois; a diferença de memória mostra se há vazamento (quickshell #1158). Depois, com janela maximizada.
cat > "$R/usr/local/bin/cx-fundo" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
pkill -x qs; sleep 2
CXOS_ANIMAR=1 qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d
sleep 30
echo "--- fundo animado"; bash /usr/local/bin/medir-linha-de-base.sh 30 '^(Hyprland|qs)$'
sleep 330
echo "--- fundo animado, 7 min depois"; bash /usr/local/bin/medir-linha-de-base.sh 30 '^(Hyprland|qs)$'
echo CX-FUNDO
SH
cat > "$R/usr/local/bin/cx-coberto" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
sleep 5
echo "--- fundo com uma janela aberta"; bash /usr/local/bin/medir-linha-de-base.sh 30 '^(Hyprland|qs)$'
echo CX-COBERTO
SH
# Um vídeo de verdade tocando (sem 3D, como em PC sem driver de vídeo): abriu janela? o que o mpv disse?
cat > "$R/usr/local/bin/cx-video" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
ffmpeg -loglevel error -y -f lavfi -i testsrc=size=1280x720:rate=30 -t 10 -preset ultrafast -pix_fmt yuv420p /tmp/video.mp4
mpv --no-audio --loop --log-file=/tmp/mpv.log /tmp/video.mp4 >/tmp/mpv.saida 2>&1 &
sleep 20
echo "--- video: janelas=$(hyprctl clients | grep -c 'class: mpv') mpv=$(pgrep -cx mpv)"
cat /tmp/mpv.saida | head -30
grep -E '\[(e|f|w)\]' /tmp/mpv.log | head -30
echo "--- fim do mpv.log"; tail -25 /tmp/mpv.log | cut -c1-200
echo CX-VIDEO
SH
chmod 755 "$R/usr/local/bin/cx-video"
# Cada toque troca as cores nos Ajustes (claro, escuro, destaques e à mão) e reabre a interface.
cat > "$R/usr/local/bin/cx-cores" <<'SH'
#!/bin/sh
n=$(cat /tmp/cx-cor 2>/dev/null || echo 0); echo $((n + 1)) > /tmp/cx-cor
e=
case $n in
  0) j='{}' ;; # preto de fábrica
  1) j='{"tema":"claro","destaque":"#a8531f"}' ;;
  2) j='{"tema":"escuro","destaque":"#7455b5"}' ;;
  3) j='{"tema":"claro","corFundo":"#808080"}' ;;
  4) j='{"tema":"claro","corFundo":"#2f8a4a","corTexto":"#ffffff"}'; e='{"corTexto":"#ffffff"}' ;; # pouco contraste, de propósito
  5) j='{"papel":"/etc/xdg/quickshell/cxos/assets/amanhecer.webp"}' ;; # dia e hora sobre uma foto
  6) j='{"papel":"/etc/xdg/quickshell/cxos/assets/amanhecer.webp","mostrarDiaHora":false}' ;;
  *) j='{}' ;;
esac
pkill -x qs; sleep 1
cx-ajustes "$j" "$e"
echo "cores: $j" >/dev/ttyS0
qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d
SH
chmod 755 "$R/usr/local/bin/cx-cores"
chmod 755 "$R/usr/local/bin/cx-abertas" "$R/usr/local/bin/cx-monitores" "$R/usr/local/bin/cx-secao" "$R/usr/local/bin/cx-fundo" "$R/usr/local/bin/cx-coberto"
# Como no computador instalado (final.sh e services-systemd.conf): firewall, impressoras de rede pelo mDNS.
install -m644 /repo/distro/instalador/nftables.conf "$R/etc/nftables.conf"
sed -i '/^hosts:/ s/resolve/mdns_minimal [NOTFOUND=return] resolve/' "$R/etc/nsswitch.conf"
arch-chroot "$R" systemctl enable nftables.service avahi-daemon.service
sed -i 's/^LogLevel .*/LogLevel debug/' "$R/etc/cups/cupsd.conf" # para saber por que a 1ª impressão falha
# Wi-Fi simulado (mac80211_hwsim): wlan1 é o roteador "CasaCx", wlan0 é o do computador.
printf '%s\n' interface=wlan1 ssid=CasaCx hw_mode=g channel=6 wpa=2 wpa_key_mgmt=WPA-PSK rsn_pairwise=CCMP wpa_passphrase=senha-da-casa >"$R/etc/hostapd-cx.conf"
printf '[keyfile]\nunmanaged-devices=interface-name:wlan1\n' >"$R/etc/NetworkManager/conf.d/cx-teste.conf"
cat > "$R/etc/systemd/system/cx-wifi.service" <<'CONF'
[Unit]
After=nftables.service
[Service]
ExecStartPre=/usr/bin/modprobe mac80211_hwsim radios=2
ExecStartPre=/bin/sh -c 'sleep 2; ip addr add 192.168.77.1/24 dev wlan1'
ExecStart=/usr/bin/hostapd /etc/hostapd-cx.conf
ExecStartPost=/bin/sh -c 'sleep 3; dnsmasq --interface=wlan1 --bind-interfaces --dhcp-range=192.168.77.10,192.168.77.50 --port=0'
# O roteador roda na mesma máquina: o firewall do Cx OS barraria o pedido de endereço que chega nele.
ExecStartPost=/usr/bin/nft insert rule inet filtro entrada iifname wlan1 accept
[Install]
WantedBy=multi-user.target
CONF
arch-chroot "$R" systemctl enable cx-wifi.service
# O disco de teste já encheu no meio de uma rodada: a cada 30 s, o espaço livre e o que mais ocupa.
cat > "$R/usr/local/bin/cx-disco" <<'SH'
#!/bin/sh
while sleep 30; do
  echo "DISCO: $(df -m --output=avail / | tail -1 | tr -d ' ')M $(du -xsm /var/log /var/lib /var/spool /var/cache /home 2>/dev/null | awk '{printf "%s=%s ", $2, $1}')" >/dev/ttyS0
  if [ -f /tmp/cx-impressora-falhou ]; then
    rm /tmp/cx-impressora-falhou
    { echo "CUPS:"; grep -viE "connection|https session|encrypted" /var/log/cups/error_log | tail -50; ls -l /var/log/cups; } >/dev/ttyS0 2>&1
  fi
done
SH
chmod 755 "$R/usr/local/bin/cx-disco"
printf '%s\n' '[Service]' 'ExecStart=/usr/local/bin/cx-disco' '[Install]' 'WantedBy=multi-user.target' >"$R/etc/systemd/system/cx-disco.service"
arch-chroot "$R" systemctl enable cx-disco.service
cat > "$R/usr/local/bin/cx-pendrive" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
for i in $(seq 20); do d=$(lsblk -rno NAME,LABEL | awk '$2=="PENDRIVE"{print $1; exit}'); [ -n "$d" ] && break; sleep 1; done
gio mount -d "/dev/$d" # o que o gerenciador de arquivos faz ao clicar no pendrive
m=$(findmnt -rno TARGET "/dev/$d")
if [ -n "$m" ] && echo ok >"$m/arquivo" && sync; then echo "PENDRIVE: gravado em $m $(cat "$m/arquivo")"; gio mount -u "$m"; else echo "PENDRIVE: falhou d=$d m=$m"; fi
SH
cat > "$R/usr/local/bin/cx-impressora" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
# -n localhost: o ippeveprinter 2.4.21 responde "Bad Host" a "localhost" (que é como o CUPS chama um serviço
# desta mesma máquina) se o nome dele for outro. Impressora de verdade tem o próprio nome e não passa por isto.
ippeveprinter -v -n localhost -p 8631 "Cx Teste" >/tmp/ipp.log 2>&1 &
for i in $(seq 30); do p=$(lpstat -e 2>/dev/null | grep -i cx_teste | head -1); [ -n "$p" ] && break; sleep 1; done
echo "IMPRESSORA-ACHADA: $p"
echo "página de teste do Cx OS" >/tmp/teste.txt
# Aqui a impressora é esta própria máquina: o nome dela na rede (.local) tem de responder, e o teste de IP
# manual, logo antes, acabou de trocar o endereço. A resposta fica no registro, para explicar uma falha.
nome="$(uname -n).local"
for i in $(seq 30); do getent ahostsv4 "$nome" >/dev/null && break; sleep 1; done
echo "IMPRESSORA-NOME: $nome=$(getent ahosts "$nome" | awk '{print $1}' | sort -u | tr '\n' ' ')aqui=$(ip -br addr | awk '$1!="lo"{print $1"="$3}' | tr '\n' ' ')"
# A fila temporária do CUPS às vezes ainda não está pronta na 1ª vez ("arquivo inexistente"): tenta de novo e registra.
for t in 1 2 3 4 5 6; do
  lp -d "$p" /tmp/teste.txt && break
  echo "IMPRESSORA-TENTATIVA: $t falhou"
  # O motivo, logo depois da falha (antes que o registro encha de repetições), e a fila de novo.
  grep -iE "no such|temporary|cups-driverless|ppd|$p" /var/log/cups/error_log | grep -v "Get-Printer-Attributes" | tail -25
  lpadmin -x "$p" 2>/dev/null; sleep 10
done
for i in $(seq 30); do grep -qE "Print-Job|Send-Document" /tmp/ipp.log && break; sleep 1; done
if grep -qE "Print-Job|Send-Document" /tmp/ipp.log; then echo "IMPRESSORA: recebeu"; else echo "IMPRESSORA: nao recebeu"; touch /tmp/cx-impressora-falhou; lpstat -W all -o; lpstat -l -p; lpstat -v; journalctl -b --no-pager -u cups.service | grep -viE "connection|https session|encrypted" | tail -60; tail -8 /tmp/ipp.log; fi
cancel -a -x 2>/dev/null; lpadmin -x "$p" 2>/dev/null; pkill -x ippeveprinter
sleep 15; echo "IMPRESSORA-DEPOIS: cpu=$(ps -o %cpu= -C cupsd | tr -d ' ') registro=$(stat -c %s /var/log/cups/error_log) limite=$(grep '^MaxLogSize' /etc/cups/cupsd.conf | tr ' ' '_')"
SH
cat > "$R/usr/local/bin/cx-wifi" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
nmcli dev wifi rescan 2>/dev/null; sleep 3
echo "WIFI: $(nmcli -t -f SSID,SECURITY dev wifi list | tr '\n' ' ')"
qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call ajustes abrir rede
SH
cat > "$R/usr/local/bin/cx-suspender" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
echo "SUSPENDENDO"
systemctl suspend; sleep 30
echo "ACORDOU: qs=$(pgrep -cx qs) hypr=$(hyprctl monitors | grep -c '^Monitor')"
journalctl -b --no-pager -k | grep -E "PM:|suspend|resume" | tail -10
SH
# Dois cliques num arquivo (gio open, como o gerenciador): qual programa abre cada tipo. O mp3 toca um tom,
# que o ci/leve.sh confere na saída de som da máquina virtual.
cat > "$R/usr/local/bin/cx-arquivos" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
mkdir -p /tmp/arquivos && cd /tmp/arquivos || exit
wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.8
echo "um texto" >a.txt; printf 'a,b\n1,2\n' >planilha.csv
ffmpeg -loglevel error -y -f lavfi -i testsrc=size=640x360 -frames:v 1 a.jpg
ffmpeg -loglevel error -y -f lavfi -i testsrc=size=640x360 -t 8 -pix_fmt yuv420p a.mp4
ffmpeg -loglevel error -y -f lavfi -i sine=frequency=440:duration=8 a.mp3
bsdtar -a -cf a.zip a.txt
for f in pdf docx; do soffice --headless --convert-to "$f" a.txt >/dev/null 2>&1; done
soffice --headless --convert-to xlsx planilha.csv >/dev/null 2>&1; mv planilha.xlsx a.xlsx
printf '%s' '<?xml version="1.0" encoding="UTF-8"?><office:document xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:draw="urn:oasis:names:tc:opendocument:xmlns:drawing:1.0" xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" xmlns:svg="urn:oasis:names:tc:opendocument:xmlns:svg-compatible:1.0" office:version="1.2" office:mimetype="application/vnd.oasis.opendocument.presentation"><office:body><office:presentation><draw:page draw:name="p1"><draw:frame svg:x="1cm" svg:y="1cm" svg:width="20cm" svg:height="3cm"><draw:text-box><text:p>Cx OS</text:p></draw:text-box></draw:frame></draw:page></office:presentation></office:body></office:document>' >a.fodp
soffice --headless --convert-to pptx a.fodp >/dev/null 2>&1
for f in a.txt a.jpg a.pdf a.mp4 a.mp3 a.zip a.docx a.xlsx a.pptx; do
  antes=$(hyprctl clients | grep -c '^Window')
  gio open "$f" >/dev/null 2>&1 &
  for i in $(seq 40); do [ "$(hyprctl clients | grep -c '^Window')" -gt "$antes" ] && break; sleep 1; done
  sleep 6
  # A janela de abertura do LibreOffice se chama "soffice": esperar a do programa (Writer, Calc).
  for i in $(seq 30); do classe=$(hyprctl activewindow | awk '$1=="class:"{print $2}'); [ "$classe" = soffice ] || break; sleep 1; done
  pid=$(hyprctl activewindow | awk '$1=="pid:"{print $2}')
  echo "ARQUIVO: ${f##*.} abriu=$classe titulo=$(hyprctl activewindow | sed -n 's/^\ttitle: //p')"
  # Fecha a janela como a pessoa: matar o processo fazia o LibreOffice abrir a "Recuperação de documentos".
  [ "${pid:-0}" -gt 1 ] && [ "$(hyprctl clients | grep -c '^Window')" -gt "$antes" ] && hyprctl dispatch 'hl.dsp.window.close()' >/dev/null
  sleep 3
done
echo CX-ARQUIVOS
SH
chmod 755 "$R/usr/local/bin/cx-arquivos"
# Capturas e gravações (ci/captura.sh): quantas há, a última gravação (duração, áudio, volume) e o estado.
cat > "$R/usr/local/bin/cx-cap" <<'SH'
#!/bin/sh
f="$(xdg-user-dir PICTURES)/Cx OS/Capturas de tela"; v="$(xdg-user-dir VIDEOS)/Cx OS/Gravações de tela"
ultimo=$(ls -t "$v"/*.mp4 2>/dev/null | head -1)
dur= som= vol= luz=
if [ -n "$ultimo" ]; then
  dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$ultimo" | cut -d. -f1)
  som=$(ffprobe -v error -show_entries stream=codec_name -of csv=p=0 "$ultimo" | tr '\n' ',')
  vol=$(ffmpeg -hide_banner -nostdin -i "$ultimo" -vn -af volumedetect -f null - 2>&1 | sed -n 's/.*max_volume: \(-\?[0-9]*\).*/\1/p')
  luz=$(ffmpeg -v error -nostdin -ss 1 -i "$ultimo" -an -frames:v 1 -vf signalstats,metadata=print:file=- -f null - 2>/dev/null | sed -n 's/.*signalstats.YMAX=//p' | head -1)
fi
camadas=$(hyprctl layers | grep -o 'namespace: [a-z-]*' | awk '{print $2}' | sort -u | tr '\n' ' ')
foto=$(ls -t "$f"/* 2>/dev/null | head -1)
dim=$([ -n "$foto" ] && ffprobe -v error -show_entries stream=width,height -of csv=p=0 "$foto")
echo "cap: livre=$(df -m --output=avail "$HOME" | tail -1 | tr -d ' ')M luz=$luz dim=$dim selecoes=$(hyprctl layers | grep -c 'namespace: cxos-selecao') fotos=$(ls "$f" 2>/dev/null | wc -l) videos=$(ls "$v"/*.mp4 2>/dev/null | wc -l) dur=$dur som=$som vol=$vol gravar=$(/usr/lib/cxos/gravar estado | tr ' ' '_') clip=$(wl-paste --list-types 2>/dev/null | head -2 | tr '\n' ',') camadas=$camadas" >/dev/ttyS0
r="$XDG_RUNTIME_DIR/cxos-gravacao"
case $(/usr/lib/cxos/gravar estado) in parado* | gravando*) ;; *)
  { df -h /home "$XDG_RUNTIME_DIR"; ls -l "$r" "$v"; tail -15 "$r/wf.log"; } >/dev/ttyS0 2>&1 ;;
esac
SH
# Foco, monitor e tela cheia (ci/janelas.sh): um passo por toque.
cat > "$R/usr/local/bin/cx-janelas" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
n=$(($(cat /tmp/cx-passo 2>/dev/null || echo 0) + 1)); echo $n >/tmp/cx-passo
ativa() { hyprctl activewindow | awk '$1=="class:"{print $2}'; }
onde() { hyprctl clients | awk -v c="$1" 'function fim(){if (cl==c) print c " monitor=" m " cheia=" f} /^Window/{fim(); cl=m=f=""} /^\tmonitor:/{m=$2} /^\tclass:/{cl=$2} /^\tfullscreen:/{f=$2} END{fim()}' | head -1; }
case $n in
  1)
    gnome-text-editor --new-window >/dev/null 2>&1 &
    sleep 6; a=$(ativa)
    for i in $(seq 20); do notify-send -a Teste "aviso $i" "o foco não pode sair"; sleep 0.3; done
    hyprctl output create headless CX-B >/dev/null; sleep 3
    echo "FOCO: antes=$a depois=$(ativa) " ;;
  2)
    hyprctl dispatch 'hl.dsp.window.move({ monitor = "CX-B" })' >/dev/null; sleep 2
    echo "LEVOU: $(onde org.gnome.TextEditor)"
    hyprctl output remove CX-B >/dev/null; sleep 3; echo "SAIU: $(onde org.gnome.TextEditor) "
    hyprctl output create headless CX-B >/dev/null; sleep 4; echo "VOLTOU: $(onde org.gnome.TextEditor) " ;;
  3)
    hyprctl output remove CX-B >/dev/null; sleep 2
    hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "fullscreen", action = "set" })' >/dev/null ;;
  4)
    echo "CHEIA: editor=$(onde org.gnome.TextEditor | cut -d' ' -f2-) dialogo=$(hyprctl clients | grep -c 'class: xdg-desktop-portal-gtk')" ;;
  5) pkill -f gnome-text-editor; rm -f /tmp/cx-passo ;;
esac
SH
chmod 755 "$R/usr/local/bin/cx-janelas"

# P0 da lista mestre (ci/p0.sh): dez programas de tipos diferentes, monitor em 20 ciclos, tela cheia em
# três apps, digitação com avisos, bandeja e o fechar vermelho. Um passo por toque.
e="$R/usr/local/share/cx-teste"; mkdir -p "$e/electron"
pacman -Syu --noconfirm --needed mingw-w64-gcc >/dev/null # só para montar o programa de Windows do teste (-u: o repositório cxos local ainda não foi sincronizado)
# D-12: os pacotes que o botão do driver da NVIDIA instala têm de existir nos repositórios.
if pacman -Si nvidia-open nvidia-utils >/dev/null; then echo "PASSOU D-12: pacotes do driver da NVIDIA existem"; else echo "ERRO D-12: pacote da NVIDIA não encontrado"; fi
# D-24: as fontes com as mesmas medidas entram no lugar das da Microsoft.
f=$(arch-chroot "$R" sh -c 'for f in Calibri Cambria Arial "Times New Roman"; do printf "%s=%s; " "$f" "$(fc-match -f "%{family[0]}" "$f")"; done')
if [ "$f" = "Calibri=Carlito; Cambria=Caladea; Arial=Liberation Sans; Times New Roman=Liberation Serif; " ]; then echo "PASSOU D-24: $f"; else echo "ERRO D-24: $f"; fi
x86_64-w64-mingw32-gcc -mwindows -O2 /repo/ci/bandeja-wine.c -o "$e/bandeja.exe" -lshell32
printf '{"name":"cx-teste-electron","version":"1.0.0","main":"main.js"}\n' >"$e/electron/package.json"
ffmpeg -loglevel error -y -f lavfi -i color=white:s=32x32 -frames:v 1 "$e/electron/icone.png"
cat >"$e/electron/main.js" <<'JS'
const { app, BrowserWindow, Tray } = require('electron');
let tray;
app.whenReady().then(() => {
  tray = new Tray(__dirname + '/icone.png');
  tray.setToolTip('Cx Teste');
  const w = new BrowserWindow({ width: 640, height: 400 });
  w.loadURL('data:text/html,<title>Electron</title><h1>Electron</h1><p style=font-size:28px>Texto de leitura do teste</p>');
});
app.on('window-all-closed', () => app.quit());
JS
cat >"$e/marionette.py" <<'PY'
# D-07: roda no Firefox o mesmo código dos menus "Importar de arquivo HTML" e "Importar de um arquivo" (senhas).
import json, socket, time

def ler(s):
    n = b""
    while not n.endswith(b":"):
        c = s.recv(1); assert c; n += c
    t, d = int(n[:-1]), b""
    while len(d) < t:
        c = s.recv(t - len(d)); assert c; d += c
    return json.loads(d)

def pedir(s, comando, args, i=[0]):
    i[0] += 1
    m = json.dumps([0, i[0], comando, args]).encode()
    s.sendall(str(len(m)).encode() + b":" + m)
    _, _, erro, resposta = ler(s)
    if erro:
        raise SystemExit(f"{comando}: {erro.get('message')}")
    return resposta

for _ in range(60):
    try:
        s = socket.create_connection(("127.0.0.1", 2828), 30); break
    except OSError:
        time.sleep(1)
ler(s)
pedir(s, "WebDriver:NewSession", {})
pedir(s, "Marionette:SetContext", {"value": "chrome"})
js = """
const [html, csv, fim] = arguments;
const de = m => ChromeUtils.importESModule("resource://gre/modules/" + m + ".sys.mjs")[m];
(async () => {
  await de("BookmarkHTMLUtils").importFromFile(html);
  const f = await de("PlacesUtils").bookmarks.fetch({ url: "https://cxos-exemplo.invalid/" });
  await de("LoginCSVImport").importFromCSV(csv);
  const s = (await Services.logins.getAllLogins()).filter(l => l.origin == "https://cxos-exemplo.invalid" && l.username == "ana");
  fim(`favoritos=${f ? 1 : 0} senhas=${s.length}`);
})().catch(e => fim("erro " + e));
"""
r = pedir(s, "WebDriver:ExecuteAsyncScript", {"script": js, "args": ["/tmp/favoritos.html", "/tmp/senhas.csv"]})
print(r["value"])
PY
cat >"$e/qt.qml" <<'QML'
import QtQuick
import QtQuick.Controls
ApplicationWindow { visible: true; width: 500; height: 300; title: "Qt"; Column { anchors.centerIn: parent; Label { text: "Qt" } Button { text: "Botão de teste" } } }
QML
cat > "$R/usr/local/bin/cx-ativa" <<'SH'
#!/bin/sh
echo "ATIVA: $(hyprctl activewindow | awk '$1=="class:"{print $2}')" >/dev/ttyS0
SH
cat > "$R/usr/local/bin/cx-p0" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
n=$(($(cat /tmp/cx-p0 2>/dev/null || echo 0) + 1)); echo $n >/tmp/cx-p0
ativa() { hyprctl activewindow | awk '$1=="class:"{print $2}'; }
classes() { hyprctl clients | awk '$1=="class:"{print $2}' | sort -u | grep -v '^$'; }
onde() { hyprctl clients | awk -v c="$1" 'function fim(){if (cl==c) print "monitor=" m " cheia=" f} /^Window/{fim(); cl=m=f=""} /^\tmonitor:/{m=$2} /^\tclass:/{cl=$2} /^\tfullscreen:/{f=$2} END{fim()}' | head -1; }
todas() { hyprctl clients | grep -c '^Window'; }
fechar_tudo() { for a in $(hyprctl clients | awk '$1=="Window"{print $2}'); do hyprctl dispatch "hl.dsp.window.close({ window = \"address:0x$a\" })" >/dev/null; done; sleep 2; pkill -f 'soffice|wineserver|electron' ; sleep 3; }
abrir() { setsid -f "$@" >/dev/null 2>&1; }
reabrir() { pkill -x quickshell; pkill -x qs; sleep 3; hyprctl dispatch "hl.dsp.exec_cmd(\"$1 qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d\")" >/dev/null; sleep 15; }
# duas capturas da parte de baixo do fundo (sem relógio, barra nem avisos), com 3 s entre elas
onda() { rm -f /tmp/o1.ppm /tmp/o2.ppm; grim -g "0,720 1300x260" -t ppm /tmp/o1.ppm; sleep 3; grim -g "0,720 1300x260" -t ppm /tmp/o2.ppm; if [ ! -s /tmp/o1.ppm ] || [ ! -s /tmp/o2.ppm ]; then echo erro; elif cmp -s /tmp/o1.ppm /tmp/o2.ppm; then echo parado; else echo mexe; fi; }
painel() { qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call "$@" >/dev/null; }
case $n in
  1) # A-02: dez programas de tipos diferentes
    fechar_tudo; mkdir -p /tmp/cx-p0d # sobras de outros testes viravam uma 11ª janela e o Alt+Tab do teste não chegava nela
    abrir firefox; abrir foot; abrir nautilus --new-window /tmp/cx-p0d; abrir gnome-text-editor --new-window
    abrir electron /usr/local/share/cx-teste/electron
    abrir env WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml=" wine notepad
    abrir qml6 /usr/local/share/cx-teste/qt.qml; abrir gnome-calculator; abrir loupe; abrir libreoffice --writer --norestore
    # o wineboot (preparo do Wine) também é uma janela: só vale depois de ele sair e o Bloco de Notas entrar
    for i in $(seq 80); do [ "$(classes | wc -l)" -ge 10 ] && classes | grep -q notepad && ! classes | grep -q wineboot && break; sleep 3; done
    sleep 8
    echo "APPS: total=$(classes | wc -l) $(classes | tr '\n' ' ') xwayland_electron=$(hyprctl clients | awk '/class: cx-teste-electron/{f=1} f && /xwayland:/{print $2; exit}')" ;;
  2) fechar_tudo; echo "FECHADOS: restam=$(todas)" ;;
  3) # A-03: 20 ciclos de um monitor que sai e volta, com três janelas nele
    hyprctl output create headless CX-B >/dev/null; sleep 3
    for c in gnome-text-editor foot gnome-calculator; do abrir $c; sleep 4; hyprctl dispatch 'hl.dsp.window.move({ monitor = "CX-B" })' >/dev/null; sleep 1; done
    ok=0; falhas=
    for i in $(seq 20); do
      hyprctl output remove CX-B >/dev/null; sleep 1.5
      a="$(onde org.gnome.TextEditor | cut -d' ' -f1) $(onde foot | cut -d' ' -f1) $(onde org.gnome.Calculator | cut -d' ' -f1)"
      hyprctl output create headless CX-B >/dev/null; sleep 2.5
      b="$(onde org.gnome.TextEditor | cut -d' ' -f1) $(onde foot | cut -d' ' -f1) $(onde org.gnome.Calculator | cut -d' ' -f1)"
      case "$a|$b" in "monitor=0 monitor=0 monitor=0|monitor="[1-9]*" monitor="[1-9]*" monitor="[1-9]*) ok=$((ok + 1)) ;; *) falhas="$falhas $i:[$a|$b]" ;; esac
    done
    l="CICLOS: ok=$ok janelas=$(todas) hyprland=$(pgrep -xc Hyprland) falhas=$falhas"
    hyprctl output remove CX-B >/dev/null; fechar_tudo; echo "$l" ;; # o próximo passo começa ao ler a linha
  4 | 6 | 8) # A-05: abrir um app em tela cheia (o teste aperta Ctrl+O em seguida)
    case $n in 4) abrir gnome-text-editor --new-window ;; 6) abrir libreoffice --writer --norestore ;; 8) abrir firefox ;; esac
    sleep 15; hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "fullscreen", action = "set" })' >/dev/null; sleep 1
    echo $(todas) >/tmp/cx-antes ;;
  5 | 7 | 9)
    echo "CHEIA$n: janelas_novas=$(($(todas) - $(cat /tmp/cx-antes))) cheias=$(hyprctl clients | grep -c 'fullscreen: 2')" ;;
  10) fechar_tudo; : >/tmp/digitado.txt; abrir gnome-text-editor /tmp/digitado.txt; sleep 8; echo "PRONTO: $(ativa)" ;;
  11) # A-01: enquanto o teste digita, chegam 20 avisos e um monitor entra e sai
    (for i in $(seq 20); do notify-send -a Teste "aviso $i" "durante a digitação"; [ $i = 8 ] && hyprctl output create headless CX-B >/dev/null; [ $i = 16 ] && hyprctl output remove CX-B >/dev/null; sleep 0.4; done) >/dev/null 2>&1 & ;;
  12) echo "DIGITADO: $(tr -d '\n' </tmp/digitado.txt)"
    abrir foot -T fundo; sleep 5; l="FUNDO: ativa=$(ativa)"; fechar_tudo; echo "$l" ;; # o pkill não pode alcançar o Electron do passo 13
  13) # A-08: ícones de bandeja (um app GTK e um Electron), antes e depois de reiniciar a interface
    # A ponte é a que a sessão ligou: reiniciá-la aqui esconderia uma que parou de ouvir.
    echo "PONTE antes: $(pgrep -af cxos-bandeja || echo parada)"
    abrir nm-applet --indicator; setsid -f electron /usr/local/share/cx-teste/electron >/tmp/electron.log 2>&1
    sleep 8; echo "ELECTRON: processos=$(pgrep -fc cx-teste/electron) janelas=$(classes | tr '\n' ' ')"
    # O fechar_tudo matou o wineserver: o Wine volta do zero, sem os avisos de instalar Mono e Gecko.
    hyprctl dispatch 'hl.dsp.exec_cmd("env WINEDEBUG=-all WINEDLLOVERRIDES=mscoree,mshtml= wine /usr/local/share/cx-teste/bandeja.exe")' >/dev/null; sleep 40
    do_x11() { n=0; for i in $(busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems 2>/dev/null | grep -o '"[^"]*"' | tr -d '"'); do busctl --user get-property "${i%%/*}" "/${i#*/}" org.kde.StatusNotifierItem Id 2>/dev/null | grep -q '"x11-' && n=$((n + 1)); done; echo "$n"; }
    bandeja() { busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems 2>/dev/null | awk '{print $2}'; }
    itens() { for i in $(busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems 2>/dev/null | grep -o '"[^"]*"' | tr -d '"'); do busctl --user get-property "${i%%/*}" "/${i#*/}" org.kde.StatusNotifierItem Id 2>/dev/null | cut -d'"' -f2; done | tr '\n' ' '; }
    echo "BANDEJA: antes=$(bandeja) windows=$(do_x11) ids=$(itens) rodando=$(pgrep -xc nm-applet)/$(pgrep -fc cx-teste/electron)"
    echo "PONTE: $(pgrep -af cxos-bandeja || echo parada) DISPLAY=$DISPLAY wine=$(pgrep -fc bandeja.exe) janelas=$(classes | tr '\n' ' ')"; grep -v libva /tmp/electron.log | tail -15; echo "--- quedas"; coredumpctl list --no-pager 2>/dev/null | tail -4; journalctl -b --no-pager 2>/dev/null | grep -ai "electron" | grep -v libva | tail -6 | cut -c1-200; echo "--- ponte"; journalctl -b --no-pager 2>/dev/null | grep -a "cxos-bandeja\|Xlib.error" | tail -15
    echo "ICONE: $(for i in $(busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems 2>/dev/null | grep -o '"[^"]*"' | tr -d '"'); do busctl --user get-property "${i%%/*}" "/${i#*/}" org.kde.StatusNotifierItem Id 2>/dev/null | grep -q '"x11-' && busctl --user get-property "${i%%/*}" "/${i#*/}" org.kde.StatusNotifierItem IconPixmap | cut -d' ' -f1-5; done | head -1)"
    pkill -x quickshell; pkill -x qs; sleep 3
    hyprctl dispatch 'hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d")' >/dev/null; sleep 20
    echo "BANDEJA: depois=$(bandeja) windows=$(do_x11)" ;;
  14) pkill -x nm-applet; fechar_tudo
    # Fechar todas as janelas não pode derrubar a ponte nem deixar janela solta na tela.
    echo "SOBRA: ponte=$(pgrep -fc cxos-bandeja-x11) windows=$(pgrep -fc 'bandeja\.exe|explorer\.exe') $(hyprctl clients | awk '$1=="at:"||$1=="size:"||$1=="class:"||$1=="title:"||$1=="xwayland:"' | tr -d '\t' | tr '\n' ' ')"
    abrir gnome-text-editor --new-window; sleep 8
    hyprctl activewindow | awk '$1=="at:"{split($2,p,",")} $1=="size:"{split($2,t,",")} END{print "FECHAR: " p[1]+t[1]-20 " " p[2]-18}' ;;
  15) # M-05: memória com o navegador em 10 abas, nos 4 GB da VM
    fechar_tudo
    set --; for t in Brasil Linux Amazonas Computador Internet Futebol Portugal Astronomia Música Física; do set -- "$@" "https://pt.wikipedia.org/wiki/$t"; done
    abrir firefox "$@"; sleep 75
    echo "ZRAM: $(zramctl --noheadings -o NAME,ALGORITHM,DISKSIZE,DATA,COMPR | tr -s ' ' | tr '\n' ' ')disponivel=$(free -m | awk '/^Mem/ {print $7}')MiB pressao_memoria=$(awk '/^some/ {print $2 "," $3}' /proc/pressure/memory)"
    fechar_tudo ;;
  16) fechar_tudo ;;
  17) echo "MENU: $(hyprctl layers | grep -c cxos-menu)" ;;
  18) : >/tmp/foco.txt; abrir gnome-text-editor --new-window /tmp/foco.txt ;;
  19) echo "FOCO1: texto=$(tr -d '\n' </tmp/foco.txt) menu=$(hyprctl layers | grep -c cxos-menu) janela=$(hyprctl activewindow | awk '$1=="at:"||$1=="size:"{printf "%s ", $2}')" ;;
  20) : >/tmp/foco2.txt; abrir gnome-text-editor --new-window /tmp/foco2.txt ;;
  21) l="FOCO2: texto=$(tr -d '\n' </tmp/foco2.txt) menu=$(hyprctl layers | grep -c cxos-menu)"; fechar_tudo; echo "$l" ;;
  22) # A-06: mudar de lugar e tamanho, fechar, abrir de novo
    abrir gnome-calculator; sleep 6
    hyprctl dispatch 'hl.dsp.window.resize({ x = 600, y = 640 })' >/dev/null; hyprctl dispatch 'hl.dsp.window.move({ x = 120, y = 140 })' >/dev/null; sleep 1
    hyprctl dispatch 'hl.dsp.window.close()' >/dev/null; sleep 3; abrir gnome-calculator; sleep 6
    l="LUGAR: $(hyprctl activewindow | awk '$1=="at:"||$1=="size:"{printf "%s ", $2}')"; fechar_tudo; echo "$l" ;;
  23) /usr/local/bin/cx-escalas ;;
  24) qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call aparencia mudar barraCentro false >/dev/null ;; # X-02: à esquerda
  25) qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call aparencia restaurar barra >/dev/null ;;
  26) # M-12/D-28: o que um leitor de tela consegue ler, com o menu, um programa GTK e um Qt abertos
    busctl --user set-property org.a11y.Bus /org/a11y/bus org.a11y.Status IsEnabled b true 2>/dev/null
    abrir qml6 /usr/local/share/cx-teste/qt.qml; sleep 3; abrir gnome-text-editor --new-window; sleep 6; hyprctl dispatch 'hl.dsp.global("cxos:pesquisar")' >/dev/null; sleep 4
    python3 -I /usr/local/share/cx-teste/atspi.py
    hyprctl dispatch 'hl.dsp.global("cxos:pesquisar")' >/dev/null; fechar_tudo ;;
  27) # O menu de um programa do Windows abre junto dele, não no centro da tela
    abrir env WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml=" wine notepad
    for i in $(seq 40); do classes | grep -q notepad && ! classes | grep -q wineboot && break; sleep 3; done; sleep 4
    hyprctl dispatch 'hl.dsp.window.move({ x = 150, y = 120 })' >/dev/null; sleep 2
    echo "NOTEPAD: $(hyprctl activewindow | awk '$1=="at:"{print $2}')" ;;
  28) fechar_tudo; echo "MENUWINE: fim" ;;
  29) # M-14: um programa que gasta processador aparece na tela Desempenho
    setsid -f yes >/dev/null 2>&1; qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call ajustes abrir desempenho >/dev/null; sleep 10
    echo "GASTO: $(cxos gastando | tr '\n' ' ')" ;;
  30) pkill -x yes; fechar_tudo # D-34: o relatório com os erros abre para a pessoa ler antes de mandar
    f=$(cxos-relatorio); setsid -f xdg-open "$f" >/dev/null 2>&1; sleep 8 # o xdg-open espera o editor fechar
    echo "RELATORIO: $(hyprctl activewindow | awk '$1=="title:"' | tr -d '\t') erros=$(grep -c '^== Erros' "$f")" ;;
  31) # D-29: com o leitor ligado, o texto de um app Electron e de um PDF digitalizado sai por imagem
    # D-28: a fala do Orca, gravada da saída de som: antes de ligar (silêncio) e depois, ao abrir um programa.
    fechar_tudo
    gravar() { timeout -s INT "$1" pw-record --format s16 --rate 16000 --channels 1 -P '{ stream.capture.sink = true }' "$2" >/dev/null 2>&1; }
    som() { python3 -I -c 'import array, sys, wave; w = wave.open(sys.argv[1]); a = array.array("h", w.readframes(w.getnframes())); print(sum(abs(x) > 500 for x in a) * 10 // w.getframerate())' "$1" 2>&1 | tail -1; }
    gravar 6 /tmp/antes.wav
    gravar 20 /tmp/orca.wav & g=$!
    setsid -f cxos-leitor >/dev/null 2>&1; sleep 6; setsid -f electron /usr/local/share/cx-teste/electron >/dev/null 2>&1; sleep 12; wait $g
    echo "FALA: saida=$(wpctl inspect @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk -F'"' '/node.name/{print $2; exit}') antes=$(som /tmp/antes.wav) orca=$(som /tmp/orca.wav)"
    echo "OCR-ELECTRON: $(cxos-leitor ler 2>/dev/null | tr '\n' ' ' | head -c 200)"
    grim -g "$(hyprctl activewindow | awk '$1=="at:"{split($2,p,",")} $1=="size:"{split($2,s,",")} END{print p[1] "," p[2] " " s[1] "x" s[2]}')" /tmp/escaneado.png
    fechar_tudo; soffice --headless --convert-to pdf --outdir /tmp /tmp/escaneado.png >/dev/null 2>&1
    setsid -f xdg-open /tmp/escaneado.pdf >/dev/null 2>&1; sleep 10
    echo "OCR-PDF: $(hyprctl activewindow | awk '$1=="class:"{print $2}') $(cxos-leitor ler 2>/dev/null | tr '\n' ' ' | head -c 200)"
    cxos-leitor >/dev/null 2>&1; fechar_tudo; echo "OCR-FIM" ;;
  32) # D-07: o Firefox importa os favoritos e as senhas trazidos do Windows
    w="/tmp/win-falso/AppData/Local/Google/Chrome/User Data/Default"; mkdir -p "$w"
    echo '{"roots":{"bookmark_bar":{"type":"folder","name":"Barra","children":[{"type":"url","name":"Exemplo","url":"https://cxos-exemplo.invalid/"}]}}}' >"$w/Bookmarks"
    python3 -I /usr/lib/cxos/favoritos /tmp/win-falso /tmp/favoritos.html
    printf 'name,url,username,password,note\nExemplo,https://cxos-exemplo.invalid/,ana,nao-e-senha-de-verdade,\n' >/tmp/senhas.csv
    q=$(mktemp -d); abrir env MOZ_REMOTE_ALLOW_SYSTEM_ACCESS=1 firefox --marionette --no-remote -profile "$q" about:blank
    echo "IMPORTADOS: $(timeout 90 python3 -I /usr/local/share/cx-teste/marionette.py 2>&1 | tail -1)"; fechar_tudo ;;
  33) # M-12: Ajustes pelo teclado (o teste aperta Tab e seta para baixo em seguida)
    fechar_tudo; qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call ajustes abrir sistema >/dev/null; sleep 4; echo "TECLADO: aberto" ;;
  34 | 35) echo "TECLADO$n: $(qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call ajustes atual 2>&1 | tail -1)"; if [ $n = 35 ]; then fechar_tudo; fi ;;
  36) # T-01: com "placa" (forçada) as ondas se mexem; na bateria param
    fechar_tudo; hyprctl dispatch 'hl.dsp.focus({ workspace = "emptyn" })' >/dev/null
    for g in fundo relogio janelas widgets; do painel aparencia restaurar $g; done; reabrir "env CXOS_ANIMAR=1"; a=$(onda)
    sudo /usr/local/bin/cx-bateria-falsa >/dev/null; reabrir "env CXOS_ANIMAR=1"; echo "ONDAS: forcadas=$a bateria=$(onda)" ;;
  37) sudo /usr/local/bin/cx-bateria-falsa baixa >/dev/null; sleep 5; echo "ESTADO: bateria" ;; # M-18
  38) sudo /usr/local/bin/cx-bateria-real; reabrir ""; echo "ONDAS2: semplaca=$(onda)" ;; # a placa da VM não anima
  39) sudo /usr/bin/nmcli networking off; sleep 4; echo "ESTADO: rede=$(nmcli networking)" ;;
  40) sudo /usr/bin/nmcli networking on; wpctl set-mute @DEFAULT_AUDIO_SINK@ 1; sleep 3; echo "ESTADO: som=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | tr -s ' ')" ;;
  41) wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; sudo /usr/bin/nmcli radio all off; painel ajustes abrir rede; sleep 5; echo "ESTADO: aviao=$(nmcli radio all | tail -1 | tr -s ' ')" ;;
  42) # M-18: atualização em andamento. Um pkexec de mentira faz de conta que é o pacman por 60 s.
    sudo /usr/bin/nmcli radio all on; mkdir -p /tmp/falso; rm -f /tmp/atualizou
    printf '#!/bin/sh\nfor i in $(seq 60); do echo "pacote $i"; sleep 1; done; echo ok >/tmp/atualizou\n' >/tmp/falso/pkexec; chmod +x /tmp/falso/pkexec
    reabrir "env PATH=/tmp/falso:/usr/local/bin:/usr/bin"; painel atualizacoes instalar; painel ajustes abrir atualizacoes; sleep 6; echo "ESTADO: atualizando" ;;
  43) fechar_tudo; sleep 3; echo "ESTADO: fechado" ;;
  44) reabrir ""; sleep 40; painel ajustes abrir atualizacoes; sleep 6
    checkupdates --nocolor >/tmp/procura.log 2>&1; c=$?; echo "PROCURA: codigo=$c $(tail -4 /tmp/procura.log | tr '\n' ' ')"
    echo "ESTADO: atualizou=$(cat /tmp/atualizou 2>/dev/null)" ;;
  45) # o aviso de disco, com um df e um udisksctl falsos (o defeito de verdade só se prova num disco)
    fechar_tudo; f=/tmp/falso; mkdir -p $f
    printf '#!/bin/sh\necho Use%%; echo 97%%\n' >$f/df
    printf '#!/bin/sh\n[ "$1" != dump ] || echo "    SmartFailing:    true"\n' >$f/udisksctl
    chmod +x $f/df $f/udisksctl; PATH=$f:$PATH /usr/lib/cxos/disco 0; sleep 3; echo "ESTADO: disco" ;;
  46) # programa travado: o Hyprland oferece esperar ou fechar
    fechar_tudo; abrir gnome-calculator; sleep 6; pkill -STOP -f gnome-calculator; sleep 25
    # sem 3D o aviso não chega a ser desenhado: aqui só se prova que o Hyprland o pede, com o texto em português
    echo "ESTADO: travado=$(pgrep -af hyprland-dialog | grep -c 'não está respondendo')" ;;
  47) pkill -CONT -f gnome-calculator; pkill -f hyprland-dialog; fechar_tudo; echo "ESTADO: livre" ;;
  48) sleep 10; echo "ABRIU: $(ativa)"; fechar_tudo ;; # M-18: o que a barra disse que estava abrindo
  49) sleep 6; echo "TECLADO-MENU: $(ativa)"; fechar_tudo ;; # M-12
  50) sleep 6; echo "TECLADO-BARRA: $(ativa)"; fechar_tudo ;; # M-12: menu de um app da barra
  51) wl-copy primeiro; sleep 1; wl-copy segundo; sleep 2; echo "COPIA: pronto" ;;
  52) echo "COPIA2: $(wl-paste -n)"; pkill -x wl-paste; cliphist wipe ;;
  53) sleep 4; echo "TECLADO-RAPIDO: $(ativa)"; fechar_tudo ;; # M-12: menu do Super+X
  54) # D-06: a rede exportada no Windows (netsh) conecta sem digitar a senha de novo
    mkdir -p /tmp/wifi-win; cat >/tmp/wifi-win/Wi-Fi-CasaCx.xml <<'XML'
<?xml version="1.0"?><WLANProfile xmlns="http://www.microsoft.com/networking/WLAN/profile/v1"><name>CasaCx</name><SSIDConfig><SSID><name>CasaCx</name></SSID></SSIDConfig><connectionType>ESS</connectionType><connectionMode>auto</connectionMode><MSM><security><authEncryption><authentication>WPA2PSK</authentication><encryption>AES</encryption><useOneX>false</useOneX></authEncryption><sharedKey><keyType>passPhrase</keyType><protected>false</protected><keyMaterial>senha-da-casa</keyMaterial></sharedKey></security></MSM></WLANProfile>
XML
    sudo /usr/bin/nmcli connection delete CasaCx; sudo /usr/bin/nmcli device disconnect wlan0; sudo /usr/lib/cxos/importar-wifi /tmp/wifi-win
    sudo /usr/bin/nmcli -w 40 connection up id CasaCx
    echo "WIFIWIN: $(nmcli -t -f DEVICE,STATE,CONNECTION device | grep '^wlan0:') arquivo=$(sudo /usr/bin/nmcli -t -f FILENAME connection show | grep -c '/cxos-windows-')"; rm -f /tmp/cx-p0 ;;
esac
SH
chmod 755 "$R/usr/local/bin/cx-p0" "$R/usr/local/bin/cx-ativa"
# M-10: cada parte do visual muda, volta à fábrica e o "desfazer" devolve, sem reabrir a interface.
cat > "$R/usr/local/bin/cx-restaurar" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
q() { qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call aparencia "$@" >/dev/null; sleep 1; }
tem() { tr -d '\n ' <"$HOME/.config/cxos/usuario/ajustes.json" | grep -qF "\"$1\":$2"; }
pid=$(pgrep -x qs; pgrep -x quickshell)
ok=0; falhas=
while read -r parte chave novo fabrica; do
  q mudar "$chave" "$novo"; a=nao; tem "$chave" "$novo" && a=sim
  q restaurar "$parte";     b=nao; tem "$chave" "" || b=sim # restaurar tira a escolha do arquivo
  q desfazer;               c=nao; tem "$chave" "$novo" && c=sim
  q restaurar "$parte"
  if [ "$a$b$c" = simsimsim ]; then ok=$((ok + 1)); else falhas="$falhas $parte:$a-$b-$c"; fi
done <<'LISTA'
cores destaque "#3a6ea8" "#2b2d31"
fundo corFundo "#808080" ""
relogio relogioSegundos true false
widgets mostrarNotas true false
bloqueio bloqueioData false true
barra barraCentro false true
janelas cantos "quadrado" "padrao"
letras cursorTamanho 32 24
LISTA
mesmo=nao; [ "$pid" = "$(pgrep -x qs; pgrep -x quickshell)" ] && mesmo=sim
echo "RESTAURAR: ok=$ok mesma_interface=$mesmo falhas=$falhas"
echo "GESTOS: $(hyprctl eval 'assert(#cx_gestos_falhas == 0, table.concat(cx_gestos_falhas, "; "))' | head -3 | tr '\n' ' ')"
# A-20: como se a versão anterior fosse outra, com a pasta antiga e uma linha da pessoa no hyprland.lua.
c=$HOME/.config; mkdir -p "$c/caelestia"; echo '{"x":1}' >"$c/caelestia/teste.json"
echo '-- minha-linha-de-teste' >>"$c/hypr/hyprland.lua"
echo 0.0-1 >"$HOME/.local/state/cxos/versao"
cxos-migrar && hyprctl reload >/dev/null && sleep 3
r=$HOME/.local/state/cxos/migracao.txt
echo "MIGRADO: linha=$(grep -c minha-linha-de-teste "$c/hypr/hyprland.lua") antiga=$([ -e "$c/caelestia" ] && echo sim || echo nao) nova=$([ -f "$c/cxos/teste.json" ] && echo sim || echo nao) semerros=$(grep -c 'sem erros' "$r") agora=$(hyprctl configerrors | grep -cv '^[[:space:]]*$')"
cat "$r"
# T-06: nenhuma fonte, som ou imagem com nome da Apple ou da Microsoft no sistema instalado.
echo "PROPRIETARIOS: $( { fc-list : family file; find /usr/share/sounds /usr/share/backgrounds /usr/share/cursors /usr/share/icons -maxdepth 3 2>/dev/null; } | grep -ciE 'segoe|sf[ -]?pro|sf[ -]?mono|san ?francisco|sfsymbols|macos|apple-?(logo|sounds)|windows-?(xp|10|11)' )"
# X-01: o nome antigo só no crédito dos Ajustes e no programa que muda a pasta antiga.
echo "NOMEANTIGO: $(grep -rli caelestia /etc/xdg /usr/bin/cxos* /usr/lib/cxos /usr/share/cxos* /etc/skel 2>/dev/null | sed 's|.*/||' | sort | tr '\n' ' ')"
SH
chmod 755 "$R/usr/local/bin/cx-restaurar"
# 1.1 (ci/v11.sh): sons, ícones, widgets e telas; um passo por toque.
cat > "$R/usr/local/bin/cx-v11" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
n=$(($(cat /tmp/cx-v11 2>/dev/null || echo 0) + 1)); echo $n >/tmp/cx-v11
painel() { qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call "$@" >/dev/null; }
q() { painel aparencia mudar "$@"; sleep 1; }
gravar() { exec timeout "$1" parec -d @DEFAULT_MONITOR@ --raw --format=s16le --rate=44100 --channels=1 >"$2"; }
maior() { python3 -I -c 'import array,sys;d=open(sys.argv[1],"rb").read();print(max(map(abs,array.array("h",d[:len(d)//2*2])),default=0))' "$1"; }
# maior amostra que saiu pela placa (o monitor da saída) enquanto o comando roda
pico() { t=$1; shift; (gravar "$t" /tmp/m.raw) & g=$!; sleep 1; "$@" >/dev/null 2>&1; wait $g; maior /tmp/m.raw; }
reabrir() { pkill -x quickshell; pkill -x qs; sleep 3; hyprctl dispatch 'hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d")' >/dev/null; sleep 15; }
ambiente() { tr '\0' '\n' </proc/"$( (pgrep -x qs; pgrep -x quickshell) | head -1)"/environ | sed -n 's/^QS_ICON_THEME=//p'; }
case $n in
1) wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.8; sleep 3
  sem=$(pico 4 notify-send -a Teste "sem som")
  q somConjunto '"suave"'
  aviso=$(pico 4 notify-send -a Teste "com som")
  captura=$(pico 6 sh -c 'cxos-captura tela >/dev/null 2>&1 &')
  volume=$(pico 4 wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.7)
  q somAvisos false; desligado=$(pico 4 notify-send -a Teste "desligado"); q somAvisos true
  echo "SONS: sem=$sem aviso=$aviso captura=$captura volume=$volume desligado=$desligado" ;;
2) # o som de entrar: toca ao abrir a interface pela primeira vez na sessão, e não ao reabrir
  rm -f "$XDG_RUNTIME_DIR/cxos-entrou"; entrada=$(pico 25 reabrir); denovo=$(pico 25 reabrir)
  echo "ENTRADA-SOM: entrada=$entrada de-novo=$denovo" ;;
3) setsid -f sh -c 'exec timeout 20 parec -d @DEFAULT_MONITOR@ --raw --format=s16le --rate=44100 --channels=1 >/tmp/erro.raw'; echo "GRAVANDO: sim" ;;
4) sleep 8; echo "ERRO-SOM: pico=$(maior /tmp/erro.raw)" ;;
5) q simbolos '"arredondado"'; q simbolosCheios true
  echo "SIMBOLOS: $(fc-list : family | grep -o 'Material Symbols [A-Za-z]*' | sort -u | cut -d' ' -f3 | tr '\n' ' ')" ;;
6) painel aparencia mudar temaIcones '"Adwaita"'; sleep 18; a=$(ambiente); reabrir
  echo "ICONES: trocou=$a reaberto=$(ambiente) sistema=$(gsettings get org.gnome.desktop.interface icon-theme) arquivo=$(grep -c 'cx_icones = "Adwaita"' ~/.config/hypr/cxos-usuario.lua)" ;;
7) painel modelos editar icones ;;
8) painel modelos editar sons ;;
9) q simbolos '"fluent"'; q simbolosCheios false; painel aparencia mudar temaIcones '"Papirus"'; sleep 18
  p=$(xdg-user-dir PICTURES); mkdir -p "$p"
  ffmpeg -loglevel error -y -f lavfi -i gradients=s=1280x800:c0=0x1d3557:c1=0xe9c46a -frames:v 1 "$p/a-viagem.jpg"
  ffmpeg -loglevel error -y -f lavfi -i gradients=s=1280x800:c0=0x2a9d8f:c1=0xf4a261 -frames:v 1 "$p/b-praia.jpg"
  ffmpeg -loglevel error -y -f lavfi -i sine=frequency=330:duration=120 -metadata title="Música de teste" -metadata artist="Teste do Cx OS" /tmp/musica.mp3
  setsid -f mpv --really-quiet --no-video /tmp/musica.mp3 >/dev/null 2>&1
  q mostrarCalendario true; q mostrarMusica true; q mostrarFotos true; sleep 5
  echo "WIDGETS: mpris=$(busctl --user list | grep -c '^org.mpris.MediaPlayer2.mpv') interface=$(ambiente)" ;;
10) m=$(busctl --user list | grep -o '^org.mpris.MediaPlayer2.mpv[^ ]*' | head -1)
  echo "TOCANDO: $(busctl --user get-property "$m" /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player PlaybackStatus)" ;;
11) q widgetsOpacidade 0.6; reabrir
  j=$(tr -d '\n ' <~/.config/cxos/usuario/ajustes.json); ok=0
  for c in '"mostrarCalendario":true' '"mostrarMusica":true' '"mostrarFotos":true' '"widgetsOpacidade":0.6' '"somConjunto":"suave"'; do case $j in *"$c"*) ok=$((ok + 1)) ;; esac; done
  echo "REABRIU: guardados=$ok" ;;
12) pkill -x mpv; q mostrarCalendario false; q mostrarMusica false; q mostrarFotos false; q widgetsOpacidade 1
  q bloqueioMensagem '"Achou este computador? Ligue para a escola."'
  q papel "\"$(xdg-user-dir PICTURES)/a-viagem.jpg\""; sleep 8; echo "TELA: pronta" ;;
13) painel modelos editar bloqueio; sleep 4; grim -t png /tmp/tela.png; ffmpeg -loglevel error -y -i /tmp/tela.png -vf scale=iw*2:-2 /tmp/tela2.png
  echo "POS: $(tesseract /tmp/tela2.png - -l por tsv 2>/dev/null | awk -F'\t' '$12=="Usar"{printf "%d %d", ($7+$9/2)/2, ($8+$10/2)/2; exit}')" ;;
14) sleep 3; echo "ENTRADA: $(tr '\n' ' ' </var/lib/cxos/entrada)foto=$(stat -c %s /var/lib/cxos/entrada-fundo 2>/dev/null || echo 0)" ;;
15) q somConjunto '"nenhum"'; q papel '""'; q bloqueioMensagem '""'; painel modelos abrir; sleep 2; echo "FIM11: ok" ;;
16) f=~/.local/share/recently-used.xbel; mkdir -p "${f%/*}"; a=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<xbel version="1.0">\n<bookmark href="file:///home/cx/Relatorio%%20da%%20escola.txt" added="%s" modified="%s" visited="%s">\n</bookmark>\n</xbel>\n' "$a" "$a" "$a" >"$f"; echo "XBEL: pronto" ;;
17) grim -t png /tmp/tela.png; ffmpeg -loglevel error -y -i /tmp/tela.png -vf scale=iw*2:-2 /tmp/tela2.png
  echo "RECENTES: $(tesseract /tmp/tela2.png - -l por 2>/dev/null | grep -c 'da escola')" ;;
esac
SH
chmod 755 "$R/usr/local/bin/cx-v11"
# Reabre a interface em inglês (1ª vez) e em espanhol (2ª), para as capturas dos idiomas.
cat > "$R/usr/local/bin/cx-lingua" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
n=$(($(cat /tmp/cx-lingua 2>/dev/null || echo 0) + 1)); echo $n >/tmp/cx-lingua
case $n in 1) l=en_US.UTF-8 ;; *) l=es_ES.UTF-8 ;; esac
pkill -x quickshell; pkill -x qs; sleep 3
hyprctl dispatch "hl.dsp.exec_cmd(\"env LANG=$l LC_ALL= LC_MESSAGES= LC_TIME= QT_QUICK_BACKEND=software qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d\")" >/dev/null
sleep 15; echo "LINGUA: $l"
SH
chmod 755 "$R/usr/local/bin/cx-lingua"
# Onde vai a memória (MEDIR=1 no ci/leve.sh): cada toque mede uma variante da interface.
cat > "$R/usr/local/bin/cx-memoria" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
n=$(($(cat /tmp/cx-memoria 2>/dev/null || echo 0) + 1)); echo $n >/tmp/cx-memoria
c=/etc/xdg/quickshell/cxos/cx.qml
pss() { p=$(pgrep -x "$1" | head -1); [ -n "$p" ] && awk '/^Pss:/{printf "%d", $2/1024}' /proc/$p/smaps_rollup; }
cpu() { awk '/^cpu /{print $2+$3+$4+$7+$8+$9, $2+$3+$4+$5+$6+$7+$8+$9}' /proc/stat; }
medir() {
  sleep 45; a=$(cpu); sleep 30; b=$(cpu)
  echo "MEDIDA $1: interface=$( (pss qs; pss quickshell) ) MB compositor=$(pss Hyprland) MB usada=$(free -m | awk '/^Mem/{print $3}') MB cpu=$(echo "$a $b" | awk '{printf "%.1f", 100 * ($3 - $1) / ($4 - $2)}')%"
}
# 1: como o computador liga hoje (sem placa de vídeo = pelo processador). 2: como era antes, pela placa.
# 3: nível Máximo. 4: sem a interface.
a() { qs -p $c ipc call aparencia "$@"; sleep 8; }
case $n in
1) free -m; ps -eo rss=,user=,comm= --sort=-rss | head -25 | sed 's/^/PROC /'
   medir automatico ;;
2) a mudar desenho '"placa"'; medir placa-como-antes ;;
3) a mudar desenho '"auto"'; a nivel maximo; medir maximo; ps -eo rss=,user=,comm= --sort=-rss | head -12 | sed 's/^/PROC /' ;;
4) pkill -x quickshell; pkill -x qs; medir sem-interface ;;
esac
echo "MEDIDO $n"
SH
chmod 755 "$R/usr/local/bin/cx-memoria"
# Escala 150% e segunda tela (virtual), ligadas e desligadas pela mesma tecla.
cat > "$R/usr/local/bin/cx-escala" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
nome=$(hyprctl monitors | awk 'NR==1{print $2}')
if [ -f /tmp/cx-escala ]; then s=1; rm /tmp/cx-escala; else s=1.5; touch /tmp/cx-escala; fi
hyprctl eval "hl.monitor({ output = \"$nome\", mode = \"preferred\", position = \"auto\", scale = $s })"
sleep 2; echo "ESCALA: $(hyprctl monitors | grep scale: | tr -d '\t' | tr '\n' ' ')"
SH
# M-19: a interface em 1080p, 1440p e 4K, com escala de 100 a 200%, numa tela virtual, com o menu aberto:
# a tela inteira reduzida e um recorte no tamanho real (para ver se o texto fica nítido).
cat > "$R/usr/local/bin/cx-escalas" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
hyprctl output create headless CX-E >/dev/null; sleep 2
for r in 1920x1080 2560x1440 3840x2160; do for s in 1 1.25 1.5 2; do
  hyprctl eval "hl.monitor({ output = \"CX-E\", mode = \"$r@60\", position = \"auto\", scale = $s })" >/dev/null; sleep 3
  hyprctl dispatch 'hl.dsp.focus({ monitor = "CX-E" })' >/dev/null; sleep 1
  hyprctl dispatch 'hl.dsp.global("cxos:pesquisar")' >/dev/null; sleep 4
  set -- $(hyprctl monitors | awk '/^Monitor CX-E /{f=1; next} f && / at /{split($1,m,/[x@]/); split($3,p,"x"); w=m[1]; h=m[2]; x=p[1]; y=p[2]} f && /scale:/{print w, h, x, y, $2; exit}')
  echo "ESCALA $r $s: modo=$1x$2 escala_real=$5"
  grim -o CX-E -t jpeg -q 55 -s "$(awk "BEGIN{print 960 * $5 / $1}")" /tmp/e.jpg
  echo "--- BASE64 m19-$r-$(echo "$s" | tr -d .)"; base64 -w 120 /tmp/e.jpg; echo "--- FIM-BASE64"
  grim -g "$(awk "BEGIN{printf \"%d,%d 480x270\", $3 + $1 / $5 / 2 - 240, $4 + $2 / $5 - 330}")" -t jpeg -q 80 -s "$5" /tmp/c.jpg
  echo "--- BASE64 m19c-$r-$(echo "$s" | tr -d .)"; base64 -w 120 /tmp/c.jpg; echo "--- FIM-BASE64"
  hyprctl dispatch 'hl.dsp.global("cxos:pesquisar")' >/dev/null; sleep 1
done; done
hyprctl output remove CX-E >/dev/null; echo M19-FIM
SH
chmod 755 "$R/usr/local/bin/cx-escalas"
cat > "$R/usr/local/bin/cx-duas" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
if [ -f /tmp/cx-duas ]; then hyprctl output remove HEADLESS-2; rm /tmp/cx-duas; else hyprctl output create headless HEADLESS-2; touch /tmp/cx-duas; fi
sleep 3; echo "TELAS: $(hyprctl monitors | grep -c '^Monitor')"
SH
chmod 755 "$R/usr/local/bin/cx-escala" "$R/usr/local/bin/cx-duas"
cat > "$R/usr/local/bin/cx-editar" <<'SH'
#!/bin/sh
f=$(ls -t "$(xdg-user-dir PICTURES)/Cx OS/Capturas de tela"/* | head -1)
qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call captura editar "$f"
SH
cat > "$R/usr/local/bin/cx-fundo-cap" <<'SH'
#!/bin/sh
n=$(cat /tmp/cx-fundo-n 2>/dev/null || echo 0); echo $((n + 1)) >/tmp/cx-fundo-n
[ "$n" = 0 ] && v=true || v=false
qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call captura segundoPlano "$v"
SH
cat > "$R/usr/local/bin/cx-ocr" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
ffmpeg -loglevel error -y -f lavfi -i color=white:s=900x90 -vf "drawtext=fontfile=$(fc-match -f '%{file}' Inter):text='Ação e informação no Cx OS em 2026':fontcolor=black:fontsize=30:x=20:y=28" -frames:v 1 /tmp/ocr.png
echo "OCR: $(cxos-captura texto /tmp/ocr.png | tr '\n' ' ')"
echo "OCR-POR: $(CXOS_IDIOMA=por cxos-captura texto /tmp/ocr.png | tr '\n' ' ')"
echo "DICIONARIO: $(ls /usr/share/hunspell/pt_BR.dic 2>/dev/null) IDIOMAS: $(tesseract --list-langs 2>&1 | tr '\n' ' ')"
SH
cat > "$R/usr/local/bin/cx-ip" <<'PY'
#!/usr/bin/env python3
# Os mesmos comandos dos botões de Ajustes > Rede (lidos do AjRede.qml instalado), na rede da VM.
import json, re, subprocess, time
src = open('/etc/xdg/quickshell/cxos/cx/ajustes/AjRede.qml').read()
ativa = json.loads(re.search(r'property string ativa: (".*")', src)[1])
def comando(marca):
    linha = next(l for l in src.splitlines() if marca in l and 'rede2.rodar' in l)
    m = re.search(r'"-c", (pagina\.ativa \+ )?(".*?(?<!\\)")(?=, ip\.text|\])', linha)
    return (ativa if m[1] else '') + json.loads(m[2])
def sh(cmd, *args): return subprocess.run(['sh', '-c', cmd, *args], capture_output=True, text=True, timeout=90)
def nm(*a): return subprocess.run(['nmcli', *a], capture_output=True, text=True).stdout.strip()
serial = open('/dev/ttyS0', 'w')
c = sh(ativa + 'echo "$c"').stdout.strip()
r = sh(comando('ipv4.method manual'), '10.0.2.50/24', '10.0.2.2'); time.sleep(5)
ip = nm('-g', 'IP4.ADDRESS', 'connection', 'show', c)
nomes = 'ok' if subprocess.run(['timeout', '30', 'getent', 'hosts', 'archlinux.org'], capture_output=True).returncode == 0 else 'nao'
a = sh(comando('ipv4.method auto')); time.sleep(8)
volta = 'ok' if nm('-g', 'ipv4.method', 'connection', 'show', c) == 'auto' and '10.0.2.50' not in nm('-g', 'IP4.ADDRESS', 'connection', 'show', c) else 'nao'
print(f"REDE-IP: manual={ip} nomes={nomes} volta={volta} erro={(r.stderr + a.stderr).strip()[:120]!r}", file=serial, flush=True)
open('/tmp/teste.ovpn', 'w').write('client\ndev tun\nproto udp\nremote vpn.example.com 1194\nauth-user-pass\nca /etc/ssl/certs/ca-certificates.crt\n')
v = sh(comando('connection import').replace("zenity --file-selection --file-filter='VPN | *.ovpn *.conf'", 'echo /tmp/teste.ovpn'))
n = sum(l.startswith('teste:vpn') for l in nm('-t', '-f', 'NAME,TYPE', 'connection', 'show').splitlines())
subprocess.run(['nmcli', 'connection', 'delete', 'teste'], capture_output=True)
print(f"REDE-VPN: importadas={n} erro={v.stderr.strip()[:120]!r}", file=serial, flush=True)
PY
chmod 755 "$R/usr/local/bin/cx-ip"
cat > "$R/usr/local/bin/cx-rede" <<'SH'
#!/bin/sh
echo "REDE: $(LC_ALL=C nmcli -t -f DEVICE,STATE,CONNECTION dev | grep ^wlan0)" >/dev/ttyS0
SH
chmod 755 "$R/usr/local/bin/cx-rede"
chmod 755 "$R"/usr/local/bin/cx-cap "$R"/usr/local/bin/cx-editar "$R"/usr/local/bin/cx-fundo-cap "$R"/usr/local/bin/cx-ocr
chmod 755 "$R"/usr/local/bin/cx-pendrive "$R"/usr/local/bin/cx-impressora "$R"/usr/local/bin/cx-wifi "$R"/usr/local/bin/cx-suspender
# Relógio sem acerto pela rede (ver -rtc no leve.sh): sem isto a rede corrigiria a data e o painel mudaria de lugar.
ln -sf /dev/null "$R/etc/systemd/system/systemd-timesyncd.service"
# Para conferir os atalhos e o painel: o que está aberto e o que ficou gravado.
cat > "$R/usr/local/bin/cx-estado" <<'SH'
#!/bin/sh
area=$(hyprctl activeworkspace | sed -n 's/^workspace \([^ ]*\) (.*/\1/p')
janela=$(hyprctl activewindow | awk '$1=="class:"{c=$2} $1=="at:"{a=$2} $1=="size:"{s=$2} $1=="fullscreen:"{f=$2} END{print c" at="a" tam="s" cheia="f}')
clientes=$(hyprctl clients | awk '$1=="workspace:"{w=$2} $1=="class:"{printf "%s@%s;", $2, w}')
camadas=$(hyprctl layers | grep -o 'namespace: [a-z-]*' | awk '{print $2}' | sort -u | tr '\n' ' ')
som=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>&1 | tr '\n' ' '); mic=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>&1 | tr '\n' ' ')
capturas=$(ls "$(xdg-user-dir PICTURES)/Cx OS/Capturas de tela" 2>/dev/null | wc -l)
echo "estado: area=$area janela=$janela clientes=$clientes camadas=$camadas som=$som mic=$mic capturas=$capturas" >/dev/ttyS0
SH
cat > "$R/usr/local/bin/cx-gravado" <<'SH'
#!/bin/sh
c=$HOME/.config/cxos/usuario
printf 'gravado: %s\n' "$({ cat "$c/ajustes.json"; printf '"modelos":'; cat "$c/modelos.json"; printf '"notas":"'; cat "$c/notas.txt"; printf '"'; } 2>/dev/null | tr -d '\n ')" >/dev/ttyS0
SH
printf '%s\n' '#!/bin/sh' 'pkill -x qs; sleep 2' 'exec qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d' > "$R/usr/local/bin/cx-reabrir"
chmod 755 "$R/usr/local/bin/cx-estado" "$R/usr/local/bin/cx-gravado" "$R/usr/local/bin/cx-reabrir"
mkdir -p "$R/home/cx/.config/cxos" && touch "$R/home/cx/.config/cxos/boas-vindas"
# Aqui quem usa o desktop é o host, pelo teclado; a VM só mede antes e conta o que viu depois.
# A sessão de teste não é uma sessão "ativa" para o polkit; numa entrada de verdade o udisks já permite isto.
mkdir -p "$R/etc/polkit-1/rules.d"
echo 'polkit.addRule(function(a, s) { if (s.user == "cx" && a.id.indexOf("org.freedesktop.udisks2.") == 0) return polkit.Result.YES; });' \
  > "$R/etc/polkit-1/rules.d/49-cx-teste-discos.rules"
cat > "$R/usr/local/bin/cx-medir" <<'SH'
#!/usr/bin/env bash
exec >/dev/ttyS0 2>&1
grep -q 'cx\.resistencia=' /proc/cmdline && exec bash /usr/local/bin/cx-resistencia
grep -q 'cx\.repouso=' /proc/cmdline && exec bash /usr/local/bin/cx-repouso
grep -q 'cx\.personalizacao=' /proc/cmdline && exit 0 # quem comanda é o host, pela porta serial
ok=nao
for _ in $(seq 180); do hyprctl layers 2>/dev/null | grep -q 'cxos-barra' && { ok=sim; break; }; sleep 1; done
echo "shell_visivel: $ok"
sleep 60
bash /usr/local/bin/medir-linha-de-base.sh 30 '^(Hyprland|qs|quickshell)$'
echo "--- erros de configuracao"; hyprctl configerrors
echo "--- plugins"; hyprctl plugin list
echo "--- ponteiros"; hyprctl devices | sed -n '/^mice:/,/^Keyboards:/p'
# Discos do Windows e pendrives: gravar, desmontar e ler num NTFS e num exFAT pelo udisks, como o gerenciador de arquivos.
montar() { udisksctl mount --no-user-interaction -b "$1" | sed 's/.* at //; s/\.$//'; }
discos=
for fs in ntfs exfat; do
  truncate -s 64M "/tmp/$fs.img"
  if [ "$fs" = ntfs ]; then mkfs.ntfs -qF "/tmp/$fs.img"; else mkfs.exfat "/tmp/$fs.img"; fi >/dev/null
  d=$(udisksctl loop-setup --no-user-interaction -f "/tmp/$fs.img" | grep -o '/dev/loop[0-9]*')
  m=$(montar "$d"); echo ok > "$m/arquivo"; udisksctl unmount --no-user-interaction -b "$d"; m=$(montar "$d")
  discos+=" $fs=$(cat "$m/arquivo")($(findmnt -no FSTYPE "$m"))"
  udisksctl unmount --no-user-interaction -b "$d"; udisksctl loop-delete --no-user-interaction -b "$d"
done
echo "DISCOS:$discos"
# A sessão é "ativa" para o polkit? É o que deixa suspender e conectar na rede sem senha.
for a in org.freedesktop.login1.suspend org.freedesktop.NetworkManager.network-control org.freedesktop.NetworkManager.settings.modify.system; do
  if pkcheck --action-id "$a" --process $$ >/dev/null 2>&1; then echo "POLKIT: $a sim"; else echo "POLKIT: $a nao"; fi
done
echo "HYPRIDLE: $(pgrep -cx hypridle)"
echo CX-PRONTO
# Cada vez que a janela ativa muda, registra qual é e se está flutuando.
ultima=
for _ in $(seq 600); do
[ -e /tmp/cx-fim ] && break
atual=$(hyprctl activewindow 2>/dev/null | awk '/^\tclass:/{c=$2} /^\tfloating:/{f=$2} /^\tsize:/{s=$2} END{if (c) print c" floating="f" tamanho="s}')
if [ -n "$atual" ] && [ "${atual%% *}" != "${ultima%% *}" ]; then echo "janela: $atual"; ultima=$atual; fi
sleep 2
done
echo "--- log do shell"; /usr/local/bin/cx-log-shell; qs -p /etc/xdg/quickshell/cxos/cx.qml log 2>&1 | grep -E "WARN|ERROR|Error" | tail -80
[ "$ok" = sim ] && echo CX-FIM || echo CX-SEM-SHELL
SH
cat > "$R/etc/systemd/system/cx-limite.service" <<'CONF'
[Unit]
ConditionKernelCommandLine=!cx.resistencia
ConditionKernelCommandLine=!cx.repouso
ConditionKernelCommandLine=!cx.personalizacao
[Service]
ExecStart=/bin/sh -c 'sleep 3600; journalctl -b --no-pager | tail -300 >/dev/ttyS0; echo CX-TIMEOUT >/dev/ttyS0'
[Install]
WantedBy=multi-user.target
CONF
chmod 755 "$R/usr/local/bin/cx-medir"
echo 'cx:teste123' | arch-chroot "$R" chpasswd # para destravar a tela e autorizar
arch-chroot "$R" systemctl enable cx-limite.service
arch-chroot "$R" chown -R cx:cx /home/cx
