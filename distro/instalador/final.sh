#!/bin/sh
# No sistema instalado (chroot): chaveiro do pacman, login, firewall e remoção do instalador.
set -eu
install -m644 /usr/share/cxos-instalador/greetd.toml /etc/greetd/config.toml
install -m644 /usr/share/cxos-instalador/nftables.conf /etc/nftables.conf
# Achar impressoras na rede (mDNS), sem anunciar este computador.
sed -i '/^hosts:/ s/resolve/mdns_minimal [NOTFOUND=return] resolve/' /etc/nsswitch.conf
sed -i 's/^#\?disable-publishing=.*/disable-publishing=yes/' /etc/avahi/avahi-daemon.conf
pacman-key --init
pacman-key --populate archlinux
# Atualizações do Cx OS (D69). Com a chave (distro/chave): só pacotes assinados, no endereço das versões assinadas.
# Sem ela (imagem de teste feita antes da chave): como as instalações de antes, que aprendem a chave pela
# versão-ponte (cxos-desktop.install). Exigir assinatura sem conhecer a chave travaria o sistema inteiro.
if [ -f /usr/share/pacman/keyrings/cxos.gpg ]; then
  pacman-key --populate cxos
  nivel='Required DatabaseOptional' release=atualizacoes
else
  nivel='Optional TrustAll' release=repo
fi
printf '\n[cxos]\nSigLevel = %s\nServer = https://github.com/caiquexYT/Cx-OS/releases/download/%s\n' "$nivel" "$release" >>/etc/pacman.conf
pacman -Rns --noconfirm calamares-cxos mkinitcpio-archiso syslinux memtest86+ memtest86+-efi
# O GRUB não lê, no btrfs, um arquivo que termina num "buraco" (o instalador copia com rsync -S, que os cria):
# o sistema instalado parava no menu com "fim de arquivo prematuro". Regrava inteiro o que o GRUB carrega
# (/boot) e a origem do kernel, que um hook do pacman copia para /boot.
for f in /usr/lib/modules/*/vmlinuz /boot/*; do
  [ -f "$f" ] || continue
  cp --reflink=never --sparse=never -p "$f" "$f.cxos"
  mv "$f.cxos" "$f"
done
# O menu de inicialização listava todas as entradas da placa-mãe ("EFI Internal Shell", "UEFI Misc Device"...),
# que confundem quem não é técnico. O NoExtract impede que uma atualização do GRUB as traga de volta.
sed -i '/^\[options\]/a NoExtract = etc/grub.d/31_efi_bootnext' /etc/pacman.conf
rm -f /etc/grub.d/31_efi_bootnext
# Cópias do sistema antes de cada mudança (snap-pac), com volta pelo menu de inicialização. Só em btrfs
# com o subvolume próprio das cópias (instalação manual em ext4 fica sem). Depois da remoção acima, para
# a primeira cópia ser do sistema já pronto.
if [ "$(findmnt -no FSTYPE /.snapshots)" = btrfs ]; then
  chmod 750 /.snapshots
  modelo=/usr/share/snapper/config-templates/default
  [ -f "$modelo" ] || modelo=/etc/snapper/config-templates/default
  install -Dm640 "$modelo" /etc/snapper/configs/root
  sed -i 's|^ALLOW_GROUPS=.*|ALLOW_GROUPS="wheel"|; s|^NUMBER_LIMIT=.*|NUMBER_LIMIT="10"|
    s|^NUMBER_LIMIT_IMPORTANT=.*|NUMBER_LIMIT_IMPORTANT="4"|; s|^TIMELINE_CREATE=.*|TIMELINE_CREATE="no"|' /etc/snapper/configs/root
  sed -i 's|^SNAPPER_CONFIGS=.*|SNAPPER_CONFIGS="root"|' /etc/conf.d/snapper
  echo 'GRUB_BTRFS_SUBMENUNAME="Voltar a uma cópia anterior"' >>/etc/default/grub-btrfs/config # o último vale
  systemctl enable grub-btrfsd.service snapper-cleanup.timer
fi
grub-mkconfig -o /boot/grub/grub.cfg # o menu já tinha sido gerado, antes destes ajustes
# M-21: com Windows neste computador, o relógio da placa-mãe fica na hora local, que é o que o Windows
# espera; senão, cada um acerta o relógio do outro e a hora aparece errada ao trocar de sistema.
if os-prober 2>/dev/null | grep -qi windows; then
  hwclock --systohc --localtime || printf '0.0 0 0.0\n0\nLOCAL\n' >/etc/adjtime
fi
# M-26: a cópia do sistema como saiu da instalação, para "restaurar de fábrica". Sem algoritmo de limpeza:
# nunca é apagada sozinha. Por último, para ter o sistema já pronto.
[ ! -f /etc/snapper/configs/root ] || snapper --no-dbus -c root create -t single -d "Estado de fábrica"
