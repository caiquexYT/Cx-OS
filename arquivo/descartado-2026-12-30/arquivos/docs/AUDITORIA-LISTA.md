# Lista mestre de 29/12 (4ª): situação item a item

Situação com os quatro estados da lista, mais **FORA DO ESCOPO**. "VM" é máquina virtual: **nada foi testado em computador real**. Itens escritos mas ainda sem rodada que os prove ficam **ABERTO (em teste)**. Roteiros dos testes em computador real: [ROTEIROS-PC.md](ROTEIROS-PC.md).

Os números "D" desta lista mudaram em relação à de 28/12 (entraram D-17, D-18, D-29 e D-36; o telefone saiu). Registros antigos usam a numeração anterior.

## Suas escolhas que a lista contradiz (mantidas)
1. Fundo animado ligado de fábrica contra T-01 ("Manter animado", 27/12).
2. OneDrive e Google Drive só pelo site (D-19, D-20, 27/12).
3. Um canal de atualização, sem beta (M-13, 27/12).
4. O relatório de hardware fica no computador, sem envio (D-31, 27/12).
5. As atualizações do Cx OS vêm do seu GitHub, só quando a pessoa pede; o aviso diário é opcional e vem desligado (29/12).

## Premissas que não batem
1. O que é instalado é `shell/cx`, escrito para o Cx OS; nenhum QML ou C++ do Caelestia vai no sistema (D30, D51). Por isso A-07, A-24, A-27, T-04 e X-13 tratam de coisas que não existem.
2. X-04: o fundo escuro é `#0b0c0f` (não é preto puro) e não há cor dinâmica do Material para desligar.
3. N-11 e N-15: o Arch não tem sistema imutável nem partições A/B com os pacotes oficiais (D70, D71).
4. A-10 a A-12 dependem do driver da NVIDIA, que o Cx OS só instala quando a pessoa pede (D-11) e que nunca foi testado numa placa.

## Núcleo
| ID | P | Situação | Evidência e nota |
|---|---|---|---|
| N-01 programa em uso continua rápido | P0 | ABERTO (em teste) | atualização e limpeza de pacotes em prioridade baixa; a VM mede da tecla ao quadro com todos os núcleos ocupados (meta 50 ms, D67) |
| N-02 GPU e NPU | P1 | PENDENTE DE HARDWARE | o vídeo acelerado de Intel e AMD vai instalado (intel-media-driver, Mesa) e só se confere com placa; NPU: FORA DO ESCOPO da 1.0 (D77) |
| N-03 perfis de energia | P1 | PENDENTE DE HARDWARE | perfis em Ajustes > Energia, padrão balanceado; o consumo só se mede em PC |
| N-04 pausar programas minimizados | P0 | ABERTO (em teste) | Ajustes > Desempenho, desligado de fábrica (D69); o que se preserva e o que não, em [GUIA.md](GUIA.md); teste de 30 minutos na ISO (modo gelo) |
| N-05 memória comprimida (zram) | P1 | FECHADO EM VM | zram ativo com 10 abas, sem pressão de memória |
| N-06 monitor de memória com ação | P1 | ABERTO (em teste) | "Fechar" com confirmação nos programas que mais usam memória (D74) |
| N-07 economia automática na bateria | P0 | ABERTO (em teste) | nível escolhido em Ajustes > Energia (20% de fábrica), bateria simulada (D65) |
| N-08 limite de carga de 80% | P1 | PENDENTE DE HARDWARE | ajuste escrito. O aprendizado da rotina não foi feito. |
| N-09 consumo por programa em 7 dias | P1 | ABERTO (em teste) | Ajustes > Desempenho: os cinco que mais usaram o processador, só no computador (D75) |
| N-10 hibernar com bateria baixa | P1 | PENDENTE DE HARDWARE | chave em Ajustes > Energia, desligada de fábrica; na VM hiberna, desliga e volta com a mesma sessão (27/12, D59); drenagem de bateria é no notebook |
| N-11 sistema base somente leitura | P0 | ABERTO (em teste) | premissa verificada: aplicado ao /usr (D70) |
| N-12 criptografia por padrão com chave de recuperação | P0 | ABERTO (em teste) | vem marcada; a chave é mostrada e confirmada antes de concluir (D66) |
| N-13 cópia antes de cada atualização | P1 | FECHADO EM VM | `snap-pac` e volta pelo menu (A-22) |
| N-14 integridade de arquivos e pacotes | P1 | ABERTO (em teste) | Ajustes > Armazenamento > Conferir (D72) |
| N-15 atualização em segundo plano | P0 | ABERTO (em teste) | com o computador em uso, cópia antes e volta testada; diferença para A/B em D71 |
| N-16 correções de segurança separadas | P1 | ABERTO (em teste) | marcadas, avisadas e registradas; aplicadas junto com as outras, porque o Arch não instala só parte (D73) |
| N-17 atualizar por pasta ou rede local | P1 | ABERTO | parado: precisa antes da assinatura dos pacotes do Cx OS, com chave sua (D76) |

