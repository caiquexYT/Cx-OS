# Cx OS: fim da F0 e da F1 (24/12/2026)

## Situação

- **F0 (investigação): critério cumprido em VM.** Linha de base medida (RAM, CPU, boot, menu, ISO), do shell original e do KDE Plasma.
- **F1 (fork e renomeação): critério cumprido em VM.** O shell do Cx OS sobe sem o nome antigo na interface, salvo o crédito em "Sobre". Sete telas capturadas em `capturas/f1/`.
- Nada foi testado em computador real.

## Entregas

`ANALISE.md`, `DECISIONS.md`, `LICENCAS.md`, `DEPENDENCIAS.md`, `IDEIAS-FUTURAS.md`. No repositório, branch `cx-os`: o shell em `shell/` com o histórico original, `ferramentas/renomear-shell.py`, o fluxo que mede e captura as telas em `ci/`.

## O número que pede atenção

| Ambiente: VM sem GPU | RAM usada | Menu (segunda abertura) |
|---|---|---|
| Hyprland + shell original | 1386 MiB | 999 ms |
| KDE Plasma | 999 MiB | 405 ms |

## O que ainda falta na F1

- A interface está em inglês (tradução é da F4).
- `cxos` cobre shell e papel de parede; o alternador claro/escuro só volta com a paleta fixa (F4).
- O histórico do git mantém as imagens originais sem licença declarada; os arquivos atuais não as têm.

## Riscos abertos

Peso do shell; BitLocker e Secure Boot na instalação ao lado do Windows; manutenção contínua; atualizações sem terminal dependem de alguém publicar o aviso (D23).

## Decisões

1. **Base: Hyprland** (decisão sua, 24/12/2026).
2. **D4 e D16:** adotei as recomendações; dá para mudar.
3. **Depois:** cópia do sistema antes de atualizar (Btrfs), teste em computador real por pendrive (F5), hospedagem, suporte e advogado antes de distribuir.

## Próximo

Escrever a interface nova, leve, sobre os serviços do fork (D24): uma barra mínima própria usou 826 MiB, contra 1325 do shell atual e 999 do KDE Plasma. Ela quase não tem funções; a meta é o produto completo abaixo de 999.
