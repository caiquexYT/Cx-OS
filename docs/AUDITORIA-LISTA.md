# Auditoria da lista mestre (26/12/2026)

Situação de cada item no que o Cx OS instala hoje. "VM" quer dizer testado em máquina virtual; nada foi testado em computador real.

Marcas: **feito** (com onde foi provado), **parte** (o que falta), **a fazer**, **só no PC** (a VM não prova), **premissa** (o pedido parte de algo que não é assim).

## Premissas que não batem

1. **O shell instalado não é o do Caelestia.** O repositório nasceu como cópia dele, mas o que vai para o computador é `shell/cx`, escrito para o Cx OS; nenhum QML ou C++ do Caelestia é instalado (D30). A licença GPL-3.0-only e o crédito em "Sobre" continuam. Por isso A-07, A-24, A-27, M-11, T-02 e parte de A-25 tratam de coisas que não existem no sistema instalado.
2. **Preto aprovado e "sem preto puro" (X-04) convivem.** O fundo escuro é `#0b0c0f` e o papel de parede preto usa tons de 8 a 34; não há preto puro.
3. **Fundo animado contra T-01.** Em 25/12 o dono pediu "manter animado" (D31). A lista pede animações em loop desligadas de fábrica. Precisa de resposta dele; nada foi mudado.
4. **A-02 (Alt+Tab).** O Cx OS já tem seletor próprio com miniaturas, que lista também as janelas minimizadas.
5. **NVIDIA (A-10, A-11, A-12).** O Cx OS usa o driver livre (nouveau); o driver da NVIDIA não é instalado (D19). Esses três só fazem sentido depois do D-10.

## Arrumar

| ID | P | Situação | Nota |
|---|---|---|---|
| A-01 foco | P0 | parte | Foco só muda com clique (`follow_mouse = 2`); falta o teste com 20 avisos e um monitor entrando |
| A-02 Alt+Tab | P0 | parte | Feito e testado na VM (D25); falta a rodada com 10 apps de tipos diferentes |
| A-03 monitor sai e volta | P0 | a fazer | O Hyprland move as janelas; o retorno ao monitor certo não foi testado. Dá para testar na VM |
| A-04 dock e suspensão | P0 | só no PC | Precisa de dock Thunderbolt |
| A-05 tela cheia e diálogo | P0 | a fazer | Sem teste; dá para testar na VM |
| A-06 lembrar posição | P1 | a fazer | Hoje toda janela abre no centro |
| A-07 scroll no indicador | P1 | premissa | Não há esse indicador no Cx OS |
| A-08 bandeja | P0 | parte | Apps StatusNotifierItem aparecem; falta o auxiliar para Wine (XEmbed) e o teste depois de reiniciar o shell |
| A-09 Electron no Wayland | P1 | a fazer | Falta `ELECTRON_OZONE_PLATFORM_HINT=auto` |
| A-10 NVIDIA híbrida | P0 | só no PC | Depende de D-10 |
| A-11 NVIDIA hibernação | P1 | só no PC | Depende de D-10 e M-04 |
| A-12 NVIDIA CPU | P1 | só no PC | Depende de D-10 |
| A-13 impressora HP | P1 | só no PC | HPLIP não vem instalado |
| A-14 CUPS | P0 | parte | Ligado de fábrica e imprime na VM; falta imprimir depois de reiniciar e de atualizar. A primeira impressão falha às vezes (em investigação) |
| A-15 arrasto no touchpad | P1 | só no PC | |
| A-16 Wi-Fi MediaTek/Realtek | P0 | parte | Firmware incluído; sem kernel reserva; chips só no PC |
| A-17 boot quebrado pelo Windows | P0 | a fazer | Falta a ferramenta de reparo (D-04). Com Secure Boot desligado o erro SBAT não ocorre (inferência) |
| A-18 Fast Startup | P0 | a fazer | O instalador não avisa nem trava; hoje só o guia pede para desligar |
| A-19 BitLocker | P0 | parte | O instalador mostra a partição como BitLocker e não mexe; falta o aviso da chave de 48 dígitos e o teste em VM com TPM |
| A-20 config do Hyprland | P0 | parte | Versão presa pelo pacote; a config vai no pacote e a da pessoa fica separada; falta relatório de migração |
| A-21 plugins | P1 | feito | Só o hyprbars, com versão presa, patch e teste da VM a cada mudança |
| A-22 voltar atualização | P0 | feito | Cópia antes de cada mudança e volta pelo menu de boot, testado na VM (D33, D43) |
| A-23 kernel reserva | P1 | a fazer | Só o kernel `linux`; o `linux-lts` aumenta o instalador (limite de 2 GB do GitHub) |
| A-24 nome do CLI | P1 | feito | O comando instalado é `cxos`; o CLI do Caelestia não entra |
| A-25 avisos de bateria | P1 | premissa | Não há texto exagerado; também não há aviso de bateria baixa: falta criar um calmo |
| A-26 firmware AMD | P1 | a fazer | Não há canal de teste (M-15) |
| A-27 timers do dashboard | P2 | premissa | Não há dashboard |

