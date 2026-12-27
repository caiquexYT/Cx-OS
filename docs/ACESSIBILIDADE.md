# Acessibilidade: o que foi verificado (27/12/2026, máquina virtual)

**Nenhuma pessoa que usa leitor de tela testou o Cx OS.** O teste gravou o som que sai do computador, mas ninguém ouviu o que foi falado.

## Leitor de tela (Orca, Super + Alt + S)
**Funciona na máquina virtual:**
- Ao ligar, o Orca emite fala: silêncio antes de ligar, som depois (cerca de 5 s em 20 s gravados).
- Ele recebe nomes de controles (AT-SPI, o que o Orca lê):

| Programa | Elementos | Com nome | Exemplos |
|---|---|---|---|
| Barra e menu do Cx OS | 26 | 20 | "Menu Cx", "Arquivos", "Firefox", "Configurações rápidas", "Som" |
| Editor de texto (GTK 4) | 82 | 9 | "Abrir", "Nova aba", "Menu principal", o nome do arquivo |
| Programa Qt de teste | 5 | 2 | o texto e o botão |

**Não funciona ou não foi verificado:**
- Parte dos elementos não tem nome e pode ser lida como "botão" ou não ser lida.
- Se as frases faladas estão certas e compreensíveis em português: não conferido.
- Apps Electron não foram conferidos pela árvore de acessibilidade. Para eles, e para PDFs digitalizados, há Super + Alt + O, que lê a janela por reconhecimento de imagem (conferido na máquina virtual; pode errar).
- Navegar pelo sistema inteiro só com o Orca: não testado.

## Teclado
- Ajustes: Tab chega na busca e na lista de seções; setas trocam de seção; chaves, deslizantes, cores e fundos recebem foco visível.
- Barra: Super + T e Super + B. Atalhos do sistema: [ATALHOS.md](ATALHOS.md).
- Falta conferir cada tela dos Ajustes e o menu só com o teclado.

## Ver
- Contraste AA: conferido a cada montagem do Cx OS (`design/gerar.py --checar`), nas cores do tema.
- Tamanho do texto dos apps: até 200% (Ajustes > Acessibilidade). Para aumentar também a barra e o menu, use Ajustes > Tela (até 200%, conferido em 1080p, 1440p e 4K).
- Alto contraste, sem animações, cursor maior e avisos por mais tempo: Ajustes > Acessibilidade.
