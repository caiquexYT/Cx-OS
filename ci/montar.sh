#!/usr/bin/env bash
# Roda como root num container archlinux privilegiado. Monta o shell ORIGINAL (v2.6.0) ou,
# para comparar, o KDE Plasma, ou o do Cx OS (shell/ deste repositório), numa imagem de disco (modo "disco") ou numa ISO releng (modo "iso").
set -euxo pipefail
MODO=${1:?disco ou iso}
DESKTOP=${2:-shell}                                     # shell, plasma, cx ou leve
PLUGINS_REV=2e03a09a92ba8b0adcd2840a69d84ffc2174b886    # hyprland-plugins para o Hyprland 0.57.2 (hyprpm.toml)
ours() { [ "$DESKTOP" = cx ] || [ "$DESKTOP" = leve ]; }   # o shell deste repositório
SHELL_TAG=v2.6.0
M3SHAPES_REV=32ad9ce328bb77ed349b40a3be10ee9ea610b8ab   # o mesmo do flake.lock do v2.6.0
CAVA_TAG=1.0.0                                          # LukashonakV/cava (libcava)

mkdir -p /out/resultado
if [ "$DESKTOP" = plasma ]; then
  RUNTIME=(plasma-desktop plasma-workspace plasma-nm plasma-pa bluedevil powerdevil kscreen
    pipewire wireplumber pipewire-pulse networkmanager power-profiles-daemon upower mesa)
  pacman -Syu --noconfirm --needed arch-install-scripts archiso
  instalar() { :; }
else
  RUNTIME=(hyprland quickshell qt6-base qt6-declarative qt6-multimedia qt6-imageformats qt6-svg qt6-wayland
    pipewire wireplumber networkmanager brightnessctl ddcutil lm_sensors libqalculate aubio fftw iniparser swappy
    wl-clipboard fish power-profiles-daemon upower libnotify libxml2 xkeyboard-config mesa
    ttf-material-symbols-variable ttf-cascadia-code-nerd)
  if [ "$DESKTOP" = leve ]; then
    # Os dez apps comuns do teste da F3 (todos dos repositórios oficiais), mais fontes e ícones.
    RUNTIME+=(firefox libreoffice-fresh thunar mousepad foot loupe papers gnome-calculator mpv file-roller
      inter-font adwaita-icon-theme noto-fonts
      # Português e portais (tema escuro e diálogos de arquivo para os apps).
      firefox-i18n-pt-br libreoffice-fresh-pt-br xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
      # Ajustes: energia e bloqueio ao ficar parado, Bluetooth, atualizações e dados do computador.
      hypridle bluez pacman-contrib pciutils)
  fi
  pacman -Syu --noconfirm --needed base-devel git cmake ninja meson qt6-shadertools arch-install-scripts archiso "${RUNTIME[@]}"
  mkdir -p /src && cd /src
  git clone -q --depth 1 --branch "$CAVA_TAG" https://github.com/LukashonakV/cava
  git clone -q https://github.com/soramanew/m3shapes && git -C m3shapes checkout -q "$M3SHAPES_REV"
  if ours; then
    cp -r /repo/shell shell
    versao=(-DVERSION=0.1.0 "-DGIT_REVISION=$(git -c safe.directory=/repo -C /repo rev-parse HEAD)")
  else
    git clone -q --branch "$SHELL_TAG" https://github.com/caelestia-dots/shell
    versao=()
  fi
  (cd cava && meson setup build --prefix=/usr --buildtype=release && meson install -C build)
  cmake -S m3shapes -B m3shapes/build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/
  cmake --build m3shapes/build
  cmake -S shell -B shell/build -G Ninja "${versao[@]}" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/ -DINSTALL_QMLDIR=usr/lib/qt6/qml
  cmake --build shell/build
  if [ "$DESKTOP" = leve ]; then
    git clone -q https://github.com/hyprwm/hyprland-plugins && git -C hyprland-plugins checkout -q "$PLUGINS_REV"
    git -C hyprland-plugins apply /repo/distro/patches/hyprbars-soltar.patch
    make -C hyprland-plugins/hyprbars
  fi
  instalar() { # destino
    meson install -C cava/build --destdir "$1"
    DESTDIR="$1" cmake --install m3shapes/build
    DESTDIR="$1" cmake --install shell/build
    if [ "$DESKTOP" = leve ]; then install -Dm755 hyprland-plugins/hyprbars/hyprbars.so "$1/usr/lib/cxos/hyprbars.so"; fi
  }
