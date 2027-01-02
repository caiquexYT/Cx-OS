#!/usr/bin/env bash
# Preparo de uma atualização (roda como root num container archlinux). Monta o pacote e o índice a partir de
# /repo e deixa em /out. Assina com a chave do dono (CXOS_CHAVE, CXOS_SENHA), se houver. NUNCA publica.
# Saída: 0 preparado e assinado; 3 preparado sem assinatura (não serve para publicar); 2 parado, sem nada.
set -euo pipefail
REPO=/repo
[ -f "$REPO/distro/chave/cxos.asc" ] || { echo "PARADO: falta a chave pública (distro/chave/cxos.asc). Nada foi preparado."; exit 2; }
bash "$REPO/ci/construir.sh" repo
pacote=$(ls /out/cxos-desktop-*.pkg.tar.zst)
versao=$(basename "$pacote" | sed 's/^cxos-desktop-\(.*\)-x86_64\.pkg\.tar\.zst$/\1/')

# Notas da versão em linguagem simples, mostradas pelo "Ver o que muda".
{ echo "Cx OS $versao"; echo; sed "/^<!--/,/-->/d" "$REPO/distro/notas.md"; } >/out/notas.txt

codigo=0
if [ -n "${CXOS_CHAVE:-}" ]; then
  export GNUPGHOME
  GNUPGHOME=$(mktemp -d)
  printf '%s\n' "$CXOS_CHAVE" | gpg --batch --quiet --import
  printf '%s\n' "${CXOS_SENHA:-}" | gpg --batch --yes --pinentry-mode loopback --passphrase-fd 0 --detach-sign "$pacote"
  gpgconf --kill all
  unset GNUPGHOME
  bash "$REPO/ci/conferir-assinatura.sh" "$pacote" "$REPO/distro/chave"
  repo-add --include-sigs /tmp/indice.db.tar.gz "$pacote" # o índice leva a assinatura
  cp --remove-destination /tmp/indice.db.tar.gz /out/cxos.db
  cp --remove-destination /tmp/indice.files.tar.gz /out/cxos.files
else
  codigo=3
  echo "PARADO: sem a chave privada. O pacote não foi assinado e não pode ser publicado (docs/ASSINATURA.md)."
fi
(cd /out && sha256sum -- *.pkg.tar.zst cxos.db >SHA256SUMS)
echo "$versao" >/out/versao
exit "$codigo"
