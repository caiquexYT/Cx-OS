#!/bin/sh
# Chave pública do Cx OS no formato de chaveiro do pacman (pacman-key --populate cxos).
# Uso: chaveiro.sh PASTA-DA-CHAVE DESTINO. Sem cxos.asc não faz nada.
set -eu
[ -f "$1/cxos.asc" ] || exit 0
install -Dm644 "$1/cxos.asc" "$2/cxos.gpg"
gpg --batch --with-colons --show-keys "$1/cxos.asc" |
  awk -F: '$1 == "pub" {principal = 1} $1 == "fpr" && principal {print $10 ":4:"; principal = 0}' >"$2/cxos-trusted"
grep -vE '^[[:space:]]*(#|$)' "$1/revogadas" 2>/dev/null >"$2/cxos-revoked" || true