## Melhorar

| ID | P | Situação | Nota |
|---|---|---|---|
| M-01 boot | P0 | parte | Medido na VM (cerca de 9 s); falta enxugar e comparar |
| M-02 repouso | P0 | parte | 0,0 a 0,4% de um núcleo parado, 3 h (D30); falta a lista do que acorda sozinho |
| M-03 energia | P1 | feito | power-profiles-daemon, perfis nos Ajustes e nas configurações rápidas |
| M-04 hibernar sozinho | P1 | a fazer | |
| M-05 zram | P1 | parte | Ligado (metade da memória, zstd); falta medir com 10 abas |
| M-06 limite de carga | P1 | a fazer | |
| M-07 gestos | P1 | a fazer | Nenhum gesto configurado |
| M-08 impressão e scanner | P1 | parte | Impressão e ipp-usb; não há app de scanner |
| M-09 compartilhar tela | P1 | parte | Portal do Hyprland instalado; nenhum app testado |
| M-10 Ajustes com tudo | P0 | parte | Tokens, presets, desfazer, exportar e voltar ao padrão da aparência; falta restaurar por seção |
| M-11 base do Nexus | P1 | feito | Os Ajustes foram escritos do zero (D27, D29) |
| M-12 acessibilidade | P1 | parte | Orca, contraste AA conferido no build, texto até 150%; falta 200% e teste do Orca |
| M-13 guia para quem vem do Windows | P1 | parte | Há guia curto; faltam as 30 tarefas e a matriz pública |
| M-14 causas de consumo | P2 | a fazer | |
| M-15 canal beta e estável | P1 | a fazer | |
| M-16 notas simples | P2 | parte | CHANGELOG em linguagem simples |
| M-17 relatório de problema | P1 | a fazer | |

## Modificar

| ID | P | Situação | Nota |
|---|---|---|---|
| X-01 nome | P0 | feito | No instalado, "Caelestia" só no crédito em Sobre. Código antigo não instalado continua no repositório |
| X-02 barra embaixo, centralizada | P0 | feito | Com opção à esquerda |
| X-03 botões da janela | P0 | parte | À direita e sem cor; falta o fechar vermelho no hover (o hyprbars não tem isso) |
| X-04 preto e grafite | P0 | feito | Sem preto puro, um acento, contraste AA no build; sem cor do papel de parede |
| X-05 Órbita | P1 | feito | SVG preto, branco e pequeno; legibilidade a 16 px não revisada por outra pessoa |
| X-06 saída de áudio | P1 | feito | Nas configurações rápidas |
| X-07 papéis de parede | P1 | parte | 3 próprios; o pedido é 6 a 8 |
| X-08 animações | P1 | feito | 150 a 240 ms, sem quique, com reduzir movimento |
| X-09 Lua e versão presa | P1 | feito | |
| X-10 busca do menu | P1 | parte | Apps, arquivos, ajustes e contas; falta abrir ao digitar na área de trabalho |
| X-11 blocos reordenáveis | P2 | feito | |
| X-12 login e bloqueio | P1 | parte | Mesmo estilo; o desfoque é calculado na hora, não pré-pronto |
| X-13 Google Agenda | P1 | feito | Não existe no sistema |

## Tirar

| ID | P | Situação | Nota |
|---|---|---|---|
| T-01 efeitos caros | P0 | parte | Blur desligado; sombras ligadas e fundo animado de fábrica (ver premissa 3) |
| T-02 análise de áudio | P0 | feito | Não existe no instalado |
| T-03 dependências sem uso | P1 | parte | Lista em DEPENDENCIAS.md precisa ser refeita com o que o pacote usa hoje |
| T-04 assistente de IA | P1 | feito | Não há |
| T-05 letras e mascote | P2 | feito | Não há |
| T-06 ativos da Apple e Microsoft | P0 | feito | Inter, Material Symbols, Papirus e arte própria (LICENCAS.md) |
| T-07 bateria | P1 | premissa | Ver A-25 |
| T-08 USB acordando | P1 | só no PC | |