## Arrumar
| ID | P | Situação | Evidência e nota |
|---|---|---|---|
| A-01 foco | P0 | FECHADO EM VM | 20 avisos e um monitor, ponteiro sobre a área e janela aberta depois de um clique nela: o foco fica (26/12) |
| A-02 Alt+Tab | P0 | FECHADO EM VM | dez programas de tipos diferentes, o Alt+Tab passa por todos (26/12) |
| A-03 monitor sai e volta | P0 | FECHADO EM VM | 20 ciclos, três janelas, nenhuma perdida |
| A-04 dock e suspensão | P0 | PENDENTE DE HARDWARE | roteiro |
| A-05 tela cheia e diálogo | P0 | FECHADO EM VM | editor, Writer e Firefox |
| A-06 lembrar posição | P1 | FECHADO EM VM | o programa reabre no lugar e tamanho (26/12) |
| A-07 rolar no indicador de áreas | P1 | FORA DO ESCOPO | não há indicador de áreas na barra (premissa) |
| A-08 bandeja, com Wine | P0 | FECHADO EM VM | ícones de um app GTK, de um Electron e de um programa do Windows aparecem e voltam depois de reiniciar a interface; fechar todas as janelas não derruba a ponte (27/12). Discord, Steam e Dropbox de verdade: no roteiro de PC |
| A-09 Electron no Wayland | P1 | FECHADO EM VM | app Electron nativo |
| A-10 NVIDIA híbrida | P0 | PENDENTE DE HARDWARE | depende de D-11 |
| A-11 NVIDIA e hibernação | P1 | PENDENTE DE HARDWARE | depende de D-11 e M-04 |
| A-12 NVIDIA e processador | P1 | PENDENTE DE HARDWARE |  |
| A-13 impressora HP | P1 | PENDENTE DE HARDWARE |  |
| A-14 CUPS depois de atualizar | P0 | FECHADO EM VM | imprime em impressora emulada; serviço ligado depois de atualizar e reiniciar |
| A-15 touchpad | P1 | PENDENTE DE HARDWARE |  |
| A-16 Wi-Fi MediaTek e Realtek | P0 | PENDENTE DE HARDWARE |  |
| A-17 reparo de inicialização | P0 | FECHADO EM VM | arranque quebrado de propósito e reparado, em UEFI e BIOS, Windows intacto |
| A-18 Inicialização Rápida | P0 | FECHADO EM VM | o instalador só abre depois da confirmação |
| A-19 BitLocker | P0 | PENDENTE DE HARDWARE | aviso e confirmação passam com volume BitLocker simulado; BitLocker real com TPM é no PC |
| A-20 versão nova sem perder configuração | P0 | FECHADO EM VM | linha da pessoa mantida, relatório escrito |
| A-21 plugins | P1 | FECHADO EM VM | só o hyprbars, fixado, testado depois de atualizar |
| A-22 atualização quebrada | P0 | FECHADO EM VM | volta pelo menu de boot |
| A-23 kernel reserva | P1 | FECHADO EM VM | kernel trocado pela versão anterior do Arch; o menu ligou o de antes (D57) |
| A-24 nome do comando | P1 | FECHADO EM VM | comando `cxos`; nenhum "caelestia" instalado |
| A-25 avisos de bateria | P1 | PENDENTE DE HARDWARE | textos calmos em 15% e 7%; a VM não tem bateria |
| A-26 canal de firmware AMD | P1 | FORA DO ESCOPO | um canal só, por decisão sua (27/12, D56) |
| A-27 timers com painel fechado | P2 | FECHADO EM VM | não há painel; a medição de 60 min mostra só timers do sistema |

