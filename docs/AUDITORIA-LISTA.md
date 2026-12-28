# Lista mestre de 28/12: situação item a item

Situação com os quatro estados da lista, mais **FORA DO ESCOPO**. "VM" é máquina virtual: **nada foi testado em computador real**. Itens escritos mas ainda sem rodada que os prove ficam **ABERTO (em teste)**. Roteiros dos testes em computador real: [ROTEIROS-PC.md](ROTEIROS-PC.md).

Os itens "D" seguem a numeração da lista de 28/12, que tirou o antigo D-05 (kernel de reserva e cópia, coberto por A-22 e A-23). Nos registros de código e nos testes anteriores, do D-06 ao D-34 o número é um a mais.

## Premissas que não batem
1. O que é instalado é `shell/cx`, escrito para o Cx OS; nenhum QML ou C++ do Caelestia vai no sistema (D30, D51). Por isso A-07, A-24, A-27, T-04 e X-13 tratam de coisas que não existem.
2. X-04: o fundo escuro é `#0b0c0f` (não é preto puro) e não há cor dinâmica do Material para desligar. Você escolheu manter o grafite (28/12).
3. Fundo animado contra T-01: você decidiu "Manter animado" (27/12). É uma exceção só para as ondas; os outros efeitos do T-01 seguem desligados (D50).
4. A-10 a A-12 dependem do driver da NVIDIA, que o Cx OS só instala quando a pessoa pede (D-11) e que nunca foi testado numa placa.

## Arrumar
| ID | P | Situação | Evidência e nota |
|---|---|---|---|
| A-01 foco | P0 | FECHADO EM VM | 20 avisos e um monitor, ponteiro sobre a área e janela aberta depois de um clique nela: o foco fica (26/12) |
| A-02 Alt+Tab | P0 | FECHADO EM VM | dez programas de tipos diferentes, o Alt+Tab passa por todos (26/12) |
| A-03 monitor sai e volta | P0 | FECHADO EM VM | 20 ciclos, três janelas, nenhuma perdida |
| A-04 dock e suspensão | P0 | PENDENTE DE HARDWARE | roteiro |
| A-05 tela cheia e diálogo | P0 | FECHADO EM VM | editor, Writer e Firefox |
| A-06 lembrar posição | P1 | FECHADO EM VM | o programa reabre no lugar e tamanho (26/12) |
| A-07 scroll no indicador | P1 | FORA DO ESCOPO | não há indicador de áreas na barra (premissa) |
| A-08 bandeja, com Wine | P0 | FECHADO EM VM | ícones de um app GTK, de um Electron e de um programa do Windows aparecem e voltam depois de reiniciar a interface; fechar todas as janelas não derruba a ponte (27/12). Discord, Steam e Dropbox de verdade: no roteiro de PC |
| A-09 Electron no Wayland | P1 | FECHADO EM VM | app Electron nativo |
| A-10 NVIDIA híbrida | P0 | PENDENTE DE HARDWARE | depende de D-11 |
| A-11 NVIDIA e hibernação | P1 | PENDENTE DE HARDWARE | depende de D-11 e M-04 |
| A-12 NVIDIA e processador | P1 | PENDENTE DE HARDWARE | |
| A-13 impressora HP | P1 | PENDENTE DE HARDWARE | |
| A-14 CUPS depois de atualizar | P0 | FECHADO EM VM | imprime em impressora emulada; serviço ligado depois de atualizar e reiniciar |
| A-15 touchpad | P1 | PENDENTE DE HARDWARE | |
| A-16 Wi-Fi MediaTek/Realtek | P0 | PENDENTE DE HARDWARE | |
| A-17 reparo de inicialização | P0 | FECHADO EM VM | arranque quebrado de propósito e reparado, em UEFI e BIOS, Windows intacto |
| A-18 Fast Startup | P0 | FECHADO EM VM | o instalador só abre depois da confirmação |
| A-19 BitLocker | P0 | PENDENTE DE HARDWARE | aviso e confirmação passam com volume BitLocker simulado; BitLocker real com TPM é no PC |
| A-20 versão nova sem perder configuração | P0 | FECHADO EM VM | linha da pessoa mantida, relatório escrito |
| A-21 plugins | P1 | FECHADO EM VM | só o hyprbars, fixado, testado depois de atualizar |
| A-22 atualização quebrada | P0 | FECHADO EM VM | volta pelo menu de boot |
| A-23 kernel reserva | P1 | FECHADO EM VM | kernel trocado pela versão anterior do Arch; o menu ligou o de antes (D57) |
| A-24 nome do CLI | P1 | FECHADO EM VM | comando `cxos`; nenhum "caelestia" instalado |
| A-25 avisos de bateria | P1 | PENDENTE DE HARDWARE | textos calmos em 15% e 7%; a VM não tem bateria |
| A-26 canal de firmware AMD | P1 | FORA DO ESCOPO | um canal só, por decisão sua (27/12, D56) |
| A-27 timers com painel fechado | P2 | FECHADO EM VM | não há painel; a medição de 60 min mostra só timers do sistema |

