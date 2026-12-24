# Cx OS: resumo da F0 (24/12/2026)

**Situação:** investigação entregue, critério da fase não cumprido. Falta medir a linha de base, e a F1 não começa sem isso ou sem sua decisão de adiar.

**Entregas:** `DECISIONS.md` (22 decisões com alternativas e confiança), `LICENCAS.md`, `DEPENDENCIAS.md`, `medir-linha-de-base.sh` (testado aqui só com processos de teste) e o fluxo do Actions em `ci/` (nunca executado) e `IDEIAS-FUTURAS.md`.

## O que mudou em relação ao seu pedido

1. O Hyprland 0.57.2 só aceita configuração em Lua; o hyprlang já saiu.
2. O Hyprland não minimiza e não desenha barra de título.
3. A barra do shell é vertical e não muda de lugar; a de baixo será código novo.
4. O shell consulta a localização pelo IP ao iniciar.
5. Há imagens sem licença no projeto de origem. O main atual também traz uma biblioteca de cores sem licença, que o release escolhido não usa.
6. O perfil releng traz SSH ligado e root sem senha.

## Riscos abertos

- Nada foi executado num Arch: shell com Quickshell 0.3.2, barras de título e encaixe por arrasto são os pontos mais incertos.
- Versão fixa do Hyprland exige manter um compositor compilado por nós.
- O fork vai se afastar do original (24 mil linhas de C++ e 40 mil de QML para manter).
- Gente saindo do Windows depende de minimizar, encaixar e Alt+Tab, que são código nosso.

## Decisões com você

1. **Repositório.** Decidido: este, público, numa branch nova. A tentativa anterior (PR #1) fica como está.
2. **Atualizações (D4).** Recomendo o repositório Cx com Hyprland fixado.
3. **CLI (D16).** Trocar o CLI original por um comando `cxos` pequeno.
4. **Depois:** hardware de referência, hospedagem do repositório e canal de suporte, revisão jurídica.
