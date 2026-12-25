# Cx OS: design

Base: a especificação de design que o dono mandou em 25/12/2026. Este arquivo registra as decisões, o que já existe e o que falta. Estrutura de uso como no Windows 11; linguagem visual pelos princípios da Apple (hierarquia, raios concêntricos, superfícies neutras, um acento, movimento discreto); leve por padrão.

Versões conferidas no registro de montagem de 25/12: Hyprland 0.57.2, Quickshell 0.3.2, Qt 6.12.1, xdg-desktop-portal 1.22.2, xdg-desktop-portal-gtk 1.15.3, xdg-desktop-portal-hyprland 1.5.0, Inter 4.1, Material Symbols 2.874, Papirus 20260801.

## Exceções decididas

- **Fundo animado.** A especificação proíbe degradê de fundo e animação em laço. O dono decidiu manter as ondas animadas. Ficam as pausas automáticas e a chave para desligar (hoje na cópia de teste `cx-os-fundo`, ainda não no sistema).
- **Dia em maiúsculas.** O item de dia e hora segue a foto de referência do dono. Muda se ele pedir.

## Princípios, em ordem

Clareza; leveza (efeito não custa CPU, GPU ou memória em repouso); conteúdo primeiro; familiaridade com o Windows; calma; controle (tudo ajustável no Nexus, padrão restaurável); acessibilidade. Se bonito e leve brigarem, ganha o leve e o usuário decide no Nexus.

## Decisões com padrão (até o dono responder)

| Decisão | Padrão |
|---|---|
| Títulos | tipografia neutra (Inter) |
| Vidro | opção, desligado |
| Acento | fixo, com opção de tirar do papel de parede |
| Tema no primeiro uso | automático (claro de dia, escuro à noite) |

## Onde o sistema está (25/12)

| Item | Estado |
|---|---|
| Barra inferior, centralizada ou à esquerda; indicador de app aberto | feito |
| Barra de 48 px, ícones de 24 px | falta (hoje 52 e 30) |
| Botão direito na barra: janelas, fechar, fixar, nova janela | falta (hoje só fixa) |
| Miniaturas ao passar o mouse | falta |
| Bluetooth e idioma na bandeja | falta |
| Menu Cx com busca, fixados, recentes, todos os apps, rodapé | feito; busca ainda não acha arquivos, ajustes nem faz contas |
| Configurações rápidas (Super+A) | falta |
| Central de notificações com calendário (Super+N) | falta |
| Avisos | feito no canto superior direito, 6 s; falta embaixo, 5 s, botões de ação |
| Barra de título com minimizar, maximizar, fechar | feito (34 px); fechar vermelho no hover exige emendar o hyprbars |
| Encaixe em bordas e cantos | feito; falta a prévia em contorno |
| Layouts ao passar no maximizar, grupos de encaixe | falta; o hyprbars não traz menu no hover |
| Alt+Tab e visão de tarefas | feito |
| Minimizar | área especial do Hyprland; a animação até o botão não existe no Hyprland (NÃO VERIFICADO) |
| Janelas flutuantes, sem wobble | feito |
| Configurações: menu lateral, busca, cartões | feito (25 seções); a busca acha seções, não cada ajuste |
| Atalhos: Super, E, I, L, D, setas | feito; faltam A, N, V (histórico da área de transferência) e Shift+S (captura) |
| Sessão ao vivo com faixa no topo | falta (hoje uma caixa no meio) |
| Boas-vindas em tela cheia, uma pergunta por tela | falta (hoje uma janela) |
| Login e bloqueio com fundo desfocado | falta o desfoque |
| Instalador com confirmação antes de mexer no disco | feito |
| Tokens de tema em JSON e gerador | falta |
| Materiais: sólido (padrão), tingido, vidro | falta (hoje transparência ligada) |
| Densidade, raio, intensidade de movimento, presets, exportar tema, restaurar padrão | falta |
| Economia automática (bateria baixa, pouca memória) | falta |
| Portal com claro/escuro, acento e contraste | NÃO VERIFICADO (conferir na VM) |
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

Inter (OFL-1.1) para a interface; Noto Sans Mono para código (OFL-1.1); Material Symbols (Apache-2.0) para ícones do sistema, uma única família; Papirus (GPL-3.0) para ícones de apps. O monograma Cx é próprio. Nada de Apple ou Microsoft. Conferir os arquivos de licença de cada pacote na auditoria final.
