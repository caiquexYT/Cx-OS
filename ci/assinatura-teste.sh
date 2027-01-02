#!/usr/bin/env bash
# Roda como root num container archlinux. Aceites de assinatura (2.1 e 2.2), com uma chave descartável:
# o pacote assinado é aceito; com um byte trocado, sem assinatura ou assinado por outra chave é recusado
# pelo pacman sem mudar o sistema; sem chave o preparo para; sem assinatura ou sem revisão não publica.
set -euo pipefail
REPO=/repo
falhas=0
passou() { echo "PASSOU $1"; }
falhou() { echo "FALHOU $1"; falhas=$((falhas + 1)); }
espera() { # código esperado, nome, comando...
  local quero=$1 nome=$2 c=0
  shift 2
  "$@" >/tmp/saida 2>&1 || c=$?
  if [ "$c" = "$quero" ]; then passou "$nome"; else falhou "$nome (saída $c, esperava $quero): $(tail -3 /tmp/saida | tr '\n' ' ')"; fi
}
pacman -Syu --noconfirm --needed base-devel >/dev/null 2>&1

# Duas chaves descartáveis: a "do dono" e uma de estranho.
export GNUPGHOME=/tmp/gpg
mkdir -m 700 "$GNUPGHOME"
for quem in dono estranho; do
  gpg --batch --quiet --passphrase senha-de-teste --pinentry-mode loopback --quick-gen-key "Teste $quem <$quem@exemplo.invalid>" rsa3072 sign never
  gpg --batch --armor --export "$quem@exemplo.invalid" >"/tmp/$quem.asc"
done
mkdir -p /tmp/chave && cp /tmp/dono.asc /tmp/chave/cxos.asc
assinar() { # arquivo, chave
  rm -f "$1.sig"
  printf 'senha-de-teste\n' | gpg --batch --yes --pinentry-mode loopback --passphrase-fd 0 -u "$2@exemplo.invalid" --detach-sign "$1"
}
trocar_byte() { # arquivo: muda um byte no meio
  local meio=$(($(stat -c %s "$1") / 2)) b
  b=$(od -An -tu1 -j"$meio" -N1 "$1" | tr -d ' ')
  printf "\\$(printf %03o $((b ^ 1)))" | dd of="$1" bs=1 seek="$meio" conv=notrunc status=none
}

# Um pacote pequeno com o nome do Cx OS.
useradd -m monta
mkdir -p /tmp/p && cat >/tmp/p/PKGBUILD <<'P'
pkgname=cxos-desktop
pkgver=9.0
pkgrel=1
arch=(any)
depends=()
package() {
  install -Dm644 /dev/stdin "$pkgdir/usr/share/cx-teste/arquivo" <<<"assinado"
  sh /repo/distro/chave/chaveiro.sh /tmp/chave "$pkgdir/usr/share/pacman/keyrings" # como o pacote de verdade
}
P
chown -R monta /tmp/p
su monta -c "unset GNUPGHOME; cd /tmp/p && makepkg -f -d --noconfirm" >/dev/null 2>&1
pacote=$(ls /tmp/p/cxos-desktop-*.pkg.tar.zst)
cp "$pacote" /tmp/original.pkg.tar.zst

assinar "$pacote" dono
espera 0 "2.2 pacote assinado confere" bash "$REPO/ci/conferir-assinatura.sh" "$pacote" /tmp/chave
cp "$pacote.sig" /tmp/original.sig

