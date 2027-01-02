# Chave de assinatura do Cx OS

Aqui entra a chave **pública** do projeto, no arquivo `cxos.asc`. A chave privada nunca vem para o
repositório. Como criar, guardar, trocar e cancelar a chave, sem terminal: [docs/ASSINATURA.md](../../docs/ASSINATURA.md).

- `cxos.asc`: chave pública (pode ter a antiga e a nova juntas, durante uma troca).
- `revogadas`: impressão digital das chaves que deixaram de valer, uma por linha.

Enquanto `cxos.asc` não existir, nenhum pacote é preparado para publicação, e um computador instalado
não aceita pacotes do Cx OS.
