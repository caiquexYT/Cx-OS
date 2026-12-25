#!/usr/bin/env bash
# Monta em $1 o perfil da ISO do Cx OS a partir do releng do archiso instalado.
# Do releng ficam o arranque BIOS/UEFI e a preparação do chaveiro do pacman; saem as partes de imagem
# de resgate (sshd com root sem senha, script passado no arranque, iwd/networkd, cloud-init).
set -euo pipefail
P=${1:?pasta do perfil}
AQUI=$(dirname "$(realpath "$0")")
RELENG=${RELENG:-/usr/share/archiso/configs/releng}
cp -r "$RELENG" "$P"
A=$P/airootfs
U=etc/systemd/system

rm -rf "$A/root" "$A/usr" "$A/etc/ssh" "$A/etc/motd" "$A/etc/resolv.conf" "$A/etc/systemd" "$P/grub"
mkdir -p "$A/$U"
cp -P "$RELENG/airootfs/$U/pacman-init.service" "$RELENG/airootfs/$U/etc-pacman.d-gnupg.mount" "$A/$U/"
cp -r "$AQUI/../sistema/." "$AQUI/airootfs/." "$A/"
echo cxos > "$A/etc/hostname"
ln -sfn /usr/share/zoneinfo/America/Sao_Paulo "$A/etc/localtime"
echo 'root:!*:14871::::::' > "$A/etc/shadow" # root sem senha utilizável (só sudo)
mkdir -p "$A/$U/multi-user.target.wants"
for s in NetworkManager bluetooth power-profiles-daemon pacman-init; do
  origem=/usr/lib/systemd/system/$s.service
  if [ "$s" = pacman-init ]; then origem=../pacman-init.service; fi
  ln -s "$origem" "$A/$U/multi-user.target.wants/$s.service"
done
mkdir -p "$A/$U/sockets.target.wants"
ln -s /usr/lib/systemd/system/cups.socket "$A/$U/sockets.target.wants/cups.socket" # impressoras já funcionam

grep -vE '^\s*(#|$)' "$AQUI/pacotes.txt" > "$P/packages.x86_64"

# Menus de arranque com o nome do Cx OS, sem a arte e as opções da imagem de instalação original.
rm -f "$P/syslinux/splash.png" "$P/syslinux/archiso_pxe.cfg" "$P/syslinux/archiso_pxe-linux.cfg" \
  "$P/efiboot/loader/entries/02-archiso-speech-linux.conf"
printf 'DEFAULT sys\n\nLABEL sys\nCONFIG archiso_sys.cfg\n' > "$P/syslinux/syslinux.cfg"
sed -i 's/^MENU TITLE .*/MENU TITLE Cx OS/; /^MENU BACKGROUND/d' "$P/syslinux/archiso_head.cfg"
cat > "$P/syslinux/archiso_sys-linux.cfg" <<'CFG'
LABEL arch
MENU LABEL Cx OS
LINUX /%INSTALL_DIR%/boot/%ARCH%/vmlinuz-linux
INITRD /%INSTALL_DIR%/boot/%ARCH%/initramfs-linux.img
APPEND archisobasedir=%INSTALL_DIR% archisosearchuuid=%ARCHISO_UUID% copytoram=n quiet loglevel=3 %KERNEL_PARAMS%
CFG
sed -i 's/^title .*/title    Cx OS/; s/%ARCHISO_UUID% /%ARCHISO_UUID% copytoram=n quiet loglevel=3 /' "$P/efiboot/loader/entries/01-archiso-linux.conf"

sed -i 's/^iso_name=.*/iso_name="cxos"/
  s/^iso_label=.*/iso_label="CXOS_$(date +%Y%m)"/
  s|^iso_publisher=.*|iso_publisher="Cx OS <https://github.com/caiquexYT/Cx-OS>"|
  s/^iso_application=.*/iso_application="Cx OS"/
  s/^install_dir=.*/install_dir="cxos"/' "$P/profiledef.sh"
# As permissões do releng citam arquivos que saíram.
sed -i '/^file_permissions=(/,/^)/c\file_permissions=(\n  ["/etc/shadow"]="0:0:400"\n  ["/etc/sudoers.d/cxos-ao-vivo"]="0:0:440"\n)' "$P/profiledef.sh"