## Melhorar
| ID | P | Situação | Evidência e nota |
|---|---|---|---|
| M-01 tempo para ligar | P0 | FECHADO EM VM | 5,2 a 5,7 s (kernel + sistema) em quatro rodadas de 27/12, antes 5,4 s; a variação é da VM; nada relevante a cortar |
| M-02 repouso 60 min | P0 | FECHADO EM VM | processador 0,23 a 0,25% (2 núcleos virtuais), sem analisador de áudio; 3 timers do sistema; o fundo animado não roda na VM (sem placa de vídeo) |
| M-03 perfis de energia | P1 | PENDENTE DE HARDWARE | power-profiles-daemon; consumo só se mede no PC |
| M-04 suspensão que gasta bateria | P1 | PENDENTE DE HARDWARE | teste de drenagem com dock, no PC |
| M-05 gestos | P1 | PENDENTE DE HARDWARE | 3 e 4 dedos configuráveis |
| M-06 impressão e scanner | P1 | PENDENTE DE HARDWARE |  |
| M-07 compartilhar a tela | P1 | PENDENTE DE HARDWARE | precisa de contas reais |
| M-08 restaurar por seção | P0 | FECHADO EM VM | oito partes mudam, restauram e desfazem sem reabrir |
| M-09 base do Nexus | P1 | FECHADO EM VM | reescrito (D27, D29, D51) |
| M-10 acessibilidade | P1 | FECHADO EM VM | toda a interface pelo teclado, com o item marcado (221 testes, 27/12); contraste AA; relatório do Orca em [ACESSIBILIDADE.md](ACESSIBILIDADE.md), a voz não foi ouvida |
| M-11 guia para quem vem do Windows | P1 | FECHADO EM VM | [VEIO-DO-WINDOWS.md](VEIO-DO-WINDOWS.md) (33 tarefas) e matriz em [COMPATIBILIDADE.md](COMPATIBILIDADE.md); lista pública de hardware em [HARDWARE.md](../HARDWARE.md) |
| M-12 causas de consumo | P2 | FECHADO EM VM | Ajustes > Desempenho mostra quem gasta o processador e explica; não encerra nada (27/12) |
| M-13 canal beta e estável | P1 | FORA DO ESCOPO | um canal só, sem beta, por decisão sua (27/12) |
| M-14 relatório de problema | P1 | FECHADO EM VM | arquivo local sem nome nem pasta da pessoa; nada enviado |
| M-15 estados do sistema | P1 | PENDENTE DE HARDWARE | sinais com captura para rede, som, modo avião, atualização, abrindo, bateria e disco (VM, 27/12); a janela de programa travado precisa de vídeo acelerado e o defeito de disco foi simulado |
| M-16 escala 100 a 200% | P1 | FECHADO EM VM | 12 combinações capturadas; falta sua aprovação das capturas |
| M-17 teclado ABNT2 | P1 | PENDENTE DE HARDWARE | padrão no instalador em pt-BR |
| M-18 relógio no dual boot | P1 | FECHADO EM VM | hora local ao lado do Windows |
| M-19 busca em 100 mil arquivos | P1 | FECHADO EM VM | 0,37 s sem cache, 0,07 s com cache |
| M-20 latência depois de 1 h | P1 | PENDENTE DE HARDWARE |  |
| M-21 troca de tema em 4K | P1 | PENDENTE DE HARDWARE |  |
| M-22 primeiro uso | P1 | ABERTO | tela "O que é normal" escrita; falta revisor de fora |
| M-23 contas e restaurar de fábrica | P1 | FECHADO EM VM | conta nova não é administradora; fábrica restaurada com os arquivos (VM); controle parental fora da 1.0 por decisão sua (27/12) |
| M-24 segurança básica | P1 | FECHADO EM VM | firewall, root sem senha, só o avahi escuta a rede (Lynis e `ss`) |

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
| X-08 animações | P1 | FECHADO EM VM |  |
| X-09 tudo em Lua | P1 | FECHADO EM VM |  |
| X-10 busca e digitar na área de trabalho | P1 | FECHADO EM VM | digitar na área vazia abre a busca; relógio e widgets seguem arrastáveis (26/12) |
| X-11 blocos reordenáveis | P2 | FECHADO EM VM |  |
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
| T-05 nenhum serviço de nuvem de fábrica | P1 | PENDENTE DE HARDWARE | pelo código, o sistema instalado só acessa sozinho o relógio (NTP) e a checagem de rede do Arch; o repositório do Cx OS só quando a pessoa pede (ou liga o aviso). A medição de 24 h é no PC |
| T-06 ativos da Apple e Microsoft | P0 | FECHADO EM VM | zero arquivos no sistema instalado |
| T-07 USB que acorda | P1 | PENDENTE DE HARDWARE |  |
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
| D-10 firmware pelo fwupd | P1 | PENDENTE DE HARDWARE | botão escrito |
| D-11 driver NVIDIA guiado | P1 | PENDENTE DE HARDWARE | botão em Ajustes > Sistema; pacotes existem; nunca instalado numa placa |
| D-12 não suspender | P1 | FECHADO EM VM | configurações rápidas |
| D-13 atalho de energia | P1 | FECHADO EM VM | Super+Alt+E |
| D-14 regras contra roubo de foco | P1 | FECHADO EM VM | ver A-01 |
| D-15 posição das janelas | P1 | FECHADO EM VM | ver A-06 |
| D-16 janelas e monitor | P1 | FECHADO EM VM | ver A-03 |
| D-17 programas essenciais | P1 | ABERTO (em teste) | gravador de voz, calendário, relógio e leitor de QR (Super+Shift+T) entraram; a lista com licenças sai da rodada |
| D-18 galeria de fotos | P1 | ABERTO (em teste) | Shotwell (local, por data, busca pelo nome); reconhecimento de rosto não vem ligado |
| D-19 OneDrive | P1 | FORA DO ESCOPO | só pelo site, por decisão sua (27/12) |
| D-20 Google Drive | P1 | FORA DO ESCOPO | só pelo site, por decisão sua (27/12) |
| D-21 programas do Windows | P1 | FECHADO EM VM | Notepad++, 7-Zip e WinMerge abrem pelo botão da janela do Cx OS no sistema instalado; documentados em [COMPATIBILIDADE.md](COMPATIBILIDADE.md) (27/12) |
| D-22 jogos | P1 | FECHADO EM VM | [JOGOS.md](JOGOS.md), com data e fonte, publicado no ramo cx-os |
| D-23 matriz de comunicação | P1 | PENDENTE DE HARDWARE | só no PC |
| D-24 Office e Adobe | P1 | FECHADO EM VM | [COMPATIBILIDADE.md](COMPATIBILIDADE.md): o que pode mudar em .docx, .xlsx e .pptx (ajuda do LibreOffice; não comparado lado a lado com o Office); fontes substitutas de Arial, Times, Calibri e Cambria conferidas (27/12) |
| D-25 HDR | P2 | PENDENTE DE HARDWARE | só no PC |
| D-26 ICP-Brasil | P1 | FECHADO EM VM | [CERTIFICADO-DIGITAL.md](CERTIFICADO-DIGITAL.md): certificado A1 de teste entra num site que o exige e assina PDF (contêiner Arch, 27/12); A3 fora da 1.0; certificado real é no seu PC |
| D-27 banco e PIX | P1 | PENDENTE DE HARDWARE | contas suas |
| D-28 Orca | P1 | FECHADO EM VM | relatório em [ACESSIBILIDADE.md](ACESSIBILIDADE.md): o Orca emite fala e recebe nomes da interface, GTK e Qt; o conteúdo falado não foi conferido (27/12) |
| D-29 ampliar, alto contraste, menos movimento e transparência | P1 | ABERTO (em teste) | alto contraste e menos movimento chegam aos programas pelo portal; transparência vem desligada (material sólido); não há chave de portal para transparência |
| D-30 OCR para leitor de tela | P2 | FECHADO EM VM | com o leitor ligado, Super+Alt+O lê por imagem um app Electron e um PDF digitalizado; desligado por padrão (27/12) |
| D-31 pesquisa de hardware | P1 | FORA DO ESCOPO | o relatório fica só no computador, por decisão sua (27/12) |
| D-32 privacidade e LGPD | P1 | ABERTO | [PRIVACY.md](../PRIVACY.md) feito; revisão de advogado é sua |
| D-33 licenças | P1 | FECHADO EM VM | [LICENCAS.md](../LICENCAS.md) e [a lista de cada pacote](LICENCAS-PACOTES.txt) |
| D-34 suporte e versões | P1 | FECHADO EM VM | [SUPORTE.md](SUPORTE.md), publicado no ramo cx-os |
| D-35 pacote de registros | P2 | FECHADO EM VM | o relatório com os erros abre para ler antes de mandar; nada é enviado (27/12) |
| D-36 lista de custos do projeto | P1 | ABERTO | [CUSTOS.md](CUSTOS.md) escrita; falta você dizer de onde vem o dinheiro dos itens "a definir" |

