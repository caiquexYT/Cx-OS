#!/usr/bin/env bash
# Guarda o preparo (pacote, índice, assinatura e notas) no ramo cx-os-preparo, sem apagar o histórico.
# Nenhum computador lê esse ramo: publicar é o cx-os-repo, com o sim do dono. Uso: guardar-preparo.sh PASTA
set -euo pipefail
O=$(realpath "${1:?pasta com o preparo}")
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
D=$(mktemp -d)/preparo
if git ls-remote --exit-code origin refs/heads/cx-os-preparo >/dev/null; then
  git fetch -q --depth=1 origin cx-os-preparo
  git worktree add -q "$D" FETCH_HEAD
  git -C "$D" rm -rqf --ignore-unmatch . # fica só a versão de agora; as de antes continuam no histórico
else
  git worktree add -q --detach "$D"
  git -C "$D" checkout -q --orphan cx-os-preparo
  git -C "$D" rm -rqf .
fi
cp "$O"/*.pkg.tar.zst "$O"/notas.txt "$O"/versao "$O"/SHA256SUMS "$D"/
for f in "$O"/*.sig "$O"/cxos.db "$O"/cxos.files; do [ ! -f "$f" ] || cp "$f" "$D"/; done
cat >"$D/LEIA.md" <<TXT
# Atualização preparada do Cx OS $(cat "$O/versao")

Feita do commit ${GITHUB_SHA:-?}, depois de todos os testes passarem. **Nada foi publicado.**
$([ -f "$O"/cxos.db ] && echo "Já está assinada." || echo "**Falta assinar**: siga docs/ASSINATURA.md e envie o arquivo .sig para esta pasta.")

Para publicar (só o dono): revisar \`notas.txt\` (linha "Revisado por:"), depois Actions > cx-os-repo > Run workflow > PUBLICAR.
TXT
git -C "$D" add -A
git -C "$D" commit -qm "Preparo $(cat "$O/versao") (de ${GITHUB_SHA:-?})"
git -C "$D" push -q origin HEAD:refs/heads/cx-os-preparo
echo "guardado em cx-os-preparo"
