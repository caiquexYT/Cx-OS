#!/bin/sh
# No sistema instalado (chroot): chaveiro do pacman, login, firewall e remoção do instalador.
set -eu
install -m644 /usr/share/cxos-instalador/greetd.toml /etc/greetd/config.toml
install -m644 /usr/share/cxos-instalador/nftables.conf /etc/nftables.conf
pacman-key --init
pacman-key --populate archlinux
pacman -Rns --noconfirm calamares-cxos mkinitcpio-archiso syslinux memtest86+ memtest86+-efi