## Melhorar
| ID | P | Situação | Evidência e nota |
|---|---|---|---|
| M-01 tempo para ligar | P0 | FECHADO EM VM | 5,2 a 5,7 s (kernel + sistema) em quatro rodadas de 27/12, antes 5,4 s; a variação é da VM; nada relevante a cortar |
| M-02 repouso 60 min | P0 | FECHADO EM VM | processador 0,23 a 0,25% (2 núcleos virtuais), sem analisador de áudio; 3 timers do sistema; o fundo animado não roda na VM (sem placa de vídeo) |
| M-03 perfis de energia | P1 | PENDENTE DE HARDWARE | power-profiles-daemon; consumo só se mede no PC |
| M-04 hibernar com bateria baixa | P1 | PENDENTE DE HARDWARE | chave em Ajustes > Energia, desligada de fábrica; na VM hiberna, desliga e volta com a mesma sessão (27/12, D59); drenagem de bateria é no notebook |
| M-05 memória comprimida | P1 | FECHADO EM VM | zram ativo com 10 abas, sem pressão de memória |
| M-06 limite de carga | P1 | PENDENTE DE HARDWARE | ajuste escrito |
| M-07 gestos | P1 | PENDENTE DE HARDWARE | 3 e 4 dedos configuráveis |
| M-08 impressão e scanner | P1 | PENDENTE DE HARDWARE | |
| M-09 compartilhar tela | P1 | PENDENTE DE HARDWARE | precisa de contas reais |
| M-10 restaurar por seção | P0 | FECHADO EM VM | oito partes mudam, restauram e desfazem sem reabrir |
| M-11 base do Nexus | P1 | FECHADO EM VM | reescrito (D27, D29, D51) |
| M-12 acessibilidade | P1 | FECHADO EM VM | toda a interface pelo teclado, com o item marcado (221 testes, 27/12); contraste AA; relatório do Orca em [ACESSIBILIDADE.md](ACESSIBILIDADE.md), a voz não foi ouvida |
| M-13 guia para quem vem do Windows | P1 | FECHADO EM VM | [VEIO-DO-WINDOWS.md](VEIO-DO-WINDOWS.md) (33 tarefas) e matriz em [COMPATIBILIDADE.md](COMPATIBILIDADE.md); lista pública de hardware em [HARDWARE.md](../HARDWARE.md) |
| M-14 causas de consumo | P2 | FECHADO EM VM | Ajustes > Desempenho mostra quem gasta o processador e explica; não encerra nada (27/12) |
| M-15 canal beta e estável | P1 | FORA DO ESCOPO | um canal só, sem beta, por decisão sua (27/12) |
| M-16 notas de versão | P2 | ABERTO | CHANGELOG em linguagem simples; falta revisor de fora |
| M-17 relatório de problema | P1 | FECHADO EM VM | arquivo local sem nome nem pasta da pessoa; nada enviado |
| M-18 estados do sistema | P1 | PENDENTE DE HARDWARE | sinais com captura para rede, som, modo avião, atualização, abrindo, bateria e disco (VM, 27/12); a janela de programa travado precisa de vídeo acelerado e o defeito de disco foi simulado |
| M-19 escala 100 a 200% | P1 | FECHADO EM VM | 12 combinações capturadas; falta sua aprovação das capturas |
| M-20 ABNT2 | P1 | PENDENTE DE HARDWARE | padrão no instalador em pt-BR |
| M-21 relógio no dual boot | P1 | FECHADO EM VM | hora local ao lado do Windows |
| M-22 busca em 100 mil arquivos | P1 | FECHADO EM VM | 0,37 s sem cache, 0,07 s com cache |
| M-23 latência depois de 1 h | P1 | PENDENTE DE HARDWARE | |
| M-24 troca de tema em 4K | P1 | PENDENTE DE HARDWARE | |
| M-25 primeiro uso | P1 | ABERTO | tela "O que é normal" escrita; falta revisor de fora |
| M-26 contas, controle parental, fábrica | P1 | FECHADO EM VM | conta nova não é administradora; fábrica restaurada com os arquivos (VM); controle parental fora da 1.0 por decisão sua (27/12) |
| M-27 segurança básica | P1 | FECHADO EM VM | firewall, root sem senha, só o avahi escuta a rede (Lynis e `ss`) |

