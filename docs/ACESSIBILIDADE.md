# Acessibilidade: o que foi verificado (26/12/2026, máquina virtual)

**Nenhuma pessoa que usa leitor de tela testou o Cx OS.** A máquina virtual não permite ouvir a fala.

## Leitor de tela (Orca, Super + Alt + S)
Conferida a árvore de acessibilidade, que é o que o Orca lê (AT-SPI):

| Programa | Elementos | Com nome | O que aparece |
|---|---|---|---|
| Barra e menu do Cx OS | 24 | 19 | botões "Menu Cx", "Arquivos", "Firefox", "Configurações rápidas", "Som", "Bateria" |
| Editor de texto (GTK 4) | 82 | 9 | botões "Abrir", "Nova aba", "Menu principal" e o nome do arquivo |

- **Não verificado:** a voz do Orca, a navegação por teclado com o Orca ligado e apps Qt ou Electron.
- **Limitação conhecida:** parte dos elementos não tem nome e pode ser lida como "botão" ou não ser lida.
- **Onde o Orca não alcança:** com o leitor ligado, Super + Alt + O lê o texto da janela em uso por reconhecimento de imagem (apps como Electron e PDFs digitalizados). Pode errar.

## Ver e usar
- Contraste AA: conferido a cada montagem do Cx OS (`design/gerar.py --checar`).
- Tamanho do texto dos apps: até 200% (Ajustes > Acessibilidade). Para aumentar também a barra e o menu, use Ajustes > Tela (até 200%, conferido em 1080p, 1440p e 4K).
- Alto contraste, sem animações, cursor maior e avisos por mais tempo: Ajustes > Acessibilidade.
- Barra pelo teclado: Super + T e Super + B.
