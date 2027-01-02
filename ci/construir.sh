#!/usr/bin/env bash
# Roda como root num container archlinux privilegiado. Empacota o Cx OS e monta:
#   disco  uma imagem de disco para o teste do desktop (ci/leve.sh), com atalhos de teste
#   iso    a ISO ao vivo (BIOS e UEFI), a partir do perfil releng do archiso
#   repo   o repositório de atualizações (pacotes e índice) que vai para as Releases
#   atualizacao  um disco btrfs com uma chave de teste e a "próxima versão" assinada (ci/atualizacao.sh)
set -euxo pipefail
MODO=${1:?disco, iso, repo ou atualizacao}
REPO=/repo
mkdir -p /out/resultado /localrepo

# A imagem Docker do Arch descarta traduções (NoExtract); o sistema instalado precisa delas.
sed -i '/^NoExtract/d' /etc/pacman.conf
pacman -Syu --noconfirm --needed base-devel git arch-install-scripts archiso hyprland sudo grub e2fsprogs

# O GitHub às vezes responde 503 quando várias máquinas baixam ao mesmo tempo: esperar e tentar de novo.
cat >>/etc/makepkg.conf <<'EOF'
DLAGENTS=('file::/usr/bin/curl -qgC - -o %o %u'
  'https::/usr/bin/curl -qgb "" -fLC - --retry 8 --retry-delay 30 --retry-all-errors -o %o %u'
  'http::/usr/bin/curl -qgb "" -fLC - --retry 8 --retry-delay 30 --retry-all-errors -o %o %u')
EOF
# makepkg não roda como root.
useradd -m montador
echo 'montador ALL=(ALL) NOPASSWD: /usr/bin/pacman' > /etc/sudoers.d/montador
cp -r "$REPO" /home/montador/repo
chown -R montador:montador /home/montador/repo /localrepo
# Versão crescente para as atualizações: número de commits e da publicação (CXOS_REV e CXOS_REL).
if [ -n "${CXOS_REV:-}" ]; then
  sed -i "s/^pkgver=.*/pkgver=0.1.0.r$CXOS_REV/; s/^pkgrel=.*/pkgrel=${CXOS_REL:-1}/" /home/montador/repo/distro/pkg/cxos-desktop/PKGBUILD
fi
# Só no disco de teste da atualização: uma chave descartável no lugar da chave do dono.
if [ "$MODO" = atualizacao ]; then
  export GNUPGHOME=/tmp/gpg-teste
  mkdir -m 700 "$GNUPGHOME"
  gpg --batch --quiet --passphrase '' --quick-gen-key 'Cx OS de teste <teste@exemplo.invalid>' rsa3072 sign never
  gpg --batch --armor --export teste@exemplo.invalid >/home/montador/repo/distro/chave/cxos.asc
  unset GNUPGHOME
fi
pacotes=(cxos-desktop)
if [ "$MODO" = iso ]; then pacotes+=(calamares-cxos); fi
for p in "${pacotes[@]}"; do
  su montador -c "cd /home/montador/repo/distro/pkg/$p && PKGDEST=/localrepo makepkg -s --noconfirm"
