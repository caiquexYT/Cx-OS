#!/usr/bin/env bash
# Última conferência antes de publicar (roda como root num container archlinux). Recebe a pasta do preparo
# (ramo cx-os-preparo) e monta em /out exatamente o que vai para a release: o MESMO pacote testado e
# assinado, o índice, a assinatura e as notas. Não reconstrói nada e não publica.
# Uso: conferir-publicacao.sh PREPARO [ENDEREÇO-DO-QUE-ESTÁ-PUBLICADO]
set -euo pipefail
P=${1:?pasta do preparo}
publicado=${2:-}
aqui=$(dirname "$(realpath "$0")")
pacote=$(ls "$P"/cxos-desktop-*.pkg.tar.zst)
bash "$aqui/conferir-assinatura.sh" "$pacote"
bsdtar -tf "$pacote" usr/share/pacman/keyrings/cxos.gpg >/dev/null 2>&1 ||
  { echo "PARADO: o pacote não traz a chave do Cx OS (refaça o preparo com distro/chave/cxos.asc)." >&2; exit 5; }
grep -qE '^Revisado por: *[^ ]' "$P/notas.txt" ||
  { echo "PARADO: as notas da versão ainda não foram revisadas (linha \"Revisado por:\")." >&2; exit 5; }
# Versão do Hyprland mudou em relação à publicada: as notas precisam de um aviso destacado (seção 2.3).
novo=$(bsdtar -xOf "$pacote" .PKGINFO | sed -n 's/^depend = hyprland=//p')
if [ -n "$publicado" ]; then
  velho=$(curl -fsSL --max-time 60 "$publicado/cxos.db" | bsdtar -xOf - | awk -F= '$1 == "hyprland" && !v {v = $2} END {print v}') ||
    { echo "PARADO: não consegui ler a versão publicada em $publicado." >&2; exit 5; }
  if [ -n "$velho" ] && [ "$velho" != "$novo" ] && ! grep -q '^ATENÇÃO' "$P/notas.txt"; then
    echo "PARADO: o Hyprland muda de $velho para $novo e as notas não têm um parágrafo começando com ATENÇÃO." >&2
    exit 5
  fi
fi
mkdir -p /out
cp "$pacote" "$pacote.sig" "$P/notas.txt" /out/
repo-add --include-sigs /tmp/cxos.db.tar.gz "/out/$(basename "$pacote")"
cp --remove-destination /tmp/cxos.db.tar.gz /out/cxos.db # o pacman pede cxos.db; nas Releases não há atalhos
cp --remove-destination /tmp/cxos.files.tar.gz /out/cxos.files
# Versão-ponte, para quem já tem o Cx OS sem a chave: o pacman deles recusa qualquer assinatura de chave que
# não conhece (testado: ci/transicao-teste.sh), então ela vai sem assinatura, uma única vez, ao endereço antigo.
mkdir -p /out/ponte
cp "$pacote" /out/ponte/
repo-add /tmp/ponte.db.tar.gz "/out/ponte/$(basename "$pacote")"
cp --remove-destination /tmp/ponte.db.tar.gz /out/ponte/cxos.db
cp --remove-destination /tmp/ponte.files.tar.gz /out/ponte/cxos.files
echo "pronto para publicar: $(basename "$pacote")"
