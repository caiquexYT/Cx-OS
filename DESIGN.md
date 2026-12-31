# Cx OS: design

Base: a especificação de design que o dono mandou em 25/12/2026. Este arquivo registra as decisões, o que já existe e o que falta. Estrutura de uso como no Windows 11; linguagem visual pelos princípios da Apple (hierarquia, raios concêntricos, superfícies neutras, um acento, movimento discreto); leve por padrão.

Versões conferidas no registro de montagem de 25/12: Hyprland 0.57.2, Quickshell 0.3.2, Qt 6.12.1, xdg-desktop-portal 1.22.2, xdg-desktop-portal-gtk 1.15.3, xdg-desktop-portal-hyprland 1.5.0, Inter 4.1, Material Symbols 2.874, Papirus 20260801.

## Exceções decididas

- **Fundo animado.** A especificação proíbe degradê de fundo e animação em laço. O dono decidiu manter as ondas animadas. Ficam as pausas automáticas e a chave para desligar (aprovado pelo dono e no sistema em 25/12).
- **Dia em maiúsculas.** O item de dia e hora segue a foto de referência do dono. Muda se ele pedir.

## Princípios, em ordem

Clareza; leveza (efeito não custa CPU, GPU ou memória em repouso); conteúdo primeiro; familiaridade com o Windows; calma; controle (tudo ajustável no Nexus, padrão restaurável); acessibilidade. Se bonito e leve brigarem, ganha o leve e o usuário decide no Nexus.

## Decisões com padrão (até o dono responder)

| Decisão | Padrão |
|---|---|
| Títulos | tipografia neutra (Open Sans) |
| Vidro | opção, desligado |
| Acento | fixo, com opção de tirar do papel de parede |
| Tema no primeiro uso | automático (claro de dia, escuro à noite) |

## Onde o sistema está (25/12)

| Item | Estado |
|---|---|
| Barra inferior, centralizada ou à esquerda; indicador de app aberto | feito |
| Barra de 48 px, ícones de 24 px | feito |
| Botão direito na barra: janelas, fechar, fixar, nova janela | feito |
| Miniaturas ao passar o mouse | feito |
| Bluetooth e idioma na bandeja | feito |
| Menu Cx com busca, fixados, recentes, todos os apps, rodapé | feito; a busca acha apps, arquivos, ajustes e faz contas |
| Configurações rápidas (Super+A) e central com calendário (Super+N) | feito |
| Avisos embaixo, perto da barra, com botões de ação | feito |
| Barra de título com minimizar, maximizar, fechar | feito (36 px); fechar vermelho no hover exige emendar o hyprbars |
| Encaixe em bordas e cantos | feito; falta a prévia em contorno |
| Layouts ao passar no maximizar, grupos de encaixe | falta; o hyprbars não traz menu no hover |
| Alt+Tab e visão de tarefas | feito |
| Minimizar | área especial do Hyprland; a animação até o botão não existe no Hyprland (NÃO VERIFICADO) |
| Janelas flutuantes, sem wobble | feito |
| Configurações: menu lateral, busca, cartões | feito (25 seções); a busca acha seções, não cada ajuste |
| Atalhos do Windows | feito, com a lista do que não tem equivalente em docs/ATALHOS.md; teste um a um na VM |
| Sessão ao vivo com faixa no topo | feito |
| Boas-vindas maximizada, uma pergunta por tela | feito |
| Login e bloqueio com fundo desfocado | feito (sem placa de vídeo, sem desfoque) |
| Instalador com confirmação antes de mexer no disco | feito |
| Tokens de tema em JSON e gerador | feito |
| Materiais: sólido (padrão), tingido, vidro | feito |
| Densidade, raio, intensidade de movimento, presets, exportar tema, restaurar padrão | feito |
| Economia automática (bateria baixa, pouca memória) | feito; NÃO TESTADO em bateria de verdade |
| Portal com claro/escuro, acento e contraste | claro/escuro e contraste conferidos na VM; o portal não informa o acento |
| Emoji como ícone, logotipos ou fontes de Apple/Microsoft | não há |

## Não dá para fazer daqui

Precisam de pessoas ou de computador de verdade, então ficam marcados como **não feitos**: teste de usabilidade com 5 usuários de Windows e 2 de fora; teste com quem usa leitor de tela; temperatura, bateria e uso de GPU; linha de base de 60 minutos numa máquina física de 4 GB (em VM medimos só memória e processador).

## Ordem do trabalho

1. **Base:** tokens em JSON e gerador; checagem de contraste AA; sólido por padrão; raios 8/12/16 e grade de 4 px; barra de 48 px; tema automático; movimento 120/200/240 ms sem quique, com nível nenhum, reduzido ou normal.
2. **Como no Windows:** menu de contexto e miniaturas na barra; configurações rápidas; central de notificações; avisos embaixo; Super+V e Super+Shift+S.
3. **Nexus:** presets (Padrão, Leve, Acessível), restaurar, desfazer, exportar e importar, custo de cada opção, densidade, raio, material, economia automática, busca por ajuste.
4. **Telas especiais:** faixa da sessão ao vivo, boas-vindas em tela cheia, bloqueio e login com desfoque, GRUB sóbrio.
5. **Entrega:** catálogo visual, guia de componentes, mapa de telas, portal conferido.

## Mapa de telas

Ligar (GRUB) > entrada > área de trabalho (papel de parede, barra, dia e hora) > Menu Cx, configurações rápidas, central de notificações, Alt+Tab, visão de tarefas, bloqueio. Primeira entrada: boas-vindas. Pendrive: sessão ao vivo > instalador (idioma, teclado, partições, usuário, resumo, confirmação, fim). Ajustes: 25 seções.

## Fontes e ícones

Desde 31/12, por escolha do dono (visual "A", Fluent): Open Sans (OFL-1.1) para a interface; Noto Sans Mono para código (OFL-1.1); ícones do sistema do Fluent UI System Icons (MIT, da Microsoft, só os desenhos, com o aviso de licença), com Material Symbols (Apache-2.0) como opção em Super+C; cores e cantos neutros do Fluent; Papirus (GPL-3.0) para ícones de apps. O monograma Cx é próprio e nenhuma marca da Apple ou da Microsoft é usada. Conferir os arquivos de licença de cada pacote na auditoria final.
