#!/usr/bin/env bash
# Roda como root num container archlinux privilegiado. Monta o shell ORIGINAL (v2.6.0)
# numa imagem de disco (modo "disco") ou numa ISO releng (modo "iso"). Saida em /out.
set -euxo pipefail
MODO=${1:?disco ou iso}
SHELL_TAG=v2.6.0
M3SHAPES_REV=32ad9ce328bb77ed349b40a3be10ee9ea610b8ab   # o mesmo do flake.lock do v2.6.0
CAVA_TAG=1.0.0                                          # LukashonakV/cava (libcava)

RUNTIME=(hyprland quickshell qt6-base qt6-declarative qt6-multimedia qt6-imageformats qt6-svg qt6-wayland
  pipewire wireplumber networkmanager brightnessctl ddcutil lm_sensors libqalculate aubio fftw iniparser swappy
  wl-clipboard fish power-profiles-daemon upower libnotify libxml2 xkeyboard-config mesa
  ttf-material-symbols-variable ttf-cascadia-code-nerd)
pacman -Syu --noconfirm --needed base-devel git cmake ninja meson qt6-shadertools arch-install-scripts archiso "${RUNTIME[@]}"

mkdir -p /src /out/resultado && cd /src
git clone -q --depth 1 --branch "$CAVA_TAG" https://github.com/LukashonakV/cava
git clone -q https://github.com/soramanew/m3shapes && git -C m3shapes checkout -q "$M3SHAPES_REV"
git clone -q --branch "$SHELL_TAG" https://github.com/caelestia-dots/shell

(cd cava && meson setup build --prefix=/usr --buildtype=release && meson install -C build)
cmake -S m3shapes -B m3shapes/build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/
cmake --build m3shapes/build
cmake -S shell -B shell/build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/ -DINSTALL_QMLDIR=usr/lib/qt6/qml
cmake --build shell/build

instalar() { # destino
  meson install -C cava/build --destdir "$1"
  DESTDIR="$1" cmake --install m3shapes/build
  DESTDIR="$1" cmake --install shell/build
}

if [ "$MODO" = iso ]; then
  cp -r /usr/share/archiso/configs/releng /prof
  printf '%s\n' "${RUNTIME[@]}" >> /prof/packages.x86_64
  instalar /prof/airootfs
  mkarchiso -w /work -o /isoout /prof
  stat -c 'iso_bytes: %s  arquivo: %n' /isoout/*.iso | tee /out/resultado/iso-tamanho.txt
  exit 0
fi

R=/rootfs
mkdir -p "$R"
pacstrap -K "$R" base linux mkinitcpio "${RUNTIME[@]}"
instalar "$R"
install -m755 /repo/medir-linha-de-base.sh "$R/usr/local/bin/"
arch-chroot "$R" useradd -m -G uucp,video,input cx

mkdir -p "$R/etc/systemd/system/getty@tty1.service.d" "$R/home/cx/.config/hypr" "$R/home/cx/.config/caelestia"
# Sem isso o shell bloqueia a tela aos 180 s e a desliga aos 300 s, no meio da medicao.
echo '{"general":{"idle":{"timeouts":[]}}}' > "$R/home/cx/.config/caelestia/shell.json"
cat > "$R/etc/systemd/system/getty@tty1.service.d/autologin.conf" <<'CONF'
[Service]
ExecStart=
ExecStart=-/usr/bin/agetty --autologin cx --noclear %I $TERM
CONF
echo '[[ $(tty) == /dev/tty1 ]] && exec start-hyprland' > "$R/home/cx/.bash_profile"
cat > "$R/home/cx/.config/hypr/hyprland.lua" <<'LUA'
hl.monitor({ output = "", mode = "1920x1080", position = "auto", scale = 1 })
hl.on("hyprland.start", function()
  hl.exec_cmd("qs -c caelestia -n -d")
  hl.exec_cmd("/usr/local/bin/cx-medir")
end)
LUA
cat > "$R/usr/local/bin/cx-medir" <<'SH'
#!/usr/bin/env bash
exec >/dev/ttyS0 2>&1
ok=nao
for _ in $(seq 180); do hyprctl layers 2>/dev/null | grep -q 'caelestia-' && { ok=sim; break; }; sleep 1; done
echo "shell_visivel: $ok  segundos_desde_o_boot: $(cut -d' ' -f1 /proc/uptime)"
hyprctl monitors | grep -E '^Monitor|@'
hyprctl layers | grep namespace
sleep 300
bash /usr/local/bin/medir-linha-de-base.sh 60
echo "--- log do shell"; qs -c caelestia log 2>&1 | tail -60
[ "$ok" = sim ] && echo CX-FIM || echo CX-SEM-SHELL
SH
cat > "$R/etc/systemd/system/cx-limite.service" <<'CONF'
[Service]
ExecStart=/bin/sh -c 'sleep 720; journalctl -b --no-pager | tail -300 >/dev/ttyS0; echo CX-TIMEOUT >/dev/ttyS0'
[Install]
WantedBy=multi-user.target
CONF
chmod 755 "$R/usr/local/bin/cx-medir"
arch-chroot "$R" systemctl enable cx-limite.service NetworkManager.service
arch-chroot "$R" chown -R cx:cx /home/cx

sed -i 's/ autodetect//; s/^MODULES=.*/MODULES=(virtio_pci virtio_blk virtio_gpu ext4)/' "$R/etc/mkinitcpio.conf"
arch-chroot "$R" mkinitcpio -P
cp "$R/boot/vmlinuz-linux" "$R/boot/initramfs-linux.img" /out/
pacman --root "$R" --dbpath "$R/var/lib/pacman" -Q hyprland quickshell qt6-base linux mesa > /out/resultado/versoes.txt
cat /out/resultado/versoes.txt
mke2fs -q -t ext4 -d "$R" /out/root.img 8G
