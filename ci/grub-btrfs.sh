#!/usr/bin/env bash
# No container Arch (privilegiado): o GRUB consegue ler o kernel num btrfs gravado como o instalador grava?
set -uo pipefail
pacman -Syu --noconfirm --needed grub btrfs-progs linux rsync e2fsprogs >/dev/null
V=$(ls /usr/lib/modules/*/vmlinuz | head -1); ls -l "$V"; grub-fstest --version
caso() { # nome, opção de montagem, comando de cópia
  local img=/tmp/$1.img m=/mnt/$1
  truncate -s 1G "$img"; mkfs.btrfs -q -f "$img"; mkdir -p "$m"
  mount -o "loop,$2" "$img" "$m" || return 1
  btrfs subvolume create "$m/@" >/dev/null; mkdir "$m/@/boot"
  $3 "$V" "$m/@/boot/vmlinuz-linux"
  sync; filefrag -v "$m/@/boot/vmlinuz-linux" | sed -n 1,12p; umount "$m"
  if grub-fstest "$img" cmp "(loop0)/@/boot/vmlinuz-linux" "$V"; then echo "CASO $1: GRUB LÊ"; else echo "CASO $1: GRUB NÃO LÊ"; fi
}
caso como-o-instalador compress=zstd:1 "rsync -aHAXSr"
caso sem-buracos compress=zstd:1 "cp --sparse=never"
caso sem-compressao compress=no "rsync -aHAXSr"
caso sem-nada compress=no "cp --sparse=never"
