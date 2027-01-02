#!/usr/bin/env bash
# O pacote foi assinado por uma chave do Cx OS que ainda vale? Uso: conferir-assinatura.sh PACOTE [PASTA-DA-CHAVE]
# (a assinatura é o arquivo PACOTE.sig; a chave pública, distro/chave/cxos.asc).
set -euo pipefail
pacote=${1:?pacote}
chave=${2:-$(dirname "$(realpath "$0")")/../distro/chave}
[ -f "$chave/cxos.asc" ] || { echo "PARADO: falta a chave pública (distro/chave/cxos.asc)" >&2; exit 2; }
[ -f "$pacote.sig" ] || { echo "PARADO: falta a assinatura $(basename "$pacote").sig" >&2; exit 3; }
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
gpg --homedir "$d" --batch --quiet --import "$chave/cxos.asc"
estado=$(gpg --homedir "$d" --batch --status-fd 1 --verify "$pacote.sig" "$pacote" 2>/dev/null) ||
  { echo "RECUSADO: a assinatura não confere com $(basename "$pacote")" >&2; exit 4; }
# VALIDSIG <chave que assinou> ... <chave principal>
digitais=$(awk '$2 == "VALIDSIG" {print $3; print $NF}' <<<"$estado")
[ -n "$digitais" ] || { echo "RECUSADO: assinatura sem uma chave válida do Cx OS" >&2; exit 4; }
if [ -f "$chave/revogadas" ] && grep -qiF -f <(printf '%s\n' "$digitais") "$chave/revogadas"; then
  echo "RECUSADO: assinado por uma chave cancelada" >&2
  exit 4
fi
echo "assinatura certa: $(head -1 <<<"$digitais")"