## Mudar
| ID | P | Situação | Evidência e nota |
|---|---|---|---|
| S-01 ícones | - | FECHADO EM VM | Material Symbols (Apache-2.0); apps com Papirus |
| S-02 fonte | - | FECHADO EM VM | Inter; escala de tela até 200% capturada |
| S-03 sem pavucontrol | - | FECHADO EM VM | não instalado |
| S-04 minimizar, também Electron | - | ABERTO (em teste) | área especial; o teste agora minimiza e restaura um app Electron |
| S-05 nome antigo | - | FECHADO EM VM | nenhuma ocorrência de "CxIA" no código |
| S-06 cursor, sons, papéis | - | FECHADO EM VM | cursor Adwaita, sem sons, papéis próprios |
| S-07 credencial do Google Drive | - | FORA DO ESCOPO | ver D-19 |

## Celular (seção 8) e o que não entra (seção 9)
Toda a parte de celular (modo celular 8.1, app 8.3 e o resto da seção 8) está FORA DO ESCOPO por decisão sua de 29/12, mesmo que a lista seja reenviada (D78). Também ficam fora da 1.0 nuvem, recursos de IA, loja, controle parental remoto e assistente de voz.

## Critérios da 1.0 (seção 12)
**Ela ainda não está pronta:** faltam os testes e as medições em computadores de nível 1, que ainda não foram definidos.

