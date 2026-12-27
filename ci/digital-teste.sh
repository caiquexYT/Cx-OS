#!/bin/sh
# D-09: ligar duas vezes não repete a linha; desligar deixa os arquivos como estavam.
set -eu
aqui=$(cd "$(dirname "$0")" && pwd); d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
mkdir -p "$d/etc/pam.d" "$d/usr/lib/pam.d"
printf '#%%PAM-1.0\nauth include system-auth\naccount include system-auth\n' >"$d/etc/pam.d/sudo"
printf '#%%PAM-1.0\nauth include system-auth\n' >"$d/usr/lib/pam.d/polkit-1"
cp "$d/etc/pam.d/sudo" "$d/antes"
digital() { CXOS_RAIZ=$d sh "$aqui/../distro/raiz/usr/lib/cxos/digital" "$@"; }
digital ligar; digital ligar
for s in sudo polkit-1; do
  [ "$(grep -c pam_fprintd "$d/etc/pam.d/$s")" = 1 ] || { echo "FALHOU D-09: $s"; cat "$d/etc/pam.d/$s"; exit 1; }
  [ "$(grep -m1 '^auth' "$d/etc/pam.d/$s")" = 'auth sufficient pam_fprintd.so' ] || { echo "FALHOU D-09: ordem em $s"; exit 1; }
done
digital desligar
cmp "$d/antes" "$d/etc/pam.d/sudo" && [ ! -e "$d/etc/pam.d/polkit-1" ] || { echo "FALHOU D-09: desligar"; exit 1; }
echo "PASSOU D-09: digital liga e desliga no sudo e nas janelas de administrador sem deixar resto"
