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
- O `os-release` do Cx OS foi criado depois das capturas; a tela "Sobre" delas ainda mostra "Arch Linux".
- O histórico do git mantém as imagens originais sem licença declarada; os arquivos atuais não as têm.

## Riscos abertos

Peso do shell; BitLocker e Secure Boot na instalação ao lado do Windows; manutenção contínua; atualizações sem terminal dependem de alguém publicar o aviso (D23).

## Decisões com você

1. **Base.** Manter Hyprland ou trocar para o Plasma. Sigo com Hyprland até você dizer. Trocar é mais barato antes da F3.
2. **D4 e D16:** adotei as recomendações; dá para mudar.
3. **Depois:** cópia do sistema antes de atualizar (Btrfs), teste em computador real por pendrive (F5), hospedagem, suporte e advogado antes de distribuir.

## Próximo

F2: tirar clima, letras, visualizador, gravação e VPNs, medindo o ganho de cada um, e descobrir o que ocupa a memória do shell.