## Modificar
| ID | P | Situação | Evidência e nota |
|---|---|---|---|
| X-01 nome | P0 | FECHADO EM VM | nome antigo só no crédito e na mudança da pasta |
| X-02 barra embaixo, centralizada | P0 | FECHADO EM VM | centralizada; à esquerda pelos Ajustes (captura) |
| X-03 fechar vermelho | P0 | FECHADO EM VM | só com o ponteiro em cima |
| X-04 preto e grafite | P0 | FECHADO EM VM | AA conferido no build |
| X-05 logotipo | P1 | FECHADO EM VM | legível em 16 px (render) |
| X-06 saída de áudio | P1 | FECHADO EM VM | configurações rápidas |
| X-07 papéis de parede | P1 | FECHADO EM VM | sete próprios, menos de 200 KB ao todo |
| X-08 animações | P1 | FECHADO EM VM | |
| X-09 tudo em Lua | P1 | FECHADO EM VM | |
| X-10 busca e digitar na área de trabalho | P1 | FECHADO EM VM | digitar na área vazia abre a busca; relógio e widgets seguem arrastáveis (26/12) |
| X-11 blocos reordenáveis | P2 | FECHADO EM VM | |
| X-12 login e bloqueio | P1 | FECHADO EM VM | mesmo desenho; fundo desfocado é uma imagem pronta |
| X-13 Google Agenda | P1 | FORA DO ESCOPO | não existe no sistema (premissa) |
| X-14 português claro | P1 | ABERTO | menu de inicialização sem as entradas da placa-mãe (VM); falta revisor de fora |

## Tirar
| ID | P | Situação | Evidência e nota |
|---|---|---|---|
| T-01 efeitos caros | P0 | PENDENTE DE HARDWARE | sombra, transparência e desfoque desligados (VM); ondas animadas por decisão sua (27/12, D50); o gasto de placa de vídeo só se mede em PC real |
| T-02 análise de áudio | P0 | FECHADO EM VM | zero analisadores nos 60 min |
| T-03 dependências | P1 | FECHADO EM VM | [DEPENDENCIAS.md](../DEPENDENCIAS.md) |
| T-04 assistente de IA | P1 | FECHADO EM VM | não há |
| T-05 letras e mascote | P2 | FECHADO EM VM | não há |
| T-06 ativos da Apple e Microsoft | P0 | FECHADO EM VM | zero arquivos no sistema instalado |
| T-07 USB que acorda | P1 | PENDENTE DE HARDWARE | |
| T-08 serviços | P1 | FECHADO EM VM | lista com motivo em DEPENDENCIAS.md |

