#!/bin/sh
# No sistema recém-copiado (chroot), antes do initramfs: tira o que é só do pendrive.
set -eu
rm -f /etc/mkinitcpio.conf.d/archiso.conf \
  /etc/profile.d/zz-cxos-ao-vivo.sh /etc/sudoers.d/cxos-ao-vivo /etc/polkit-1/rules.d/49-cxos-ao-vivo.rules \
  /etc/sysusers.d/cxos-ao-vivo.conf /etc/tmpfiles.d/cxos-ao-vivo.conf \
  /etc/systemd/system/getty@tty1.service.d/autologin.conf \
  /etc/systemd/system/multi-user.target.wants/pacman-init.service /etc/systemd/system/pacman-init.service \
  '/etc/systemd/system/etc-pacman.d-gnupg.mount' \
  /etc/pacman.d/hooks/uncomment-mirrors.hook /etc/pacman.d/hooks/zzzz99-remove-custom-hooks-from-airootfs.hook
echo 'root:!' | chpasswd -e # root sem senha utilizável
usermod -s /bin/bash root # o do pendrive é um shell que o sistema instalado não tem
# O preset do kernel veio do pendrive (só gera a imagem dele): sem o normal, o computador não liga.
cat >/etc/mkinitcpio.d/linux.preset <<'PRESET'
ALL_kver="/boot/vmlinuz-linux"
PRESETS=('default' 'fallback')
default_image="/boot/initramfs-linux.img"
fallback_image="/boot/initramfs-linux-fallback.img"
fallback_options="-S autodetect"
PRESET
# A conta da sessão ao vivo veio junto na cópia: não pode sobrar no computador (e o nome fica livre).
# -f porque, no chroot, o userdel vê os processos da própria sessão ao vivo.
if getent passwd cx >/dev/null; then userdel -rf cx; fi