## Adicionar

| ID | P | Situação | Nota |
|---|---|---|---|
| D-01 assistente ao lado do Windows | P0 | parte | Mostra o plano e exige o nome do disco; falta Fast Startup e BitLocker (A-18, A-19) |
| D-02 relatório de hardware | P0 | parte | CPU, memória, vídeo, Wi-Fi, Bluetooth, som, disco, UEFI e Secure Boot; testado em uma VM |
| D-03 reiniciar no Windows | P0 | a fazer | |
| D-04 reparo de boot | P0 | a fazer | |
| D-05 kernel reserva e cópias | P1 | parte | Cópias feitas; kernel reserva não (A-23) |
| D-06 importar do Windows | P1 | a fazer | Ler NTFS funciona (testado) |
| D-07 digital | P1 | a fazer | |
| D-08 rosto | P2 | a fazer | |
| D-09 fwupd | P1 | a fazer | |
| D-10 NVIDIA guiado | P1 | a fazer | |
| D-11 hibernar na bateria baixa | P1 | a fazer | M-04 |
| D-12 limite de carga | P1 | a fazer | M-06 |
| D-13 não suspender | P1 | a fazer | |
| D-14 atalho de energia | P1 | a fazer | |
| D-15 foco | P1 | parte | A-01 |
| D-16 posição por app | P1 | a fazer | A-06 |
| D-17 janelas com monitor | P1 | a fazer | A-03 |
| D-18 telefone | P2 | a fazer | |
| D-19 áudio e área de transferência | P1 | feito | Configurações rápidas e Super+V |
| D-20 OneDrive | P1 | a fazer | O cliente não está nos repositórios oficiais (VERIFICAR) |
| D-21 Google Drive | P1 | a fazer | |
| D-22 programas do Windows | P1 | parte | Explica e oferece o Bottles; nenhum programa testado |
| D-23 jogos com anti-cheat | P1 | a fazer | Números da lista: VERIFICAR na fonte |
| D-24 matriz de comunicação | P1 | a fazer | |
| D-25 Office | P1 | parte | Aviso no guia; sem exemplos |
| D-26 HDR | P2 | a fazer | |
| D-27 scanner | P1 | a fazer | M-08 |
| D-28 Orca | P1 | a fazer | |
| D-29 OCR | P2 | parte | Há leitura de texto da tela (Super+Shift+T) |
| D-30 pesquisa de hardware | P1 | a fazer | Precisa de um servidor: decisão do dono |
| D-31 privacidade LGPD | P1 | parte | PRIVACY.md; revisão de advogado é do dono |
| D-32 licenças | P1 | parte | LICENCAS.md; refazer com tudo o que é instalado |
| D-33 suporte e versões | P1 | a fazer | |
| D-34 pacote de registros | P2 | a fazer | |

## Mudar

| ID | P | Situação | Nota |
|---|---|---|---|
| S-01 ícones | - | feito | Material Symbols no sistema, Papirus nos apps |
| S-02 fonte | - | parte | Inter em tudo; escala de texto vai até 150% |
| S-03 pavucontrol | - | feito | Não é instalado |
| S-04 minimizar | - | parte | Área especial, testado com app nativo; falta com Electron |
| S-05 nome antigo | - | parte | Fora da interface; o CI já barra. VERIFICAR documentos |
| S-06 cursor, sons, papéis | - | feito | Cursor Adwaita, sem sons, papéis próprios |
| S-07 Google Drive | - | a fazer | D-21 |
| S-08 bateria | - | premissa | Ver A-25 |

## Ordem proposta (P0 primeiro)

1. Testáveis na VM e sem decisão pendente: A-01, A-03, A-05, A-08, A-14, A-18, A-19, D-03, D-04, M-10.
2. Depois: A-09, M-07, D-13, D-14, A-25, D-09, M-08 (P1 pequenos).
3. Precisam do dono: T-01 (fundo animado e sombras), A-23 (tamanho do instalador), D-30 (servidor).
4. Só no computador real: A-04, A-10, A-13, A-15, A-16, T-08.

O texto recebido parece cortado no fim (termina num item vazio em "Não fazer").