## Adicionar
| ID | P | Situação | Evidência e nota |
|---|---|---|---|
| D-01 instalar ao lado do Windows | P0 | PENDENTE DE HARDWARE | passa em VM com Windows falso e avisos; Windows 11 real com BitLocker e TPM é no PC |
| D-02 relatório de hardware | P0 | FECHADO EM VM | três VMs (UEFI, BIOS, manual com avisos); diz o nível de suporte de 1 a 4 e, no 4, só segue depois de marcar (VM, 28/12) |
| D-03 reiniciar no Windows | P0 | FECHADO EM VM | UEFI |
| D-04 reparo de inicialização | P0 | FECHADO EM VM | ver A-17 |
| D-05 importar do Windows | P1 | FECHADO EM VM | pastas e redes Wi-Fi exportadas no Windows chegam (VM, 27/12); gravar e ler NTFS; redes de empresa não vêm |
| D-06 senhas e favoritos do navegador | P1 | FECHADO EM VM | favoritos do Windows convertidos e importados no Firefox; senhas em CSV importadas (CSV de teste); a exportação no Windows é manual (27/12) |
| D-07 desinstalar | P1 | FECHADO EM VM | Cx OS removido e o Windows liga; só UEFI |
| D-08 digital | P1 | PENDENTE DE HARDWARE | com o leitor virtual do libfprint: cadastro pelos Ajustes, dedo no `sudo` e na tela de bloqueio (27/12); ao ligar o computador continua a senha (D62); sensor real no seu PC ([roteiro](ROTEIROS-PC.md)) |
| D-09 rosto | P2 | FORA DO ESCOPO | decisão sua (27/12) |
| D-10 fwupd | P1 | PENDENTE DE HARDWARE | botão escrito |
| D-11 driver NVIDIA guiado | P1 | PENDENTE DE HARDWARE | botão em Ajustes > Sistema; pacotes existem; nunca instalado numa placa |
| D-12 não suspender | P1 | FECHADO EM VM | configurações rápidas |
| D-13 atalho de energia | P1 | FECHADO EM VM | Super+Alt+E |
| D-14 regras contra roubo de foco | P1 | FECHADO EM VM | ver A-01 |
| D-15 posição das janelas | P1 | FECHADO EM VM | ver A-06 |
| D-16 janelas e monitor | P1 | FECHADO EM VM | ver A-03 |
| D-17 telefone | P2 | FORA DO ESCOPO | decisão sua (27/12) |
| D-18 OneDrive | P1 | FORA DO ESCOPO | só pelo site, por decisão sua (27/12) |
| D-19 Google Drive | P1 | FORA DO ESCOPO | só pelo site, por decisão sua (27/12) |
| D-20 programas do Windows | P1 | FECHADO EM VM | Notepad++, 7-Zip e WinMerge abrem pelo botão da janela do Cx OS no sistema instalado; documentados em [COMPATIBILIDADE.md](COMPATIBILIDADE.md) (27/12) |
| D-21 jogos | P1 | FECHADO EM VM | [JOGOS.md](JOGOS.md), com data e fonte, publicado no ramo cx-os |
| D-22 matriz de comunicação | P1 | PENDENTE DE HARDWARE | |
| D-23 Office e Adobe | P1 | FECHADO EM VM | [COMPATIBILIDADE.md](COMPATIBILIDADE.md): o que pode mudar em .docx, .xlsx e .pptx (ajuda do LibreOffice; não comparado lado a lado com o Office); fontes substitutas de Arial, Times, Calibri e Cambria conferidas (27/12) |
| D-24 HDR | P2 | PENDENTE DE HARDWARE | |
| D-25 ICP-Brasil | P1 | FECHADO EM VM | [CERTIFICADO-DIGITAL.md](CERTIFICADO-DIGITAL.md): certificado A1 de teste entra num site que o exige e assina PDF (contêiner Arch, 27/12); A3 fora da 1.0; certificado real é no seu PC |
| D-26 banco e PIX | P1 | PENDENTE DE HARDWARE | contas suas |
| D-27 Orca | P1 | FECHADO EM VM | relatório em [ACESSIBILIDADE.md](ACESSIBILIDADE.md): o Orca emite fala e recebe nomes da interface, GTK e Qt; o conteúdo falado não foi conferido (27/12) |
| D-28 OCR para leitor de tela | P2 | FECHADO EM VM | com o leitor ligado, Super+Alt+O lê por imagem um app Electron e um PDF digitalizado; desligado por padrão (27/12) |
| D-29 pesquisa de hardware | P1 | FORA DO ESCOPO | o relatório fica só no computador, por decisão sua (27/12) |
| D-30 privacidade e LGPD | P1 | ABERTO | [PRIVACY.md](../PRIVACY.md) feito; revisão de advogado é sua |
| D-31 licenças | P1 | FECHADO EM VM | [LICENCAS.md](../LICENCAS.md) e [a lista de cada pacote](LICENCAS-PACOTES.txt) |
| D-32 suporte e versões | P1 | FECHADO EM VM | [SUPORTE.md](SUPORTE.md), publicado no ramo cx-os |
| D-33 pacote de registros | P2 | FECHADO EM VM | o relatório com os erros abre para ler antes de mandar; nada é enviado (27/12) |