fi

if [ "$MODO" = iso ]; then
  cp -r /usr/share/archiso/configs/releng /prof
  printf '%s\n' "${RUNTIME[@]}" >> /prof/packages.x86_64
  instalar /prof/airootfs
  mkarchiso -w /work -o /isoout /prof
  stat -c "desktop: $DESKTOP  iso_bytes: %s  arquivo: %n" /isoout/*.iso | tee /out/resultado/iso-tamanho.txt
  exit 0
fi

R=/rootfs
mkdir -p "$R"
# A imagem Docker do Arch descarta traduções (NoExtract); o sistema instalado precisa delas.
sed -i '/^NoExtract/d' /etc/pacman.conf
pacstrap -K "$R" base linux mkinitcpio "${RUNTIME[@]}"
instalar "$R"
if [ "$DESKTOP" = leve ]; then
  # Padrões do Cx OS: português, tema escuro e apps sem telas de boas-vindas.
  cp -r /repo/distro/raiz/. "$R/"
  arch-chroot "$R" locale-gen
  arch-chroot "$R" glib-compile-schemas /usr/share/glib-2.0/schemas
  ln -sf /usr/share/zoneinfo/America/Sao_Paulo "$R/etc/localtime"
fi
install -m755 /repo/medir-linha-de-base.sh "$R/usr/local/bin/"
# O sistema se apresenta como Cx OS (e não como a distribuição de base) onde o shell lê o os-release.
if ours; then rm "$R/etc/os-release"; cp /repo/distro/os-release "$R/etc/os-release"; fi
arch-chroot "$R" useradd -m -G uucp,video,input cx

mkdir -p "$R/etc/systemd/system/getty@tty1.service.d" "$R/home/cx/.config"
cat > "$R/etc/systemd/system/getty@tty1.service.d/autologin.conf" <<'CONF'
[Service]
ExecStart=
ExecStart=-/usr/bin/agetty --autologin cx --noclear %I $TERM
CONF

# Nos dois, sem bloqueio nem tela desligada durante a medição.
if [ "$DESKTOP" = plasma ]; then
  # Com a capacidade, o usuário não consegue ler a memória do kwin, e a medição sai sem ele.
  setcap -r "$R/usr/bin/kwin_wayland"
  sessao=$(sed -n 's/^Exec=//p' "$R/usr/share/wayland-sessions/plasma.desktop" | head -1)
  mkdir -p "$R/home/cx/.config/autostart"
  printf '[Desktop Entry]\nType=Application\nName=cx-medir\nExec=/usr/local/bin/cx-medir\n' > "$R/home/cx/.config/autostart/cx-medir.desktop"
  printf '[Daemon]\nAutolock=false\nLockOnResume=false\n' > "$R/home/cx/.config/kscreenlockerrc"
  printf '[AC][Display]\nDimDisplayWhenIdle=false\nTurnOffDisplayWhenIdle=false\n\n[AC][SuspendAndShutdown]\nAutoSuspendAction=0\n' > "$R/home/cx/.config/powerdevilrc"
else
  sessao=start-hyprland
  nome=caelestia; if ours; then nome=cxos; fi
  mkdir -p "$R/home/cx/.config/hypr" "$R/home/cx/.config/$nome"
  echo '{"general":{"idle":{"timeouts":[]}}}' > "$R/home/cx/.config/$nome/shell.json"
  cat > "$R/home/cx/.config/hypr/hyprland.lua" <<'LUA'
hl.monitor({ output = "", mode = "1920x1080", position = "auto", scale = 1 })
hl.bind("SUPER + A", hl.dsp.global("caelestia:launcher"))
hl.on("hyprland.start", function()
  hl.exec_cmd("qs -c caelestia -n -d")
  hl.exec_cmd("/usr/local/bin/cx-medir")
end)
LUA
  if [ "$DESKTOP" = leve ]; then
    cp /repo/distro/hypr/hyprland.lua "$R/home/cx/.config/hypr/hyprland.lua"
    cat >> "$R/home/cx/.config/hypr/hyprland.lua" <<'LUA'
-- Só na imagem de teste: medição, e uma tecla que manda uma notificação.
hl.on("hyprland.start", function() hl.exec_cmd("/usr/local/bin/cx-medir") end)
hl.bind("SUPER + N", hl.dsp.exec_cmd("notify-send 'Cx OS' 'Há uma atualização disponível.'"))
hl.bind("SUPER + J", hl.dsp.exec_cmd("/usr/local/bin/cx-abertas"))
hl.bind("SUPER + M", hl.dsp.exec_cmd("/usr/local/bin/cx-monitores"))
hl.bind("SUPER + F", hl.dsp.exec_cmd("touch /tmp/cx-fim"))
hl.bind("SUPER + W", hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call boasvindas abrir"))
hl.bind("SUPER + K", hl.dsp.exec_cmd("pkexec true"))
hl.bind("mouse:272", hl.dsp.exec_cmd("sh -c 'echo \"clique em $(hyprctl cursorpos)\" >/dev/ttyS0'"), { non_consuming = true })
hl.bind("SUPER + P", function()
  local m = hl.get_active_monitor()
  hl.monitor({ output = "", mode = "preferred", position = "auto", scale = m.scale == 1 and 1.5 or 1 })
end)
LUA
    printf '%s\n' '#!/bin/sh' 'echo "abertas: $(hyprctl clients | sed -n "s/^\tclass: //p" | tr "\n" " ")" >/dev/ttyS0' > "$R/usr/local/bin/cx-abertas"
    cat > "$R/usr/local/bin/cx-monitores" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
hyprctl output create headless cx2
sleep 5
echo "--- dois monitores"; hyprctl monitors | grep ^Monitor; hyprctl layers | grep -E '^Monitor|cxos'
hyprctl output remove cx2
SH
    chmod 755 "$R/usr/local/bin/cx-abertas" "$R/usr/local/bin/cx-monitores"
    mkdir -p "$R/home/cx/.config/cxos" && touch "$R/home/cx/.config/cxos/boas-vindas"
    echo 'cx:teste123' | arch-chroot "$R" chpasswd  # senha só da imagem de teste, para destravar a tela
  elif [ "$DESKTOP" = cx ]; then
    sed -i 's/caelestia/cxos/g; s|"qs -c cxos -n -d"|"/usr/local/bin/cx-shell"|' "$R/home/cx/.config/hypr/hyprland.lua"
    cp /repo/ci/cx-shell /repo/ci/cx-perfil "$R/usr/local/bin/" && chmod 755 "$R/usr/local/bin/cx-shell" "$R/usr/local/bin/cx-perfil"
    cp -r /repo/ci/minimo "$R/usr/local/share/cx-minimo"
    # Só na imagem de teste: a janela de configurações abre em "Sobre", para a captura.
    sed -i 's/property int currentPageIdx$/property int currentPageIdx: 10/' "$R/etc/xdg/quickshell/cxos/modules/nexus/NexusState.qml"
    grep -q 'currentPageIdx: 10' "$R/etc/xdg/quickshell/cxos/modules/nexus/NexusState.qml"
  fi
fi
echo "[[ \$(tty) == /dev/tty1 ]] && exec $sessao" > "$R/home/cx/.bash_profile"

cat > "$R/usr/local/bin/cx-medir" <<'SH'
#!/usr/bin/env bash
exec >/dev/ttyS0 2>&1
if command -v hyprctl >/dev/null; then
  nomes='^(Hyprland|qs|quickshell)$'
  pronto() { hyprctl layers 2>/dev/null | grep -q 'caelestia-'; }
else
  nomes='^(kwin_wayland|plasmashell)$'
  pronto() { busctl --user status org.kde.plasmashell >/dev/null 2>&1; }
fi
ok=nao
for _ in $(seq 180); do pronto && { ok=sim; break; }; sleep 1; done
echo "shell_visivel: $ok  segundos_desde_o_boot: $(cut -d' ' -f1 /proc/uptime)"
if command -v hyprctl >/dev/null; then hyprctl monitors | grep -E '^Monitor|@'; hyprctl layers | grep namespace; fi
sleep 300
bash /usr/local/bin/medir-linha-de-base.sh 60 "$nomes"
if command -v hyprctl >/dev/null; then echo "--- log do shell"; qs -c caelestia log 2>&1 | tail -60
else echo "--- log da sessao"; journalctl --user -b --no-pager 2>&1 | tail -40; fi
[ "$ok" = sim ] && echo CX-FIM || echo CX-SEM-SHELL
SH
cat > "$R/etc/systemd/system/cx-limite.service" <<'CONF'
[Service]
ExecStart=/bin/sh -c 'sleep 720; journalctl -b --no-pager | tail -300 >/dev/ttyS0; echo CX-TIMEOUT >/dev/ttyS0'
[Install]
WantedBy=multi-user.target
CONF
if [ "$DESKTOP" = cx ]; then
  # Para o shell do Cx OS o teste é olhar as telas: abre cada uma e avisa o host pela serial.
  cat > "$R/usr/local/bin/cx-medir" <<'SH'
#!/usr/bin/env bash
exec >/dev/ttyS0 2>&1
grep -q 'cx\.var=' /proc/cmdline && exec bash /usr/local/bin/cx-perfil
ok=nao
for _ in $(seq 180); do hyprctl layers 2>/dev/null | grep -q 'cxos-' && { ok=sim; break; }; sleep 1; done
echo "shell_visivel: $ok"
ipc() { qs -c cxos ipc call "$@" || echo "ipc falhou: $*"; }
foto() { echo "CX-FOTO $1"; sleep 10; }
sleep 20; foto area
for tela in launcher dashboard sidebar session; do ipc drawers toggle "$tela"; foto "$tela"; ipc drawers toggle "$tela"; sleep 3; done
ipc nexus open; foto sobre
ipc lock lock; foto bloqueio
hyprctl layers | grep namespace
echo "--- log do shell"; qs -c cxos log 2>&1 | tail -80
[ "$ok" = sim ] && echo CX-FIM || echo CX-SEM-SHELL
SH
fi
if [ "$DESKTOP" = leve ]; then
  # Aqui quem usa o desktop é o host, pelo teclado; a VM só mede antes e conta o que viu depois.
  cat > "$R/usr/local/bin/cx-medir" <<'SH'
#!/usr/bin/env bash
exec >/dev/ttyS0 2>&1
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
echo "--- log do shell"; qs -p /etc/xdg/quickshell/cxos/cx.qml log 2>&1 | tail -60
[ "$ok" = sim ] && echo CX-FIM || echo CX-SEM-SHELL
SH
fi
chmod 755 "$R/usr/local/bin/cx-medir"
[ "$DESKTOP" = leve ] && sed -i 's/sleep 720;/sleep 1500;/' "$R/etc/systemd/system/cx-limite.service" || true
arch-chroot "$R" systemctl enable cx-limite.service NetworkManager.service
if [ "$DESKTOP" = leve ]; then
  arch-chroot "$R" systemctl enable bluetooth.service power-profiles-daemon.service
  arch-chroot "$R" usermod -aG wheel cx # administra o computador (senha pedida pelo diálogo de autorização)
fi
arch-chroot "$R" chown -R cx:cx /home/cx

sed -i 's/ autodetect//; s/^MODULES=.*/MODULES=(virtio_pci virtio_blk virtio_gpu ext4)/' "$R/etc/mkinitcpio.conf"
arch-chroot "$R" mkinitcpio -P
cp "$R/boot/vmlinuz-linux" "$R/boot/initramfs-linux.img" /out/
if [ "$DESKTOP" = plasma ]; then pacotes=(plasma-workspace kwin qt6-base linux mesa); else pacotes=(hyprland quickshell qt6-base linux mesa); fi
pacman --root "$R" --dbpath "$R/var/lib/pacman" -Q "${pacotes[@]}" > /out/resultado/versoes.txt
cat /out/resultado/versoes.txt
mke2fs -q -t ext4 -d "$R" /out/root.img 8G
