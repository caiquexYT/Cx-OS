#!/bin/sh
# Tela de entrada: o ajudante grava só valores conhecidos, a foto vai junto e "padrao" apaga tudo.
set -eu
aqui=$(cd "$(dirname "$0")" && pwd); d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
entrada() { CXOS_RAIZ=$d sh "$aqui/../distro/raiz/usr/lib/cxos/entrada" "$@"; }
f=$d/var/lib/cxos
printf 'foto' | entrada data=1 h12=0 relogio=grande fundo=foto 'cor=#102030' "mensagem=Devolva para Ana
obrigado"
[ "$(cat "$f/entrada")" = "$(printf 'data=1\nh12=0\nrelogio=grande\nfundo=foto\ncor=#102030\nmensagem=Devolva para Ana obrigado')" ] && [ "$(cat "$f/entrada-fundo")" = foto ] && [ "$(stat -c %a "$f/entrada")" = 644 ] || { echo "FALHOU entrada: gravar"; cat "$f/entrada"; exit 1; }
if entrada data=1 'cor=red; rm -rf /' </dev/null 2>/dev/null; then echo "FALHOU entrada: aceitou valor estranho"; exit 1; fi
grep -q '^relogio=grande$' "$f/entrada" || { echo "FALHOU entrada: valor recusado mudou o arquivo"; exit 1; }
entrada fundo=foto </dev/null
[ "$(cat "$f/entrada")" = fundo=ondas ] && [ ! -e "$f/entrada-fundo" ] || { echo "FALHOU entrada: foto vazia"; exit 1; }
entrada padrao
[ ! -e "$f/entrada" ] && [ "$(ls "$f")" = "" ] || { echo "FALHOU entrada: voltar ao padrão"; ls "$f"; exit 1; }
echo "PASSOU tela de entrada: só valores conhecidos, foto junto, padrão apaga"
