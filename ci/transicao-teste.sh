#!/usr/bin/env bash
# Roda como root num container archlinux. Quem já tinha o Cx OS (aceitando pacotes sem assinatura, sem a
# chave) passa a exigir assinatura pela versão-ponte, com o chaveiro e o script de instalação de verdade.
set -euo pipefail
REPO=/repo
falhas=0
passou() { echo "PASSOU $1"; }
falhou() { echo "FALHOU $1"; falhas=$((falhas + 1)); }
pacman -Syu --noconfirm --needed base-devel >/dev/null 2>&1

export GNUPGHOME=/tmp/gpg
mkdir -m 700 "$GNUPGHOME"
gpg --batch --quiet --passphrase x --pinentry-mode loopback --quick-gen-key "Dono <dono@exemplo.invalid>" rsa3072 sign never
mkdir -p /tmp/chave && gpg --batch --armor --export dono@exemplo.invalid >/tmp/chave/cxos.asc
unset GNUPGHOME
pacman-key --init >/dev/null 2>&1

useradd -m monta
monta() { # versão, leva-a-chave(sim/nao)
  local d=/tmp/p$1
  mkdir -p "$d"
  cp "$REPO/distro/pkg/cxos-desktop/cxos-desktop.install" "$d/"
  {
    printf 'pkgname=cxos-desktop\npkgver=%s\npkgrel=1\narch=(any)\ninstall=cxos-desktop.install\n' "$1"
    printf 'package() {\n  install -Dm644 /dev/stdin "$pkgdir/usr/share/cx-teste/versao" <<<%s\n' "$1"
    [ "$2" = nao ] || printf '  sh %s/distro/chave/chaveiro.sh /tmp/chave "$pkgdir/usr/share/pacman/keyrings"\n' "$REPO"
    printf '}\n'
  } >"$d/PKGBUILD"
  chown -R monta "$d"
  su monta -c "cd $d && makepkg -f -d --noconfirm" >/dev/null 2>&1
  ls "$d"/*.pkg.tar.zst
}
publica() { # pasta, pacote, assinado(sim/nao)
  mkdir -p "$1"
  rm -f "$1"/*
  cp "$2" "$1/"
  local a
  a="$1/$(basename "$2")"
  if [ "$3" = sim ]; then
    GNUPGHOME=/tmp/gpg gpg --batch --yes --pinentry-mode loopback --passphrase x --detach-sign "$a"
    repo-add --include-sigs "$1/cxos.db.tar.gz" "$a" >/dev/null 2>&1
  else
    repo-add "$1/cxos.db.tar.gz" "$a" >/dev/null 2>&1
  fi
}
atualiza() { pacman -Syy --noconfirm >/dev/null 2>&1 && timeout 200 pacman -S --noconfirm cxos-desktop >/tmp/saida 2>&1; }
versao() { pacman -Q cxos-desktop | awk '{print $2}'; }

v8=$(monta 8 nao)
v9=$(monta 9 sim)
v10=$(monta 10 sim)
v11=$(monta 11 sim)

base=/tmp/srv/caiquexYT/Cx-OS/releases/download
antigo=$base/repo
novo=$base/atualizacoes
printf '\n[cxos]\nSigLevel = Optional TrustAll\nServer = file://%s\n' "$antigo" >>/etc/pacman.conf

publica "$antigo" "$v8" nao
atualiza && [ "$(versao)" = 8-1 ] && passou "ponte: instalação de antes montada" || { falhou "instalação de antes: $(tail -3 /tmp/saida)"; exit 1; }

publica "$antigo" "$v9" nao # a versão-ponte
if atualiza && [ "$(versao)" = 9-1 ]; then passou "quem aceita sem assinatura instala a versão-ponte"
else falhou "ponte: $(tail -3 /tmp/saida | tr '\n' ' ')"; fi
cxos=$(sed -n '/^\[cxos\]$/,$p' /etc/pacman.conf)
if grep -q '^SigLevel = Required DatabaseOptional$' <<<"$cxos" && grep -q "^Server = file://$novo\$" <<<"$cxos"; then
  passou "a ponte muda para o endereço assinado e passa a exigir assinatura"
else falhou "pacman.conf depois da ponte: $(tr '\n' ' ' <<<"$cxos")"; fi

publica "$novo" "$v10" sim
if atualiza && [ "$(versao)" = 10-1 ]; then passou "depois da ponte, a versão assinada instala"
else falhou "assinada depois da ponte: $(tail -3 /tmp/saida | tr '\n' ' ')"; fi

publica "$novo" "$v11" nao
if ! atualiza && [ "$(versao)" = 10-1 ]; then passou "depois da ponte, versão sem assinatura é recusada"
else falhou "sem assinatura entrou: $(versao)"; fi

echo "transição: $falhas falha(s)"
[ "$falhas" = 0 ]