# O pacman de um computador instalado: só confia na chave do dono e exige assinatura.
pacman-key --init >/dev/null 2>&1
pacman-key --add /tmp/dono.asc >/dev/null 2>&1
pacman-key --lsign-key dono@exemplo.invalid >/dev/null 2>&1
pacman-key --add /tmp/estranho.asc >/dev/null 2>&1 # conhecida, mas sem confiança
mkdir -p /tmp/repo
printf '\n[cxos]\nSigLevel = Required DatabaseOptional\nServer = file:///tmp/repo\n' >>/etc/pacman.conf
indice() { # com ou sem assinatura, conforme o .sig ao lado do pacote
  rm -f /tmp/repo/cxos.* && repo-add --include-sigs /tmp/repo/cxos.db.tar.gz /tmp/repo/*.pkg.tar.zst >/dev/null 2>&1
  pacman -Syy --noconfirm >/dev/null 2>&1 # -Syy: os índices de teste nascem no mesmo segundo
  rm -f /var/cache/pacman/pkg/cxos-desktop-*
}
instalar() { pacman -S --noconfirm cxos-desktop; }
instalado() { pacman -Q cxos-desktop >/dev/null 2>&1; }
recusado() { # nome
  local c=0
  instalar >/tmp/saida 2>&1 || c=$?
  if [ "$c" != 0 ] && ! instalado && [ ! -e /usr/share/cx-teste/arquivo ]; then passou "$1"; else falhou "$1: $(tail -3 /tmp/saida | tr '\n' ' ')"; fi
}
por_no_repo() { rm -f /tmp/repo/*.pkg.tar.zst*; cp /tmp/original.pkg.tar.zst "/tmp/repo/$(basename "$pacote")"; }
alvo=/tmp/repo/$(basename "$pacote")

por_no_repo && cp /tmp/original.sig "$alvo.sig" && indice
if instalar >/tmp/saida 2>&1 && instalado; then passou "2.2 o pacman aceita o assinado"; else falhou "2.2 aceitar o assinado: $(tail -3 /tmp/saida)"; fi
pacman -R --noconfirm cxos-desktop >/dev/null 2>&1

# Trocado no servidor depois de o índice ser feito.
por_no_repo && cp /tmp/original.sig "$alvo.sig" && indice && trocar_byte "$alvo"
recusado "2.2 um byte trocado é recusado"

# Quem controla o servidor refaz o índice: o pacote continua legível, mas a assinatura antiga não confere.
por_no_repo && zstd -dqc /tmp/original.pkg.tar.zst | zstd -q -19 --no-check -f -o "$alvo" && cp /tmp/original.sig "$alvo.sig" && indice
recusado "2.2 pacote refeito com índice novo é recusado pela assinatura"

por_no_repo && indice
recusado "1.2 pacote sem assinatura é recusado"

por_no_repo && assinar "$alvo" estranho && indice
recusado "1.2 assinado por outra chave é recusado"

# O preparo e a publicação.
mkdir -p /out
if [ ! -f "$REPO/distro/chave/cxos.asc" ]; then
  sem=0
  bash "$REPO/ci/preparar.sh" >/tmp/saida 2>&1 || sem=$?
  if [ "$sem" = 2 ] && [ -z "$(ls /out)" ]; then passou "2.1 sem chave o preparo para e não gera nada"
  else falhou "2.1 sem chave: saída $sem, /out=$(ls /out)"; fi
fi
mkdir -p /tmp/preparo
cp /tmp/original.pkg.tar.zst "/tmp/preparo/$(basename "$pacote")"
alvo=/tmp/preparo/$(basename "$pacote")
printf 'Cx OS 9.0\n\nRevisado por:\n' >/tmp/preparo/notas.txt
# A conferência usa a chave ao lado do script (distro/chave): uma cópia com a chave de teste.
mkdir -p /tmp/arvore/ci /tmp/arvore/distro
cp "$REPO/ci/conferir-assinatura.sh" "$REPO/ci/conferir-publicacao.sh" /tmp/arvore/ci/
cp -r /tmp/chave /tmp/arvore/distro/chave
publicacao() { rm -rf /out && bash /tmp/arvore/ci/conferir-publicacao.sh /tmp/preparo; }
espera 3 "2.1 sem assinatura não publica" publicacao
assinar "$alvo" dono
espera 5 "2.3 sem revisão das notas não publica" publicacao
sed -i 's/^Revisado por:.*/Revisado por: Pessoa de Teste/' /tmp/preparo/notas.txt
espera 0 "2.1 assinado e revisado fica pronto para publicar" publicacao
if [ -f /out/ponte/cxos.db ] && ! bsdtar -xOf /out/ponte/cxos.db | grep -q '^%PGPSIG%' && ! ls /out/ponte/*.sig >/dev/null 2>&1; then
  passou "a versão-ponte sai sem assinatura, separada"; else falhou "versão-ponte: $(ls /out/ponte 2>/dev/null)"; fi
if bsdtar -xOf /out/cxos.db | grep -q '^%PGPSIG%'; then passou "2.1 o índice leva a assinatura"; else falhou "2.1 índice sem assinatura"; fi
gpg --batch --with-colons --show-keys /tmp/dono.asc | awk -F: '$1=="fpr"{print $10; exit}' >/tmp/arvore/distro/chave/revogadas
espera 4 "2.2 chave cancelada não publica" publicacao
trocar_byte "$alvo"
rm /tmp/arvore/distro/chave/revogadas
espera 4 "2.2 um byte trocado não publica" publicacao

# Hyprland diferente do publicado: as notas precisam de um parágrafo começando com ATENÇÃO (2.3).
for v in 1 2; do
  mkdir -p /tmp/h$v && sed "s/^depends=.*/depends=(hyprland=$v)/" /tmp/p/PKGBUILD >/tmp/h$v/PKGBUILD
  chown -R monta /tmp/h$v && su monta -c "unset GNUPGHOME; cd /tmp/h$v && makepkg -f -d --noconfirm" >/dev/null 2>&1
done
mkdir -p /tmp/publicado && repo-add /tmp/publicado/cxos.db.tar.gz /tmp/h1/*.pkg.tar.zst >/dev/null 2>&1
cp --remove-destination /tmp/publicado/cxos.db.tar.gz /tmp/publicado/cxos.db
rm -rf /tmp/preparo && mkdir /tmp/preparo && cp /tmp/h2/*.pkg.tar.zst /tmp/preparo/
assinar "$(ls /tmp/preparo/*.pkg.tar.zst)" dono
printf 'Cx OS 9.0\n\nRevisado por: Pessoa de Teste\n' >/tmp/preparo/notas.txt
publicacao_nova() { rm -rf /out && bash /tmp/arvore/ci/conferir-publicacao.sh /tmp/preparo file:///tmp/publicado; }
espera 5 "2.3 Hyprland novo sem aviso destacado não publica" publicacao_nova
printf 'ATENÇÃO: o Hyprland muda nesta versão.\n' >>/tmp/preparo/notas.txt
espera 0 "2.3 com o aviso destacado fica pronto" publicacao_nova
echo "assinatura: $falhas falha(s)"
[ "$falhas" = 0 ]
