#!/usr/bin/env bash
# Parte do construir.sh (modo atualizacao), como root no container: um Cx OS instalado em btrfs, com as
# cópias do snapper como o instalador deixa, e três "próximas versões" num repositório local: certa,
# sem assinatura e com um byte trocado. Uso: atualizacao-disco.sh RAIZ
set -euxo pipefail
R=${1:?raiz}
REPO=/repo
export GNUPGHOME=/tmp/gpg-teste

# A próxima versão: um número a mais no pacote e um arquivo novo (usado para falhar no meio da instalação).
mkdir -p /tmp/prox && chown montador /tmp/prox
su montador -c "cd /home/montador/repo/distro/pkg/cxos-desktop &&
  sed -i 's/^pkgrel=.*/pkgrel=$((${CXOS_REL:-1} + 1))/' PKGBUILD &&
  sed -i '/^package() {/a\\  install -Dm644 /dev/null \"\$pkgdir/usr/share/cxos/teste-novidade/arquivo\"' PKGBUILD &&
  PKGDEST=/tmp/prox makepkg -R -f -d --noconfirm"
nova=$(ls /tmp/prox/cxos-desktop-*.pkg.tar.zst)
gpg --batch --pinentry-mode loopback --passphrase '' --detach-sign "$nova"

pacstrap -K "$R" base linux mkinitcpio cxos-desktop sudo btrfs-progs snapper snap-pac gnome-text-editor python-gobject python-dbusmock at-spi2-core
ln -sf /usr/share/zoneinfo/America/Sao_Paulo "$R/etc/localtime"
arch-chroot "$R" pacman-key --populate archlinux cxos

# Os repositórios de teste (o computador troca o atalho "atual" para escolher qual vê).
repo() { # pasta, pacote, assinatura (ou vazio)
  mkdir -p "$R/srv/cx/$1"
  cp "$2" "$R/srv/cx/$1/$(basename "$nova")"
  [ -z "${3:-}" ] || cp "$3" "$R/srv/cx/$1/$(basename "$nova").sig"
  repo-add --include-sigs "$R/srv/cx/$1/cxos.db.tar.gz" "$R/srv/cx/$1/$(basename "$nova")"
  { echo "Cx OS de teste"; echo; sed '/^<!--/,/-->/d' "$REPO/distro/notas.md"; } >"$R/srv/cx/$1/notas.txt"
}
repo nova "$nova" "$nova.sig"
repo sem-assinatura "$nova"
# Um byte trocado no servidor depois de o índice ser feito.
repo trocado "$nova" "$nova.sig"
alvo="$R/srv/cx/trocado/$(basename "$nova")"
meio=$(($(stat -c %s "$alvo") / 2))
b=$(od -An -tu1 -j"$meio" -N1 "$alvo" | tr -d ' ')
printf "\\$(printf %03o $((b ^ 1)))" | dd of="$alvo" bs=1 seek="$meio" conv=notrunc status=none
ln -s nova "$R/srv/cx/atual"
printf '\n[cxos]\nSigLevel = Required DatabaseOptional\nServer = file:///srv/cx/atual\n' >>"$R/etc/pacman.conf"

# Cópias antes de cada mudança, como o instalador configura (distro/instalador/final.sh).
modelo=$R/usr/share/snapper/config-templates/default
install -Dm640 "$modelo" "$R/etc/snapper/configs/root"
sed -i 's|^ALLOW_GROUPS=.*|ALLOW_GROUPS="wheel"|; s|^TIMELINE_CREATE=.*|TIMELINE_CREATE="no"|' "$R/etc/snapper/configs/root"
sed -i 's|^SNAPPER_CONFIGS=.*|SNAPPER_CONFIGS="root"|' "$R/etc/conf.d/snapper"

# A pessoa de teste entra sozinha; o teste comanda pela porta serial.
arch-chroot "$R" useradd -m -G uucp,video,input,wheel cx
echo 'cx:teste123' | arch-chroot "$R" chpasswd
echo '%wheel ALL=(ALL) ALL' >"$R/etc/sudoers.d/wheel"
chmod 440 "$R/etc/sudoers.d/wheel"
mkdir -p "$R/etc/systemd/system/getty@tty1.service.d" "$R/home/cx/.config/cxos"
printf '[Service]\nExecStart=\nExecStart=-/usr/bin/agetty --autologin cx --noclear %%I $TERM\n' >"$R/etc/systemd/system/getty@tty1.service.d/autologin.conf"
# shellcheck disable=SC2016 # expandido no login
echo '[[ $(tty) == /dev/tty1 ]] && exec start-hyprland' >"$R/home/cx/.bash_profile"
touch "$R/home/cx/.config/cxos/boas-vindas"
install -m755 "$REPO/ci/atualizacao-dentro.py" "$R/usr/local/bin/cx-atualiza"
arch-chroot "$R" chown -R cx:cx /home/cx
arch-chroot "$R" systemctl enable NetworkManager.service
# O UPower de mentira do teste da bateria precisa de permissão no barramento do sistema.
mkdir -p "$R/etc/dbus-1/system.d"
echo '<busconfig><policy user="root"><allow send_destination="org.freedesktop.UPower"/></policy></busconfig>' >"$R/etc/dbus-1/system.d/cx-teste-upower.conf"
sed -i 's/ autodetect//; s/^MODULES=.*/MODULES=(virtio_pci virtio_blk virtio_gpu btrfs)/' "$R/etc/mkinitcpio.conf"
printf '%s\n' '/dev/vda / btrfs subvol=@ 0 0' '/dev/vda /home btrfs subvol=@home 0 0' '/dev/vda /var/log btrfs subvol=@log 0 0' \
  '/dev/vda /var/cache btrfs subvol=@cache 0 0' '/dev/vda /.snapshots btrfs subvol=@snapshots 0 0' >"$R/etc/fstab"
arch-chroot "$R" mkinitcpio -P
cp "$R/boot/vmlinuz-linux" "$R/boot/initramfs-linux.img" /out/
rm -rf "$R"/var/cache/pacman/pkg/*

# O disco, com os mesmos subvolumes do instalador.
truncate -s 14G /out/root.img
mkfs.btrfs -q /out/root.img
mkdir -p /mnt/img
mount -o loop /out/root.img /mnt/img
for s in @ @home @log @cache @snapshots; do btrfs subvolume create "/mnt/img/$s"; done
cp -a "$R/." /mnt/img/@/
for par in home:@home var/log:@log var/cache:@cache; do
  pasta=${par%:*}
  find "/mnt/img/@/$pasta" -mindepth 1 -maxdepth 1 -exec mv -t "/mnt/img/${par#*:}" {} +
done
mkdir -p /mnt/img/@/.snapshots
chmod 750 /mnt/img/@snapshots
umount /mnt/img