| Critério | Situação | Evidência e o que falta |
|---|---|---|
| Todo P0 fechado, ou pendente com roteiro e máquina definidos | ABERTO | os P0 novos esperam a rodada de testes; falta definir a máquina |
| Alt+Tab, foco, monitores, bandeja e reparo (A-01 a A-08, A-17) | PENDENTE DE HARDWARE | passam em VM; A-04 é no dock; A-07 não existe |
| Instalar ao lado do Windows com BitLocker e Inicialização Rápida (D-01) | PENDENTE DE HARDWARE | passa em VM com Windows falso e volume com assinatura de BitLocker, sem TPM |
| Voltar atualização, kernel de reserva e desinstalar (A-22, A-23, D-07) | FECHADO EM VM | |
| Criptografia ligada por padrão, chave confirmada (N-12) | ABERTO (em teste) | |
| Uso parado em nível 1, 60 min | PENDENTE DE HARDWARE | só VM; método em [MEDICAO.md](MEDICAO.md) |
| Nenhuma conexão para o projeto em 24 h de uso (T-05) | PENDENTE DE HARDWARE | ver T-05 |
| Nenhum ativo proprietário (T-06) | FECHADO EM VM | |
| Contraste AA (X-04) | FECHADO EM VM | conferido no build |
| Limitações, compatibilidade, LGPD, licenças, custos e suporte publicados | ABERTO | falta a lista de custos (D-36) e a revisão de advogado (D-32) |

## Seções 10 e 11
Níveis de suporte 1 a 4 mostrados pelo instalador antes de mexer no disco (FECHADO EM VM). Comparação com o Windows 11 e o Caelestia original: PENDENTE DE HARDWARE, método em [MEDICAO.md](MEDICAO.md).