## Mudar
| ID | P | Situação | Evidência e nota |
|---|---|---|---|
| S-01 ícones | - | FECHADO EM VM | Material Symbols (Apache-2.0); apps com Papirus |
| S-02 fonte | - | FECHADO EM VM | Inter; escala de tela até 200% capturada |
| S-03 pavucontrol | - | FECHADO EM VM | não instalado |
| S-04 minimizar | - | FECHADO EM VM | área especial |
| S-05 nome antigo | - | FECHADO EM VM | nenhuma ocorrência de "CxIA" no código |
| S-06 cursor, sons, papéis | - | FECHADO EM VM | cursor Adwaita, sem sons, papéis próprios |
| S-07 Google Drive | - | FORA DO ESCOPO | ver D-19 |
| S-08 avisos de bateria | - | PENDENTE DE HARDWARE | ver A-25 |

## Critérios da 1.0 (seção 10)
A 1.0 pede todos. **Ela ainda não está pronta:** faltam os testes e as medições em computadores de nível 1, que ainda não foram definidos.

| Critério | Situação | Evidência e o que falta |
|---|---|---|
| Todo P0 fechado, ou pendente com roteiro e máquina definidos | PENDENTE DE HARDWARE | 22 em VM, 6 só em PC, nenhum aberto; há roteiro, falta definir a máquina |
| Alt+Tab, foco, monitores, bandeja e reparo (A-01 a A-08, A-17) | PENDENTE DE HARDWARE | passam em VM; A-04 é no dock; A-07 não existe |
| Instalar ao lado do Windows com BitLocker e Inicialização Rápida (D-01) | PENDENTE DE HARDWARE | passa em VM com Windows falso, hibernado e volume com assinatura de BitLocker, sem TPM |
| Voltar atualização, kernel de reserva e desinstalar (A-22, A-23, D-07) | FECHADO EM VM | |
| Uso parado em nível 1, 60 min (M-02) | PENDENTE DE HARDWARE | só VM; método em [MEDICAO.md](MEDICAO.md) |
| Tempo para ligar em nível 1 (M-01) | PENDENTE DE HARDWARE | só VM; método em [MEDICAO.md](MEDICAO.md) |
| Nenhum ativo da Apple ou da Microsoft (T-06) | FECHADO EM VM | |
| Contraste AA (X-04) | FECHADO EM VM | conferido no build |
| Limitações, compatibilidade, LGPD, licenças e suporte publicados | ABERTO | publicados no ramo cx-os; falta a revisão de advogado (D-30) |
| Lista de hardware com níveis e aviso de nível 4 antes de mexer no disco | FECHADO EM VM | [HARDWARE.md](../HARDWARE.md); 13 casos no teste rápido, níveis 4 e 2 na VM (28/12) |

## Seções 11 a 13
- **Comparação com o Windows 11 e o Caelestia original:** PENDENTE DE HARDWARE. Método em [MEDICAO.md](MEDICAO.md); só dá para medir em computador real.
- **Companheiro de celular, acesso de fora, controle à distância, tablet e página web:** FORA DO ESCOPO da 1.0 (a lista deixa para a v1.x; o telefone também por decisão sua, D-17).
