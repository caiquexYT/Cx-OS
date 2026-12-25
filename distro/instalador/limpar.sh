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
# A conta da sessão ao vivo veio junto na cópia: não pode sobrar no computador (e o nome fica livre).
# -f porque, no chroot, o userdel vê os processos da própria sessão ao vivo.
if getent passwd cx >/dev/null; then userdel -rf cx; fi