done
repo-add /localrepo/cxos.db.tar.gz /localrepo/*.pkg.tar.zst
if [ "$MODO" = repo ]; then
  cp /localrepo/*.pkg.tar.zst /out/
  cp --remove-destination /localrepo/cxos.db.tar.gz /out/cxos.db # o pacman pede cxos.db; nas Releases não há atalhos
  cp --remove-destination /localrepo/cxos.files.tar.gz /out/cxos.files
  exit 0
fi
printf '\n[cxos]\nSigLevel = Optional TrustAll\nServer = file:///localrepo\n' >> /etc/pacman.conf

mapfile -t APPS < <(grep -vE '^\s*(#|$)' "$REPO/distro/apps.txt")

if [ "$MODO" = iso ]; then
  bash "$REPO/distro/iso/perfil.sh" /prof
  printf '%s\n' cxos-desktop calamares-cxos "${APPS[@]}" >> /prof/packages.x86_64
  cp /etc/pacman.conf /prof/pacman.conf
  mkarchiso -v -w /work -o /out /prof >/out/resultado/mkarchiso.log 2>&1 || { tail -100 /out/resultado/mkarchiso.log; exit 1; }
  ( cd /out && sha256sum ./*.iso > resultado/SHA256SUMS && stat -c '%s %n' ./*.iso | tee resultado/iso-tamanho.txt )
  pacman --root /work/x86_64/airootfs --dbpath /work/x86_64/airootfs/var/lib/pacman -Qe > /out/resultado/pacotes.txt || true
  # D-32: a licença declarada de cada pacote que vai na ISO (a lista exata desta montagem).
  echo "--- LICENCAS"; LANG=C pacman --root /work/x86_64/airootfs --dbpath /work/x86_64/airootfs/var/lib/pacman -Qi |
    awk -F' +: ' '/^Name /{n=$2} /^Version /{v=$2} /^Licenses /{print n " " v " | " $2}' | tee /out/resultado/licencas.txt; echo "--- FIM-LICENCAS"
  # Só para o teste do D-03: um "gerenciador de boot do Windows" falso que se anuncia na porta serial.
  printf '%s\n' 'serial --unit=0 --speed=115200' 'terminal_output serial console' 'echo WINDOWS-DE-TESTE' 'sleep 90' 'reboot' >/tmp/win.cfg
  grub-mkstandalone -O x86_64-efi -o /out/resultado/windows-de-teste.efi "boot/grub/grub.cfg=/tmp/win.cfg"
  # Um disco com a "próxima versão" do Cx OS e uma atualização quebrada de propósito (A-20 e A-22).
  mkdir -p /tmp/prox && cp -r "$REPO/ci/quebra" /tmp/quebra && chown -R montador /tmp/prox /tmp/quebra
  su montador -c "cd /home/montador/repo/distro/pkg/cxos-desktop && sed -i 's/^pkgrel=.*/pkgrel=$((${CXOS_REL:-1} + 1))/' PKGBUILD && PKGDEST=/tmp/prox makepkg -R -f -d --noconfirm"
  su montador -c "cd /tmp/quebra && PKGDEST=/tmp/prox makepkg -f -d --noconfirm"
  chmod 755 /tmp/prox; mkfs.ext4 -q -F -d /tmp/prox /out/resultado/proxima.img 200M
  exit 0
fi

R=/rootfs
mkdir -p "$R/etc"
cp -r "$REPO/distro/sistema/." "$R/"   # antes, para o locale-gen do pacstrap já usar o locale.gen
if [ "$MODO" = atualizacao ]; then
  bash "$REPO/ci/atualizacao-disco.sh" "$R"
  exit 0
fi
pacstrap -K "$R" base linux mkinitcpio cxos-desktop sudo "${APPS[@]}" exfatprogs ntfsprogs hostapd dnsmasq electron wine network-manager-applet python-dbusmock gstreamer gst-plugin-pipewire # os últimos: só para os testes
ln -sf /usr/share/zoneinfo/America/Sao_Paulo "$R/etc/localtime"
arch-chroot "$R" useradd -m -G uucp,video,input,wheel cx
arch-chroot "$R" systemctl enable NetworkManager.service bluetooth.service power-profiles-daemon.service cups.socket
bash "$REPO/ci/teste-desktop.sh" "$R"
echo "--- entradas do menu"; arch-chroot "$R" sh -c 'grep -L "^NoDisplay=true" /usr/share/applications/*.desktop | sed "s|.*/||" | tr "\n" " "' || true; echo
sed -i 's/ autodetect//; s/^MODULES=.*/MODULES=(virtio_pci virtio_blk virtio_gpu ext4)/' "$R/etc/mkinitcpio.conf"
arch-chroot "$R" mkinitcpio -P
cp "$R/boot/vmlinuz-linux" "$R/boot/initramfs-linux.img" /out/
pacman --root "$R" --dbpath "$R/var/lib/pacman" -Q cxos-desktop hyprland quickshell qt6-base linux mesa firefox libreoffice-fresh | tee /out/resultado/versoes.txt
# Sem o cache de pacotes (mais de 1 GB): o disco de teste enchia no meio das gravações.
rm -rf "$R"/var/cache/pacman/pkg/*
df -h "$R" | tail -1; du -sxh "$R" | cut -f1
mke2fs -q -t ext4 -d "$R" /out/root.img 14G
