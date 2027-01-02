#!/usr/bin/env bash
# Exploração (não vai para a cx-os): um computador de antes (Optional TrustAll, sem a chave) recebe uma versão
# assinada. O que o pacman faz em cada formato?
set -uo pipefail
pacman -Syu --noconfirm --needed base-devel >/dev/null 2>&1
export GNUPGHOME=/tmp/gpg; mkdir -m 700 $GNUPGHOME
gpg --batch --quiet --passphrase x --pinentry-mode loopback --quick-gen-key "Dono <dono@exemplo.invalid>" rsa3072 sign never
gpg --batch --armor --export dono@exemplo.invalid >/tmp/dono.asc
unset GNUPGHOME
pacman-key --init >/dev/null 2>&1
useradd -m monta
for v in 8 9; do
  mkdir -p /tmp/p$v; printf 'pkgname=cxos-desktop\npkgver=%s\npkgrel=1\narch=(any)\npackage() { install -Dm644 /dev/stdin "$pkgdir/usr/share/cx-teste/v" <<<%s; }\n' $v $v >/tmp/p$v/PKGBUILD
  chown -R monta /tmp/p$v; su monta -c "cd /tmp/p$v && makepkg -f -d --noconfirm" >/dev/null 2>&1
done
v8=$(ls /tmp/p8/*.pkg.tar.zst); v9=$(ls /tmp/p9/*.pkg.tar.zst)
GNUPGHOME=/tmp/gpg gpg --batch --yes --pinentry-mode loopback --passphrase x --detach-sign "$v9"
printf '\n[cxos]\nSigLevel = Optional TrustAll\nServer = file:///tmp/repo\n' >>/etc/pacman.conf
mkdir -p /tmp/repo
monta_repo() { # pacote, com-sig-no-índice(sim/nao), arquivo-sig(sim/nao)
  rm -f /tmp/repo/*; cp "$1" /tmp/repo/
  local a=/tmp/repo/$(basename "$1")
  [ "$3" = sim ] && cp "$1.sig" "$a.sig"
  if [ "$2" = sim ]; then cp "$1.sig" "$a.sig"; repo-add --include-sigs /tmp/repo/cxos.db.tar.gz "$a" >/dev/null 2>&1; [ "$3" = sim ] || rm -f "$a.sig"
  else repo-add /tmp/repo/cxos.db.tar.gz "$a" >/dev/null 2>&1; fi
}
volta() { rm -f /var/cache/pacman/pkg/cxos-desktop-*; monta_repo "$v8" nao nao; pacman -Sy >/dev/null 2>&1; pacman -Rdd --noconfirm cxos-desktop >/dev/null 2>&1; pacman -S --noconfirm cxos-desktop >/dev/null 2>&1; rm -f /var/cache/pacman/pkg/cxos-desktop-*; }
for caso in "sim sim" "sim nao" "nao sim" "nao nao"; do
  volta
  monta_repo "$v9" $caso; pacman -Sy >/dev/null 2>&1
  echo "=== índice com assinatura=${caso% *}, arquivo .sig=${caso#* }"
  timeout 200 pacman -S --noconfirm cxos-desktop 2>&1 | tail -6
  echo "=== resultado: $(pacman -Q cxos-desktop)"
done
