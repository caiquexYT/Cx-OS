# Cx OS: decisões

Data: 24/12/2026. Onde não diga o contrário, as decisões D1 a D22 foram tomadas lendo código e páginas, antes de executar. "Código" significa que li o fonte; "página" significa que li a página oficial; "inferência" é conclusão minha; "NÃO VERIFICADO" não deve ser tratado como fato.

Confiança: alta, média ou baixa. Ela mede o quanto eu espero que a escolha sobreviva ao teste, não o quanto eu gosto dela.

## Versões de referência

| Peça | Versão | Fonte |
|---|---|---|
| Shell de origem | tag v2.6.0 (13/12/2026); main em 6dfba12 (23/12) | código |
| CLI de origem | v1.1.4, em Python (o main o reescreveu em C++) | código |
| Hyprland | 0.57.2 (Arch extra 0.57.2-5) | código e página |
| Quickshell | 0.3.2-1 (Arch extra) | página |
| Qt | 6.12.1 (Arch extra) | página |
| archiso | v92 | código |
| Calamares | 3.4.x (fora dos repositórios oficiais) | site oficial e busca |

## D1. Base do fork: tag v2.6.0, com histórico git

Por quê: é a versão estável mais nova e já contém a adaptação para Hyprland 0.57 (commit 40bb89f2). Não usa a biblioteca auxiliar `caelestia-lib`, que só entrou no main em 20 e 21/12.
Descartado: main (32 commits à frente, inclui um seletor de região novo, ainda sem release).
Confiança: média. Verificação: código.

## D2. Hyprland 0.57.2

Por quê: é a última estável, está no repositório oficial e o shell exige 0.57.
Confiança: alta. Verificação: código e página.

## D3. Configuração só em Lua

A premissa do pedido ("hyprlang ainda funciona por algumas versões") não vale mais na 0.57.2: `src/config/ConfigManager.cpp` cria apenas o gerenciador Lua e a busca de configuração procura só arquivos `.lua`. O shell já usa os dispatchers Lua (`hl.dsp.*`, `eval hl.bind`).
Descartado: manter hyprlang (impossível).
Confiança: alta. Verificação: código. A execução do shell com Lua é NÃO VERIFICADO.

## D4. Fixar o Hyprland sem quebrar o `pacman -Syu` (decisão sua)

O conflito: o Arch atualiza por completo e não dá suporte a atualização parcial (NÃO VERIFICADO na fonte: o wiki bloqueou a leitura; é regra que conheço, confiança alta). Segurar só o Hyprland com `IgnorePkg` cai nesse caso assim que as bibliotecas dele mudarem de versão.

Fato que pesa: versões menores do Hyprland saem a cada 2 ou 3 meses e quebram coisas. A 0.57.0 saiu em 28/10/2026 e o shell só foi adaptado em 04/12/2026, cerca de cinco semanas depois (datas dos commits).

| Opção | O que o usuário sente | Custo para o projeto |
|---|---|---|
| A. Repositório Cx acima do `extra`, com Hyprland 0.57.2 e hyprbars compilados juntos | `pacman -Syu` normal; pode recusar por algumas horas quando uma biblioteca muda, até a recompilação | manter o build de um compositor; a versão antiga pode um dia parar de compilar |
| B. Hyprland oficial, sem trava | sempre atualiza; o desktop pode quebrar numa versão menor | o mais barato até quebrar |
| C. Hyprland oficial com trava `hyprland<0.58` no pacote Cx | ao sair a 0.58, o `pacman -Syu` inteiro para (inclusive correções de segurança) até o Cx se adaptar | pouco |
| D. Espelho próprio congelado do Arch (modelo do Omarchy) | atualiza com atraso, já testado | hospedar e manter espelho; atrasa segurança |

**Adotada a opção A em 24/12/2026** como padrão que o dono pode trocar, com o atualizador da D23.

Recomendo A, porque é a única que cumpre ao mesmo tempo "versão fixa" e "`pacman -Syu` funciona" sem infraestrutura de espelho. Custo: é o item de manutenção mais pesado do projeto e um desvio de "usar repositórios oficiais sempre que possível". Confiança: baixa a média; nada foi testado.

O Omarchy, para comparação, bloqueia `pacman -Syu` direto com um hook (`00-omarchy-update-guard.hook`, que sai com erro e manda usar `omarchy update`). Não vamos copiar isso.

## D5. Quickshell do repositório oficial (0.3.2)

Por quê: pedido do projeto, e o Quickshell usa APIs privadas do Qt (`QuickPrivate`, `WaylandClientPrivate`), então precisa ser recompilado a cada Qt novo; o Arch faz isso.
Risco: o README do shell pede a versão git, e o projeto de origem testa contra o master, 11 commits à frente. Entre esses commits há correção de falha de conexão com o PipeWire e de um travamento na captura de tela. Se o teste falhar, o plano B é empacotar o commit 9b0f339 no repositório Cx.
Não achei uso de API privada do Qt no plugin do shell nem na biblioteca auxiliar (busca no código), então eles só precisam de recompilação quando uma biblioteca troca de versão.
Confiança: média.
Execução (24/12, VM): o shell v2.6.0 abre com o pacote oficial 0.3.2-1, mas o registro avisa: "Quickshell was built against Qt 6.12.0 but the system has updated to Qt 6.12.1 without rebuilding the package. This is likely to cause crashes". Ou seja, o pacote oficial ficou para trás do Qt do próprio repositório nesse dia. Não vi travamento nos testes curtos. O repositório Cx deve recompilar o Quickshell quando isso acontecer.

## D6. Janelas

| Comportamento | Como | Situação |
|---|---|---|
| Flutuante por padrão, tiling por área de trabalho | regra de janela em Lua, alternada por atalho | NÃO VERIFICADO |
| Barra de título (arrastar, fechar, maximizar) | plugin hyprbars (BSD-3, da equipe do Hyprland), compilado junto com o Hyprland | código |
| Minimizar | não existe nativo (`CWaylandBackend::setMinimized` é vazio, sem dispatcher); mover para `special:minimized`, com a nossa barra mostrando a janela | ausência confirmada no código |
| Maximizar | modo fullscreen "maximized" | código |
| Redimensionar pelas bordas | `general:resize_on_border` | código |
| Encaixe em metades e quartos | o `snap` nativo só é magnético; escrever em Lua (posição do cursor ao soltar) e Super+setas | NÃO VERIFICADO, confiança baixa |
| Alt+Tab com prévia | componente novo no shell, usando `ScreencopyView` | NÃO VERIFICADO |
| Mostrar área de trabalho, visão geral | código novo | NÃO VERIFICADO |
| Vários monitores e escala fracionária | suporte do Hyprland | NÃO TESTADO |

Por que plugin para a barra de título: o Hyprland 0.57.2 sempre responde "decoração pelo servidor" (`XDGDecoration.cpp`) e não desenha nenhuma. Aplicativos Qt e o terminal ficariam sem barra. Aplicativos GTK com barra própria ficariam com duas, e precisam da regra `hyprbars:no_bar` um a um (inferência; testar na F3).
Descartado: desenhar a barra no shell (uma camada à parte tende a atrasar ao arrastar, inferência); alterar o Hyprland (vira fork do compositor).
O plugin recusa carregar se a versão do Hyprland for diferente (`hyprbars/main.cpp`), o que reforça a D4.
Custo de desempenho: NÃO MEDIDO. Confiança: média.

## D7. Barra inferior: escrever nova

A posição não é configurável: `barconfig.hpp` não tem a opção, `Bar.qml` é um `ColumnLayout` vertical e a moldura em `modules/drawers` supõe a barra à esquerda.
Escolha: barra horizontal nova, reaproveitando os serviços (bandeja, rede, áudio, relógio), e remoção da moldura arredondada (borda 10, raio 25), que contraria o visual pedido.
Descartado: parametrizar a orientação no código atual (bar e drawers somam 6.201 linhas de QML).
Custo: o fork se afasta do original e puxar atualizações dele fica mais difícil.
Confiança: média.

## D8. Cores: paleta editorial fixa, clara e escura

Por quê: cor de destaque só para foco é incompatível com gerar tudo a partir do papel de parede. No release, quem gera é o CLI em Python; no main, uma versão em C++ que usa `m3colours`, sem licença (ver LICENCAS.md).
Descartado: geração Material a partir do papel de parede.
Confiança: alta.

## D9. Tipografia

Títulos: Source Serif 4. Interface: Inter. Terminal: Source Code Pro. As três são OFL e estão no `extra`. Escala: 12, 14, 16, 22, 28.
Descartado: IBM Plex (um pacote só, mas cara mais corporativa: opinião); Rubik e Google Sans Flex (atuais).
Confiança: média; confirmar com capturas na F4.

## D10. Ícones: Material Symbols Outlined

Já é o conjunto do shell (141 usos de `MaterialIcon`), é de linha, Apache-2.0 e está no `extra` (31,7 MB instalado).
Descartado: Lucide (mais leve, ISC e MIT, mas exige remapear cada nome de ícone).
Confiança: média.

## D11. Movimento e efeitos

Transições de 120 a 220 ms, sem rebote. Blur, sombras e animações de janela começam desligados e só entram depois de medidos. Opção "reduzir movimento" zera durações. Confiança: média.

## D12. Instalador: Calamares

Por quê: é gráfico, faz apagar disco, instalar ao lado e manual, e tem marca e módulos configuráveis. O archinstall tem interface de terminal (dependência `textual`), o que não atende.
Custo: não está nos repositórios oficiais (a busca só o mostra no AUR; a página do AUR bloqueou a leitura), então o Cx compila, assina e recompila a cada Qt novo. A confirmação digitando o nome do disco não existe (`ViewManager.cpp` só pergunta sim ou não): será um passo próprio.
Confiança: média-alta.

## D13. ISO a partir do perfil releng

Modos `bios.syslinux` e `uefi.systemd-boot`. O releng é uma imagem de manutenção e precisa ser limpo, porque traz: `sshd` ligado com `PermitRootLogin yes` e senha, login automático como root com senha vazia, execução automática de script passado no boot (`script=`) e rede por iwd e systemd-networkd (trocar por NetworkManager).
Teste com `run_archiso` em BIOS (`-b`) e UEFI.
Confiança: alta. Verificação: código.

## D14. Login e bloqueio

Login: greetd (GPL-3.0-only) com tela própria em Quickshell. Bloqueio: o do shell.
Descartado: SDDM, que dá menos código, mas puxa o `xorg-server` como dependência (página).
Custo: tela de login é código novo num ponto sensível.
Confiança: média-baixa.

## D15. Segurança e privacidade

| Item | Escolha |
|---|---|
| Firewall | nftables com regras fixas: entrada bloqueada, exceto respostas, loopback, ICMP e mDNS (para achar impressora). Sem daemon extra. Descartado: ufw |
| Root e sudo | root travado, sudo com senha, sem NOPASSWD |
| Rede | nenhum serviço escutando por padrão; SSH desligado |
| Localização | desligar. O shell chama `http://ip-api.com` ao iniciar, sem criptografia, para descobrir a cidade (`shell.qml` e `services/Weather.qml`) |
| Letras de música | remover. O código consulta lrclib.net e music.163.com |
| Autenticação de administrador | diálogo no próprio shell, com o serviço Polkit do Quickshell 0.3.2 |

A sessão ao vivo precisa de regra própria para o instalador rodar como administrador sem criar conta com senha vazia; desenho fica para a F5.
Confiança: média (alta para a parte de privacidade).

## D16. CLI

O pedido manda renomear também o CLI. O CLI do release (v1.1.4) é em Python, gera as cores (Pillow e materialyoucolor) e cuida de captura, gravação, área de transferência e papel de parede (dart-sass, grim, slurp, gpu-screen-recorder, cliphist, fuzzel, ffmpeg). Com paleta fixa e sem essas funções, sobra pouco.
**Adotada em 24/12/2026** como padrão que o dono pode trocar: não fazer fork dele; o comando `cxos` (em `shell/cli/`) cobre só o que o shell chama. A captura de tela fica com o seletor do próprio shell.
Confiança: média; falta ver na execução tudo o que o shell pede ao CLI.

## D17. O que sai (medir o ganho de cada remoção na F2)

Visualizador de áudio e detector de batida (libcava e aubio; o `cava` oficial não instala a biblioteca, inferência a partir do CMake dele), formas M3, painel de desempenho (lm_sensors), painel de clima, letras, GIFs e imagens sem licença, VPNs de terceiros, gravação de tela, fontes atuais, geração de cores.

## D18. Idioma

O shell tem sistema de tradução com 941 chamadas e nenhum arquivo `.po`. Português do Brasil precisa ser escrito do zero (`pt_BR.po`). O script de compilação usa fish; trocar por `msgfmt` direto. Confiança: alta.

## D19. Hardware e drivers

Intel e AMD: Mesa. NVIDIA Turing ou mais nova: `nvidia-open` (oficial). Pascal e anteriores: nouveau; o Arch tirou o suporte do driver proprietário atual (Tom's Hardware) e o legado está no AUR. A ISO não leva o driver proprietário da NVIDIA; ele é oferecido depois de instalar, até um advogado avaliar a redistribuição.
Hardware de referência: não definido. Confiança: média-baixa.

## D20. Secure Boot, pendrive persistente e convivência com Windows

Secure Boot: sem suporte; precisa ser desligado. O releng não tem modo de boot assinado.
Persistência no pendrive: fora do escopo da primeira versão.
Instalar ao lado do Windows: testado em VM com um Windows falso em 25/12 ([execução](https://github.com/caiquexYT/Cx-OS/actions/runs/51776700673)): os documentos e o boot do Windows ficaram iguais, o Windows aparece no menu de boot e o Cx OS liga. Faltou no início o pacote ntfsprogs (a base o separou do ntfs-3g), sem o qual a opção não aparecia, e o menu de boot ignorava o detector de outros sistemas; os dois corrigidos. O Calamares reconhece NTFS e BitLocker. Orientação provisória: desligar Inicialização Rápida, suspender ou remover BitLocker e, de preferência, reduzir a partição pelo próprio Windows. Os limites reais são NÃO VERIFICADO até o teste em VM.

## D21. Aplicativos

| Função | Pacote (todos no `extra`, conferidos na página) |
|---|---|
| Navegador | firefox |
| Arquivos | thunar |
| Terminal | foot |
| Texto | mousepad |
| Imagens e PDF | loupe, papers |
| Calculadora | gnome-calculator |
| Loja | gnome-software com flatpak |
| Captura | seletor de região do shell e swappy |
| Fontes | noto-fonts, ttf-liberation (mesmas medidas de Arial e Times) |

O gnome-software pode manter um serviço em segundo plano: medir na F2 e desligar o autostart se pesar. Programas do Windows: Wine, Steam com Proton e Bottles, sem promessa de compatibilidade; jogos com anti-cheat e programas profissionais sem versão Linux ficam de fora (documentar na F6). Confiança: média.

## D22. Suporte e repositório

Pacotes assinados com chave GPG própria, repositório Cx e lista de problemas conhecidos. Hospedagem e canal de suporte: decisão sua, pendente.

## D23. Pronto de fábrica, sem comandos

Pedido do dono (24/12/2026): o sistema vem pronto; ninguém digita comando para ter o Cx OS; o terminal é um app opcional.

Regras:
- Tudo configurado na própria ISO e pelo instalador; nenhum script que a pessoa precise rodar.
- A sessão ao vivo abre direto no desktop.
- Driver de vídeo escolhido pelo instalador.
- Atualizar é um botão em Configurações, com senha. Por baixo, atualização completa do pacman.
- O Cx não edita arquivo que pertence a pacote do Arch; usa pastas de acréscimo, para não gerar `.pacnew` para a pessoa resolver (inferência).
- Antes de atualizar, o atualizador lê um aviso assinado do Cx: esperar, ou aplicar uma correção que roda sozinha. Necessário porque o Arch às vezes pede intervenção manual (notícias de julho e setembro de 2026 e dezembro de 2025 em archlinux.org).
- Limite: o aviso só protege se for publicado a tempo. Garantia maior exigiria espelho próprio testado (opção D da D4).

Aberto, precisa do dono: cópia do sistema antes de atualizar, com volta pelo menu de boot (Btrfs). Sem terminal, uma atualização quebrada deixa o computador parado.

Critério: instalar, usar e atualizar sem abrir o terminal nenhuma vez.
Confiança: média na necessidade, baixa no desenho (nada testado).

## D24. Base mantida no Hyprland; interface reescrita para ser leve

Decisão do dono (24/12/2026): manter o Hyprland, depois de ver a comparação com o KDE Plasma.

Medição que orienta o caminho ([execução 51678475519](https://github.com/caiquexYT/Cx-OS/actions/runs/51678475519), uma rodada por variante, 90 s parado, VM sem GPU):

| O que liga | RAM usada no sistema | Quickshell (PSS) |
|---|---|---|
| Só o Hyprland | 511 MiB | — |
| Barra mínima própria, com papel de parede (`ci/minimo/`) | 826 MiB | 290 MiB |
| Barra mínima, sem papel de parede | 741 MiB | 252 MiB |
| Shell do fork sem a camada de fundo | 1170 MiB | 664 MiB |
| Shell do fork completo | 1325 MiB | 795 MiB |

Na execução anterior (51674523532), tirar a moldura ou mudar o laço de desenho não mudou a memória.

Escolha: não aparar a interface atual peça por peça; escrever a barra, o menu e os painéis novos, carregados só quando abertos, sobre os serviços (C++ e QML) que o fork já tem. Continua sendo o fork: histórico, licença e créditos ficam.
Meta: o sistema parado abaixo dos 999 MiB medidos no KDE Plasma, com as funções prontas.
Limite: a barra mínima não tem menu, notificações, bloqueio nem configurações; o produto completo vai custar mais que ela. Confiança: média.

## D25. Desktop leve (F3, em andamento)

Verificado em VM sem GPU em 24/12/2026 ([execução 51690768947](https://github.com/caiquexYT/Cx-OS/actions/runs/51690768947), capturas em `capturas/f3/`):

- **Teclado:** Super abre o menu; a busca abre o app com Enter; Super+E abre os arquivos; encaixe, maximizar, Super+D e Alt+F4.
- **Alt+Tab** com prévia de cada janela (solta o Alt para escolher), **visão geral** (Super+Tab) com as janelas por área, Super+Shift+2 leva a janela para a área 2.
- **Bloqueio** (Super+L): senha errada recusada, certa destrava. **Notificações** no canto.
- **Telas:** escala de 150% e um segundo monitor virtual (a barra e o papel de parede aparecem nos dois). Monitor físico não testado.
- **RAM usada no sistema:** 891 MiB (999 no KDE Plasma, 1325 no shell herdado). CPU ociosa 0,03% de um núcleo.

Dez apps comuns, cada um aberto pelo menu (janela flutuante com barra de título) e fechado com Alt+F4:

| App | Resultado |
|---|---|
| Firefox | Abre em português, sem assistente inicial nem conteúdo patrocinado |
| LibreOffice Writer | Abre em português, tema escuro, sem boas-vindas; fecha |
| Thunar (arquivos) | Abre e fecha |
| Mousepad (editor) | Abre e fecha |
| Foot (terminal) | Abre e fecha |
| Loupe (imagens) | Abre e fecha (em inglês nesta execução) |
| Papers (PDF) | Abre e fecha (em inglês nesta execução) |
| Calculadora | Abre e fecha (em inglês nesta execução) |
| mpv (vídeo) | Abre e fecha |
| File Roller (compactados) | Abre e fecha (em inglês nesta execução) |

Só foi testado abrir e fechar; abrir arquivos de verdade em cada um fica para a próxima rodada. O inglês vinha da imagem Docker, que descartava as traduções (`NoExtract`); já corrigido, falta rever na captura.

**Mouse** ([execução 51696822564](https://github.com/caiquexYT/Cx-OS/actions/runs/51696822564), posição lida da própria janela): menu e apps pela barra, arrastar, redimensionar pela borda, duplo clique maximiza e restaura, minimizar e voltar pela barra, arrastar para a lateral (metade), o topo (maximiza) e o canto (quarto), fechar. Todos passaram. Som com placa virtual e apps padrão conferidos nos Ajustes.

**F3 concluída na VM.** Não testado: hardware real, monitor físico, Wi-Fi, Bluetooth, suspensão, abrir arquivos de verdade em cada app.

## D26. Um pacote para o disco de teste e para a ISO

`cxos-desktop` (PKGBUILD) instala a interface, os padrões (português, tema escuro, apps sem assistentes, apps padrão), a barra de título e a identidade "Cx OS"; o disco de teste e a ISO usam o mesmo pacote. A ISO parte do releng do archiso sem sshd, script de arranque, iwd e cloud-init, com usuário ao vivo sem senha e sem bloqueio de tela. Verificado: a ISO (1,86 GB) liga e chega à área de trabalho em BIOS e em UEFI ([execução 51693620357](https://github.com/caiquexYT/Cx-OS/actions/runs/51693620357)).

## D27. Ajustes, boas-vindas, tela de entrada e instalador

Ajustes (11 seções), boas-vindas e diálogo de senha são QML próprio sobre os serviços do Quickshell; só ocupam memória abertos. Instalador: Calamares 3.3.14 (último publicado no GitHub; a 3.4 fica no Codeberg, que este ambiente não alcança) com um patch: nada é escrito sem a pessoa digitar o nome de cada disco que será alterado. Tela de entrada com greetd. Sem senha de root; firewall fecha a entrada.

Verificado em 25/12 ([execução](https://github.com/caiquexYT/Cx-OS/actions/runs/51739690876), VM UEFI, disco vazio de 30 GB, commit b7377aa5): o instalador gráfico pede para digitar o nome do disco, instala, e o sistema instalado liga pelo disco, mostra a tela de entrada, aceita a senha e abre a área de trabalho com as boas-vindas. Três falhas anteriores foram corrigidas: botão Instalar escondido, conta do pendrive copiada para o sistema instalado, e arquivo de boot do pendrive. Instalação em modo BIOS verificada no mesmo dia ([execução](https://github.com/caiquexYT/Cx-OS/actions/runs/51785603870), disco vazio, tabela MBR). Não testado: computador real.

## D28. Visual novo, a seu pedido

Em 25/12 você pediu barra muito parecida com a do Windows 11 ou a do Mac e apps bem mais profissionais. Isso substitui D8, D10 e D11 onde conflitarem: cantos arredondados, sombra, chaves redondas, azul como cor de destaque, tema claro de fábrica, papel de parede próprio colorido (`distro/arte/papel.py`) e ícones Papirus (GPL-3.0). Arquivos passa a ser o Nautilus e o editor, o GNOME Text Editor, no lugar de Thunar e Mousepad.

Todas as janelas usam a mesma barra de título (hyprbars), na cor da barra dos apps; os botões próprios dos apps foram desligados. Motivo: o Hyprland 0.57.2 ignora o pedido de minimizar feito pelo próprio app, então um botão dele não funcionaria. Não verificado: se os diálogos do libadwaita mantêm o botão de fechar.

Barra e menu: entre barra no estilo Windows 11 e dock no estilo Mac (prévias), você escolheu a do Windows 11 em 25/12.

## D29. Ajustes completos, sem terminal

Pedido em 25/12: configurações completas, em que dê para mudar tudo. 24 seções (25 com Desempenho, D30) em grupos (Sistema, Dispositivos, Rede, Personalização, Apps, Contas, Geral), com busca. O que pede administrador usa o pedido de senha do sistema (polkit); senhas vão pela entrada do comando, nunca pela linha de comando. Entram: nautilus, gnome-software com Flatpak (o Flathub é adicionado na primeira entrada, o que faz um acesso a flathub.org), hyprsunset (luz noturna), cups e system-config-printer.

Ficaram de fora: instalar driver de placa de vídeo, leitor de tela, teclas de aderência, contas on-line, controle dos pais, cópia de segurança e restauração, rede com IP manual, importar arquivo de VPN e papel de parede escolhido em qualquer pasta (só a pasta Imagens).

Só dá para testar em computador real: Wi-Fi, ponto de acesso, Bluetooth, impressora, touchpad, brilho, bateria, suspensão, luz noturna com GPU, monitor externo.

## D30. Leveza: medir o uso por horas

Pedido em 25/12: não esquentar nem ficar mais lento com as horas, em qualquer PC. Mínimo decidido: **4 GB de memória** (o teste de 2 GB serve só de informação).

Conferido: o que vai no sistema instalado é `shell/cx`; nenhum QML ou C++ do Caelestia é instalado (PKGBUILD e imports). Não há animação sem fim nem processo que rode sozinho em intervalo curto.

Problemas relatados por terceiros, não reproduzidos aqui: quickshell [#1158](https://github.com/quickshell-mirror/quickshell/issues/1158) (vazamento ligado a redesenho contínuo), [#1183](https://github.com/quickshell-mirror/quickshell/issues/1183) e [#1033](https://github.com/quickshell-mirror/quickshell/issues/1033); Caelestia [#1603](https://github.com/caelestia-dots/shell/issues/1603) e [#2376](https://github.com/caelestia-dots/shell/issues/2376) (redesenho contínuo que gasta processador ou GPU). Regra que sai daí: nada anima para sempre na interface.

Como se mede: `ci/resistencia.sh` usa o desktop sem parar numa VM (menu, Ajustes, apps, vídeo, avisos, áreas de trabalho) e anota memória e processador a cada minuto e depois de cada rodada, parado. Ajustes > Desempenho mostra o mesmo num computador real e grava 1 hora num arquivo.

Resultado do teste de 3 h (25/12, [execução](https://github.com/caiquexYT/Cx-OS/actions/runs/51715242273), 30 rodadas, código anterior às correções abaixo; VM sem GPU): a memória da interface oscila e **não cresce** sem parar (2 GB: 390 a 533 MiB; 4 GB: 417 a 594 MiB); o Hyprland ficou em 219 a 256 MiB (2 GB) e subiu pouco no fim em 4 GB (263 para cerca de 280 MiB, não conclusivo); processador parado 0,0 a 0,3%; nenhum processo zumbi. A Loja ficava presa na memória (216 a 363 MiB) depois de fechada. A execução aparece como falha por um erro do próprio teste (procurava o processo pelo nome errado), já corrigido.

Segunda rodada de 3 h, com a Loja encerrada quando fechada ([execução](https://github.com/caiquexYT/Cx-OS/actions/runs/51739690868)): em 2 GB a interface parada ficou entre 291 e 397 MiB e o sistema usou 753 a 882 MiB (antes chegava a 1250); em 4 GB a interface ficou entre 532 e 592 MiB, sem crescimento claro, e o sistema em 1,2 a 1,3 GiB; processador parado 0,1 a 0,4%; nenhum zumbi. O GNOME Software fechou com falha (SIGSEGV) 2 vezes em 2 GB e 1 vez em 4 GB.

Terceira rodada ([execução](https://github.com/caiquexYT/Cx-OS/actions/runs/51769533797)): interface parada entre 285 e 476 MiB em 2 GB e entre 510 e 605 MiB em 4 GB (a última medição chegou a 649), sem crescimento constante; processador parado 0,1%; nenhum zumbi; o GNOME Software fechou com falha de novo. O passo de vídeo falhou por um defeito real, corrigido depois: sem driver 3D o mpv não abria vídeo nenhum (agora usa `vo=gpu-next,gpu,wlshm`).

Mudanças: a Loja é encerrada quando fechada e parada (continuava na memória); memória comprimida (zram) e `fstrim.timer` no sistema instalado.

Aquecimento só se confirma em computador real: a VM não tem GPU nem sensor de temperatura.

## D31. Fundo de ondas animado com dia e hora (pedido de 25/12)

Desenho próprio em um shader (`shell/cx/fundo/ondas.frag`), sem usar a foto de referência, em laço de 24 s. As letras do dia são traçadas em `Letreiro.qml`, porque a licença da fonte da imagem de referência (parece a Anurati) não foi conferida.

**Exceção à especificação de design (25/12):** ela proíbe degradê de fundo e animação em laço. O dono decidiu manter o fundo animado. Valem as pausas automáticas abaixo e a chave para desligar.

Aprovado pelo dono para o sistema em 25/12, com o preto como padrão (no tema escuro as ondas são quase pretas).

As cores seguem o tema (claro ou escuro) e a cor de destaque; o shader desenha em cinza e troca os tons no fim (`OndasDesenho.qml`). A cor do fundo e a do dia e hora também podem ser escolhidas em Ajustes > Aparência. O dia e a hora são um item separado, sobre qualquer papel de parede, e podem ser desligados.

Só se mexe com placa de vídeo reconhecida, com a área de trabalho sem janelas, fora da bateria, com alguém usando e sem "reduzir movimento". Fora disso fica parado (sem placa 3D o quadro é desenhado uma vez só). Dá para desligar em Ajustes > Aparência, ou escolher outro papel de parede.

Medido em VM sem placa 3D ([execução](https://github.com/caiquexYT/Cx-OS/actions/runs/51746307799)): parado 582 MiB (compositor e interface) e 0,4% de um núcleo; animação forçada pelo processador cerca de 195% de um núcleo, por isso ela fica desligada sem placa; com janela por cima, 0,4%. A memória da interface subiu de 380 para 412 MiB em 6 minutos de animação forçada; não se sabe se continuaria (há vazamento relatado no quickshell [#1158](https://github.com/quickshell-mirror/quickshell/issues/1158)). **O custo com placa de vídeo não foi medido.**

## Componentes do desktop

| Componente | De onde vem |
|---|---|
| Compositor | Hyprland |
| Barra de título | hyprbars |
| Barra inferior | código novo sobre os serviços do shell |
| Menu de apps com busca | launcher do shell, redesenhado |
| Bandeja, relógio, notificações, OSD, bloqueio, papel de parede | shell |
| Configurações | Ajustes próprio, 25 seções (D29, D30) |
| Alt+Tab, mostrar área de trabalho, visão geral | código novo |
| Boas-vindas | código novo |
| Autenticação | diálogo novo sobre o Polkit do Quickshell |
| Login | greetd e tela nova |
| Portais | xdg-desktop-portal-hyprland e -gtk |
| Rede, áudio, Bluetooth, energia, impressão | NetworkManager, PipeWire com WirePlumber, BlueZ, power-profiles-daemon e UPower, CUPS |
| Senhas de apps | gnome-keyring |

## Tamanho do trabalho no fork

No v2.6.0: 40.516 linhas de QML e 24.484 de C++ no plugin. Cerca de 1.060 linhas citam o nome antigo (a maior parte é `import Caelestia.*` e namespaces).

## Linha de base

Medida em 24/12/2026, [execução no GitHub Actions](https://github.com/caiquexYT/Cx-OS/actions/runs/51665514779) (o registro traz os comandos, as saídas e as capturas; cópias em `capturas/f0/`). Os dois desktops rodaram alternados na mesma máquina (AMD EPYC 7763), em VM KVM com 2 vCPUs, 4 GB, 1920x1080, **sem GPU**.

| Medida (mediana de 3) | Hyprland + shell original | KDE Plasma |
|---|---|---|
| RAM usada no sistema, 5 min parado | **1386 MiB** | **999 MiB** |
| CPU ociosa da sessão (um núcleo) | 0,30% | 0,10% |
| Área de trabalho na tela, desde ligar a VM | 11,9 s | 10,8 s |
| Boot pelo systemd (kernel, initrd, sistema) | 3,72 s | 3,96 s |
| Menu de apps, primeira abertura completa | 1553 ms | 580 ms |
| Menu de apps, segunda abertura completa | 999 ms | 405 ms |
| Menu, primeira mudança na tela (segunda vez) | 378 ms | 132 ms |
| ISO (releng + desktop, sem apps) | 1,69 GB | 1,84 GB |

Só do shell original: RAM PSS do compositor + shell 1158 MiB (Quickshell 873, Hyprland 251, Xwayland 29); PSS da sessão inteira 1174 MiB. Os mesmos números do Plasma saíram incompletos (o `kwin_wayland` tem uma capacidade de sistema que impede o usuário de ler a memória dele), por isso a comparação usa a RAM do sistema.

Como o menu foi medido: tecla solta, e a tela da VM amostrada de fora a cada 9 a 11 ms; "completa" é quando a tela para de mudar, o que inclui a animação.

Limites: sem GPU o processador desenha tudo, o que pesa mais em interfaces com efeitos (inferência); compare só entre colunas. Nada disso foi medido em hardware real, com apps instalados ou no Cx OS modificado. As VMs não tinham som, Bluetooth nem bateria.

Duas medições anteriores foram descartadas: uma com dois monitores virtuais e outra em que o shell bloqueou e apagou a tela no meio.

## D32. Visual preto e minimalista, símbolo Órbita

Pedido em 25/12: "minimalista, preto", e sem o "Cx" como logotipo. Tema escuro quase preto de fábrica (substitui "claro por padrão" da especificação de design), destaque preto e branco, ícones dos Ajustes sem cor, tela de ligar do GRUB em preto com o símbolo, tela de entrada e instalador em preto. O símbolo escolhido por você é a Órbita (planeta com anel), em preto ou branco. É um desenho comum: pesquisar no INPI antes de publicar. O nome continua "Cx OS".

## D33. Cópias do sistema e volta pelo menu de inicialização

Documento mestre, seções 4 e 7. O instalador usa btrfs (subvolumes @, @home, @cache, @log e @snapshots); snapper + snap-pac copiam o sistema antes de cada transação do pacman; grub-btrfs lista as cópias no menu; `/usr/lib/cxos/restaurar` troca o subvolume @ pela cópia escolhida e guarda o anterior em @antes-DATA (nada é apagado sozinho). Os arquivos pessoais (@home) não voltam. Alternativas: timeshift (mais interface, mas não integra com o pacman da mesma forma) ou nenhuma cópia (não atende o documento).

Correção de 25/12: o KPMcore 26.12 passou a chamar os sistemas de arquivos por nomes de tela ("Btrfs"), e o Calamares 3.3.14 caía calado para ext4, sem cópias. Corrigido em `distro/patches/calamares-kpmcore.patch`; o teste de instalação falha se o disco não sair em btrfs.

## D34. Criptografia em LUKS1

O GRUB não abre LUKS2 com Argon2id, que é o que o instalador criava: quem marcasse a opção ficaria sem conseguir ligar. Passa a LUKS1. NÃO TESTADO com criptografia.

## D35. Documento mestre (25/12), sem a comparação com o Windows

Adotado com os padrões da seção 17: Secure Boot desligado com guia, btrfs, Calamares, só canal estável, nenhuma telemetria. A pedido, a comparação com o Windows 11 saiu do documento; por isso não se afirma que o Cx OS é mais leve que o Windows. Repositório próprio assinado (seção 4) depende de publicar pacotes: decisão do dono, ainda pendente. Impressão com CUPS + avahi + ipp-usb; leitor de tela Orca; programas do Windows pelo Bottles, instalado só se a pessoa quiser.

## D36. Dia e hora: painel no botão direito (pedido de 25/12)

O botão direito no dia e hora abre um painel ao lado dele, e Ajustes > Aparência mostra o mesmo quadro (`OpcoesRelogio.qml`): o que aparece (dia, data, hora, segundos, 12 ou 24 h), letras, tamanho, opacidade, sombra, cor, travar, centralizar, voltar ao padrão e ocultar. Destravado, o botão esquerdo arrasta; a posição é guardada como fração da tela, para valer em qualquer resolução. Os segundos fazem o relógio atualizar a cada segundo, por isso vêm desligados.

Conferido fora da VM com cliques de verdade sobre telas de mentira (abrir, arrastar, travar, voltar ao padrão). Na VM: capturas 84 e 85 do teste de desktop.

## D37. Os atalhos do Windows 11 (pedido de 25/12)

A fonte é a lista oficial da Microsoft (support.microsoft.com, "Keyboard shortcuts in Windows", lida em 25/12). Tudo o que tem função equivalente no Cx OS ganhou o mesmo atalho; o que não tem fica listado em Ajustes > Atalhos e em docs/ATALHOS.md, sem atalho de enfeite. Mudou: Super+1 a 4 deixou de trocar de área de trabalho (no Windows abre o app da barra), e a lupa volta ao normal com Super+Esc. Entraram gnome-system-monitor (Ctrl+Shift+Esc) e gnome-characters (Super+ponto), e as teclas de volume, brilho e música do teclado, que não estavam ligadas. Os atalhos do teste da VM usam Super+Ctrl+Alt, que o Windows não usa.

## D38. Modelos visuais no Super+C (pedido de 25/12)

O Super+C mostra só os modelos; clicar usa, "+" cria e "..." (ou botão direito) tem editar, clonar, renomear, exportar e excluir. O editor é outra tela, ao lado, sem escurecer nem prender o teclado, para ver cada mudança na própria área de trabalho.

Um modelo guarda tudo o que muda o visual (cores, fundo, dia e hora, barra, janelas, fonte, ponteiro e tempo dos avisos). Há dois prontos, Escuro e Claro, que nunca mudam e não mexem na acessibilidade (letra, ponteiro, contraste, movimento e tempo dos avisos); o que a pessoa mudou em cima deles vira o modelo "Antes da troca" ao trocar; o "+" cria um seu a partir do visual atual, e um modelo seu em uso guarda cada mudança na hora. Arquivos exportados (modelo-cx-*.json em Documentos) são só dados: cada valor é conferido ao importar e o que não couber fica de fábrica. O painel também liga os widgets Notas (texto guardado fora dos modelos) e Uso do computador (/proc a cada 2 s) e escolhe o visual da tela de bloqueio. Ficaram fora por não existirem no sistema: sons e temas de ícones e de ponteiro. O Super+C do Windows é o Copilot, que o Cx OS não tem.

## D39. Gravação das preferências (25/12)

O arquivo de ajustes é gravado na hora (`blockWrites`) e uma vez por leva de mudanças. Em segundo plano, o Quickshell 0.3.2, ao começar uma gravação com outra em andamento, relê a anterior e desfazia parte das mudanças: "Voltar ao padrão", trocar de modelo e excluir modelo ficavam pela metade. Achado pelas conferências na VM.


## D40. Kernel sem "buracos" no disco instalado (25/12)
O sistema instalado em btrfs parava no menu do GRUB (`fim de arquivo prematuro /@/boot/vmlinuz-linux`). Causa medida no CI com `grub-fstest` (GRUB 2:2.16-1): um arquivo terminando em bloco não alocado, como o que o `rsync -S` do Calamares grava, não é lido pelo GRUB; a compressão não influi. `final.sh` regrava sem buracos `/boot/*` e `/usr/lib/modules/*/vmlinuz`. Antes as instalações de teste caíam em ext4 e o problema não aparecia.

## D41. crc32c-intel no initramfs (25/12)
A instalação falhava em CPU Intel: o Calamares 3.3.14 põe `crc32c-intel` em MODULES quando a raiz é btrfs, o kernel 7.3.10 não tem esse módulo e o `mkinitcpio` termina com erro (`module not found: 'crc32c_intel'`, visto no CI). `calamares-crc32c.patch` usa sempre `crc32c`, que já passava nos testes em CPU AMD.

## D42. Voltar a uma cópia deixava o pacman travado (25/12)
A cópia do snap-pac é feita durante a transação, com `/var/lib/pacman/db.lck` dentro. Depois de `restaurar`, toda instalação falhava ("não foi possível travar a base de dados", visto no CI). `restaurar` agora apaga essa trava na cópia restaurada.

## D43. Voltar quando se ligou por uma cópia (25/12)
Ligado pelo menu "Voltar a uma cópia anterior", a raiz é um overlay e `snapper list` falha ("query default id failed"), então os Ajustes diziam que não havia cópias (visto no CI). Os Ajustes agora leem o número da cópia em `/proc/cmdline` e oferecem voltar para ela.

## D44. Repositório de atualizações nas Releases do GitHub (25/12, autorizado pelo dono)
`.github/workflows/cx-os-repo.yml` publica o pacote `cxos-desktop` e o índice na release `repo`; o sistema instalado o usa (`final.sh`). O pacote exige a versão exata do Hyprland para a qual foi compilado: quando a base avança antes de uma nova publicação, a atualização para com aviso em vez de tirar a barra de título. Pendências: **os pacotes não têm assinatura** (a proteção é o HTTPS e a conta do GitHub; assinar pede uma chave guardada fora dele) e a publicação para um Hyprland novo pode exigir atualizar o commit do complemento (`_plugins`).

## D45. Captura e gravação (25/12, pedido do dono)
Sobre o que já havia na base: `grim` (fotos pelo wlr-screencopy), `wf-recorder` (vídeo pelo mesmo protocolo, áudio pelo PipeWire), `ffmpeg` (recorte, junção, exportação), `tesseract` (texto, local) e o servidor de notificações do próprio Cx OS. A escolha na tela, o editor e a pré-visualização são QML (`shell/cx/captura/`); os processos ficam em `/usr/bin/cxos-captura` e `/usr/lib/cxos/gravar`, que rodam sem a interface e foram testados numa sessão sem tela. Pausar encerra um trecho e continuar começa outro (o wf-recorder não pausa). Som do computador e microfone entram num destino virtual do PipeWire, o que permite desligar o microfone no meio. Codificação: VAAPI quando há placa, senão pelo processador. Sem o portal XDG: os dois programas usam o protocolo do compositor, que só programas já em execução na sessão alcançam. O `gpu-screen-recorder` ficou de fora: pede codificação por GPU e não dá para provar nada em máquina virtual.

Limites: a janela é gravada pela área que ocupa (se ela se mover, o vídeo não acompanha); a seleção por retângulo não atravessa dois monitores (há "todos os monitores" para fotos); gravar por placa de vídeo, o microfone e dois monitores reais não têm prova.

## D46. Lista mestre de 26/12 (IDs A/M/X/T/D/S)
Substitui o "só backlog v1.x" do mesmo dia. Ordem P0, P1, P2; um item por commit com o ID; status FECHADO EM VM, FECHADO EM HARDWARE, PENDENTE DE HARDWARE, ABERTO ou FORA DO ESCOPO, só com evidência. A imagem 1.0-teste1 (commit 5a183c6f) fica como está; o que muda vai num build novo. Situação item a item: `docs/AUDITORIA-LISTA.md`.

## D47. Bandeja de programas do Windows (A-08)
Wine e Bottles usam a bandeja antiga do X (XEmbed); a barra mostra StatusNotifierItem. Opções: `xembedsniproxy` (só vem no `plasma-workspace` do Arch, centenas de MB de KDE); `xembsni` (Rust, sem versão publicada, dependências baixadas na compilação); `wine-sni-bridge` (Python de terceiro, consulta o X 20 vezes por segundo); ponte própria. Escolha: ponte própria, `cxos-bandeja-x11`, orientada a eventos (0 acordadas em repouso, ~22 MB), que só roda quando há Wine ou Bottles. Custo: ~200 linhas para manter. Teste sem desktop: `ci/bandeja-x11-teste.py`.

## D48. Reparo de inicialização (A-17, D-04)
`cxos-reparar` na sessão do pendrive: acha a raiz do Cx OS (btrfs `@` ou ext4), reinstala o GRUB (UEFI ou BIOS), regrava o kernel sem buracos (D40), refaz o initramfs se faltar e o menu. Botão "Reparar inicialização" ao lado de "Instalar". Sem terminal.

## D49. Controles de janela (X-03)
O hyprbars não muda a cor com o ponteiro. Segundo patch sobre o commit fixado (`distro/patches/hyprbars-vermelho.patch`): `hover_color` por botão. Custo: mais um patch para revisar a cada Hyprland novo.

## D50. Efeitos de fábrica (T-01)
Sombra, transparência e desfoque desligados de fábrica; disponíveis com o custo avisado. **Exceção do dono (27/12), só para as ondas:** elas são uma animação em loop, que T-01 manda desligar, mas ele decidiu "Manter animado" (como em 25/12). Os outros efeitos do T-01 seguem desligados. O gasto de placa de vídeo só se mede em PC real. A animação para na bateria, sem placa 3D, com janelas na tela, com "reduzir movimento" e com o computador parado.

## D51. Premissas da lista que não batem
- O instalado é `shell/cx`, escrito para o Cx OS; nenhum QML ou C++ do Caelestia vai no sistema. A-07, A-24, A-27, M-11 (decidido: reescrito) e T-04 tratam de coisas que não existem.
- X-04: o fundo escuro já não é preto puro (`#0b0c0f`), e não há cor dinâmica do Material para virar opção.
  Em 28/12 o dono escolheu manter o grafite em vez de voltar ao preto puro aprovado em 25/12.
- A-10/A-11: só fazem sentido com o driver da NVIDIA instalado (D19); vêm com o D-12.

## D52. Versões e atualização (A-20, A-22)
O pacote da ISO passa a ser `0.1.0.r<commits>`, como o publicado: antes saía `0.1.0-1`, abaixo do repositório, e a primeira atualização voltaria a interface para o código antigo. A cada versão nova, `cxos-migrar` (ao entrar) guarda `~/.config/hypr`, junta `~/.config/caelestia` em `~/.config/cxos` e escreve `~/.local/state/cxos/migracao.txt` (botão em Ajustes > Atualizações). Versão do Hyprland fixada no pacote (0.57.2).

## D53. Relógio no dual boot (M-21)
Com Windows no computador, o relógio da placa-mãe fica na hora local (o que o Windows usa). Alternativa descartada: mudar o Windows para UTC (mexe no Windows).

## D54. Estado de fábrica (M-26)
A instalação em btrfs termina com uma cópia "Estado de fábrica", que a limpeza automática não apaga. "Restaurar como saiu da instalação" volta o sistema a ela; os arquivos pessoais ficam, contas e programas instalados depois saem.

## D55. Itens feitos em 26/12 depois da primeira rodada
- **A-06:** posição e tamanho por programa guardados em `~/.local/state/cxos/janelas` (o Hyprland só guarda o tamanho, e só até reiniciar).
- **X-10:** a área de trabalho só pega o teclado depois de um clique nela. Deixada sempre disponível, ela tirava o teclado das janelas só com o ponteiro passando.
- **X-12:** o fundo do login vem desfocado num arquivo; o do bloqueio é desfocado uma vez quando a foto é escolhida (ffmpeg, já presente).
- **D-06:** cópia só de leitura do NTFS para `~/Windows`; senhas e redes Wi-Fi do Windows são cifradas por ele e não vêm.
- **D-08:** só em UEFI; em BIOS o GRUB está no começo do disco e apagar a partição deixaria o computador sem ligar.
- **M-17 / D-34:** relatório em texto no computador, sem nome nem endereços; nada é enviado.

## D56. Pendentes do dono (decisões com custo)
| Item | Opções | Custo | Recomendação |
|---|---|---|---|
| M-04 hibernar com bateria baixa | (a) arquivo de troca do tamanho da memória; (b) não hibernar | (a) ocupa 4 a 16 GB do disco e precisa de teste em PC real; (b) nada | **decidido em 27/12:** só em notebook e depois de teste no PC (D59) |
| M-15 / A-26 canal estável | (a) apontar a base para o arquivo diário do Arch numa data testada; (b) espelho próprio; (c) um canal só | (a) atrasa correções de segurança e usa o arquivo de um jeito que ele não foi feito para; (b) servidor e manutenção; (c) nada | **decidido em 27/12: (c)**, um canal só |
| D-19 OneDrive | (a) cliente comunitário do AUR, empacotado pelo Cx; (b) só o site | (a) mais um pacote para manter e atualizar; (b) sem sincronização | **decidido em 27/12: (b)**, fora da 1.0 |
| D-20 Google Drive | (a) rclone com credencial que você cria no Google; (b) só o site | (a) passos no painel do Google que um usuário comum não faz | **decidido em 27/12: (b)**, fora da 1.0 |
| T-01 fundo animado | (a) manter animado (seu pedido de 25/12); (b) parado de fábrica, como a lista pede | (a) um pouco de placa de vídeo com a área livre; (b) nenhum | **decidido em 27/12: (a)** |
| D-10 entrar com o rosto (P2) | (a) Howdy, do AUR, com câmera infravermelha; (b) não incluir | (a) mais um pacote fora dos repositórios, menos seguro que a senha, só testável em PC; (b) nada | **decidido em 27/12: (b)**, fora da 1.0 |
| D-18 telefone (P2) | (a) KDE Connect, com app no celular; (b) não incluir | (a) bibliotecas do KDE na instalação e portas abertas no firewall; (b) nada | **decidido em 27/12: (b)**, fora da 1.0 |
| M-26 controle dos pais (P1) | (a) escolher, manter e testar um programa de limite de tempo e filtro; (b) fora da 1.0 | (a) um programa novo para manter; (b) só conta sem administrador | **decidido em 27/12: (b)** |
| D-30 pesquisa de hardware (P1) | (a) só o relatório no computador; (b) servidor que recebe dados | (a) nada; (b) servidor e LGPD | **decidido em 27/12: (a)** |

## D57. Kernel de reserva: guardar o anterior (A-23)
- **Opções:** (a) `linux-lts` junto; (b) guardar o kernel anterior a cada atualização; (c) só as cópias do sistema (A-22).
- **Custo:** (a) a ISO (1,92 GiB em 26/12) passaria do limite de 2 GiB por arquivo do GitHub; (b) dois ganchos do pacman e uma entrada própria no menu, mais uns 200 MB no disco; (c) nada, mas não há entrada "kernel anterior".
- **Escolha:** (b). Os arquivos ficam fora de `/boot/vmlinuz-*`, então o GRUB nunca escolhe o anterior sozinho. No instalado, a tecla `k` no menu de inicialização liga por ele.
- **Limite:** até a primeira atualização do kernel não há entrada, e não protege contra um defeito que venha em duas versões seguidas. Para isso, `linux-lts` continua possível depois.

## D58. A instalação de atualizações roda fora da janela dos Ajustes (M-18)
A atualização era um processo da própria página: trocar de seção ou fechar a janela destruía o objeto e
o cano de saída, e o pacman podia parar no meio (atualização parcial). **Escolha:** um objeto único da
interface (`Atualizador.qml`) roda o `pkexec`, com a saída num arquivo, e serve a página, o driver da
NVIDIA e a barra ("Atualizando"). Custo: se a interface reiniciar no meio, a instalação termina, mas o
sinal na barra some. **Recusado:** `systemd-run` como serviço do sistema (sobrevive a tudo, mas muda a
pergunta de senha e a leitura do registro); fica para quando houver atualização automática.
O firmware não mudou: quem grava é o serviço `fwupd`, que não depende da janela (NÃO VERIFICADO em PC real).

## D59. Hibernação em notebook (M-04, 27/12)
Decisão do dono: hibernar só em notebook e depois de teste em PC, usando de 4 a 16 GB do disco.
**Escolha:** uma chave em Ajustes > Energia, **desligada de fábrica** e visível só em notebook com o disco em
btrfs. Ligar usa o arquivo de troca que o instalador já cria (ou faz um do tamanho da memória, de 4 a 16 GB),
acrescenta `resume=` no GRUB e o gancho `resume` no initramfs, e faz a tampa fechada suspender e depois
hibernar. A ação de bateria no fim é a do UPower, que não mudamos. **Limite:** provado só em máquina virtual;
sai do "em teste" depois do roteiro M-04 num notebook.

## D60. Redes Wi-Fi do Windows (D-06, 27/12)
- **Opções:** (a) a pessoa exporta no Windows com `netsh ... key=clear` e o Cx OS importa; (b) decifrar no disco do Windows as senhas guardadas.
- **Custo:** (a) um comando no Windows e arquivos com senha aberta no disco até a pessoa apagar; (b) extrair chaves do sistema do Windows, frágil e perigoso se errado.
- **Escolha:** (a), no mesmo botão que já copia os arquivos. Redes de empresa e de escola ficam de fora.

## D61. Programa do Windows abre num botão (D-21, 27/12)
- **Opções:** (a) instalar o Bottles e a pessoa criar o ambiente e escolher o arquivo dentro dele; (b) o Cx OS criar o ambiente e abrir o arquivo, pelo `bottles-cli`.
- **Custo:** (a) quatro passos num programa que a pessoa não conhece; (b) um script nosso que depende da linha de comando do Bottles.
- **Escolha:** (b). Testado com três programas (Bottles 67.13). O programa ganha acesso à própria pasta (os portáteis gravam nela; com a pasta só para leitura o Notepad++ não abria); solto na pasta pessoal, só lê.

## D62. Digital: bloqueio, sudo e janelas de administrador (D-09, 27/12)
- **Bloqueio:** o dedo é lido em paralelo à senha; cinco dedos errados deixam só a senha até o próximo bloqueio.
- **sudo e janelas de administrador:** `pam_fprintd` só entra quando a pessoa cadastra, e sai quando ela apaga.
- **Ao ligar o computador:** continua a senha. No PAM, o leitor pediria o dedo antes de aceitar a senha digitada (espera de até 30 s) na tela de entrada, e um erro ali impede de entrar. **Recusado** por enquanto; diverge do aceite, que cita o login.
- **Limite:** provado só com o leitor virtual do libfprint.

## D63. Níveis de suporte (seções 10 e 12 da lista de 28/12)
- **Opções:** (a) o relatório "Este computador" calcula o nível a partir do que já lê; (b) um banco de dados de peças baixado ou embutido.
- **Custo:** (a) umas 20 linhas; só reconhece os casos que a lista cita; (b) manter a base, que envelhece.
- **Escolha:** (a). Nível 4 = algo que não funciona (o mesmo vermelho do relatório) e pede uma marca antes de abrir o instalador; não bloqueia. Nível 3 = NVIDIA, duas placas, vídeo não testado, MediaTek MT792x, digital sem suporte. Nível 1 = modelo em `/usr/share/cxos/maquinas-nivel1` (vazia até haver máquina de referência). Computador sem nenhuma placa de som não conta como som sem driver.
- A lista de 28/12 também tirou o antigo D-05 e baixou em um o número dos itens D seguintes; as decisões acima usam a numeração antiga.

## D64. Sons, ícones, widgets e telas (1.1, 28/12)
- **Sons:** vêm desligados; gerados por `design/sons.py` (autoria própria), um `pw-play` por aviso, nada em segundo plano. Cerca de 210 KB.
- **Ícones:** símbolos do Cx OS nos três desenhos da mesma fonte; ícones dos programas Papirus ou os de cada programa (Adwaita). Trocar este último reabre a barra, porque o Qt lê o tema ao abrir.
- **Widgets:** vêm desligados. "Tocando agora" usa o padrão de mídia do sistema (MPRIS); `mpv-mpris` entrou para o reprodutor padrão aparecer. O porta-retrato só lê a pasta Imagens.
- **Tela de entrada:** (a) a tela ler a configuração de quem usa; (b) uma cópia em `/var/lib/cxos`, gravada por um ajudante com `pkexec` que só aceita valores conhecidos. **Escolha:** (b): a tela de entrada roda antes de qualquer pessoa entrar e não deve ler a pasta de ninguém.

## D65. Economia automática na bateria (N-07, lista de 29/12)
- **Opções:** (a) a própria interface troca o perfil pelo `powerprofilesctl` ao cruzar o nível; (b) um serviço do sistema à parte.
- **Custo:** (a) umas 30 linhas, só enquanto a interface roda (ela roda sempre na sessão); (b) um serviço a mais no repouso (T-08).
- **Escolha:** (a). Nível em Ajustes > Energia (10 a 40% ou Nunca; 20% de fábrica). Liga o perfil de economia, tira o vidro e encurta o movimento; na tomada volta o perfil de antes, que fica gravado. Quem escolher Desempenho com a bateria baixa continua nele. Pouca memória livre segue tirando só o vidro e o movimento.

## D66. Criptografia por padrão e chave de recuperação (N-12, lista de 29/12)
- **Opções para a chave:** (a) passo do instalador que acrescenta uma segunda senha ao disco e a mostra numa janela da própria sessão; (b) `systemd-cryptenroll --recovery-key`; (c) mostrar no primeiro login do sistema instalado.
- **Custo:** (a) um módulo Python de umas 60 linhas e uma janela; a chave passa por um arquivo que só quem instala lê, apagado em seguida; (b) só funciona em LUKS2, e o instalador usa LUKS1 porque o GRUB não abre o LUKS2 dele; (c) a lista pede a confirmação antes de concluir.
- **Escolha:** (a). `preCheckEncryption` deixa a criptografia marcada; a chave tem 24 caracteres sem os ambíguos (cerca de 119 bits) e vale em GRUB com teclado dos EUA. No particionamento manual nada vem marcado (é por partição).

## D67. Programa em uso com o computador ocupado (N-01, lista de 29/12)
- **Opções:** (a) o agendador do kernel (EEVDF) como está, com as atualizações e a limpeza de pacotes da interface em prioridade baixa; (b) um serviço que segue a janela em uso e troca o peso dos grupos de processos.
- **Custo:** (a) um ajudante de 2 linhas e a regra do polkit; (b) abrir cada programa num grupo próprio do systemd e um serviço sempre ligado (T-08).
- **Escolha:** (a), medindo antes: `ci/latencia.py` mede da tecla ao quadro desenhado com um programa gastando cada núcleo. (b) só se a medição, na VM ou num PC, passar de 50 ms.

## D68. Aviso de atualização (escolha do dono, 29/12: "Aviso opcional")
- **Opções:** (a) opção desligada de fábrica que procura uma vez por dia e avisa; (b) só quando a pessoa clica; (c) aviso diário ligado de fábrica.
- **Custo:** (a) um temporizador na interface; (b) a pessoa pode não saber de correções de segurança; (c) o computador acessa os servidores sozinho, contra o T-05.
- **Escolha:** (a). Ligado, roda o mesmo `checkupdates` do botão (sem senha, sem instalar). Programas do Flatpak não entram, como no botão.

## D69. Programas minimizados pausados (N-04, lista de 29/12)
- **Opções:** (a) `cgroup.freeze` por um escopo do systemd do usuário, com o kernel levando a memória ao zram (`memory.reclaim`); (b) SIGSTOP na árvore de processos; (c) só zram, sem pausar.
- **Correção (29/12):** o cgroup v2 não transfere a memória já usada quando um processo muda de grupo, então juntar o programa num escopo na hora da pausa não libera quase nada. Com a opção ligada, o menu e a barra passam a abrir cada programa no próprio escopo (`systemd-run --user --scope`); quem foi aberto de outro jeito só para.
- **Custo:** (a) um serviço em Python ligado só com a opção; (b) perde filhos criados no meio e aparece como "parado" para o programa pai; (c) não atende o item.
- **Escolha:** (a), **desligado de fábrica**: pausado, o programa não recebe mensagens nem avisos, e isso surpreende quem não pediu. Acorda ao voltar a janela, ao fechar pela barra e com qualquer chamada D-Bus que abra ou controle o programa (senão "abrir de novo" travaria nos programas de instância única, como Firefox e Arquivos). Não pausa terminal, som, leitura e gravação em andamento nem o dono da área de transferência.

## D70. Sistema base somente leitura (N-11, lista de 29/12; premissa verificada)
- **Verificação:** não há imagem imutável com o pacman e os pacotes oficiais (o A/B do SteamOS pede imagens próprias). Aplicar só ao `/usr`: `/etc` e `/var` precisam de escrita, e os programas do Flatpak ficam em `/var`.
- **Opções:** (a) `/usr` montado somente leitura por cima de si mesmo, aberto só pelo pacman; (b) raiz inteira somente leitura com `overlayfs` (mudanças somem ao reiniciar); (c) imagem imutável própria.
- **Custo:** (a) um serviço e um porteiro do pacman; um `sudo /usr/bin/pacman` direto falha; (b) quebra atualização e configurações; (c) deixar de usar os pacotes oficiais.
- **Escolha:** (a). Protege de escrita acidental e de programas sem administrador; quem é administrador pode reabrir (`cxos.usr=rw` no kernel ou remontando). Não é proteção contra invasor com senha.

## D71. Atualização em segundo plano e volta (N-15, lista de 29/12; premissa verificada)
- **Verificação:** o Arch não tem partições A/B; o caminho realista é cópia (snapshot) antes e volta pela cópia.
- **Como fica:** a atualização roda com a pessoa usando o computador (fechar os Ajustes não corta), em prioridade baixa; o `snap-pac` copia o sistema antes; reiniciar é uma partida comum, sem instalar nada nela; a volta é pelo menu de inicialização (A-22, testada na ISO).
- **Diferença para o A/B:** os arquivos mudam no sistema em uso, e não num segundo sistema. Um programa aberto durante a atualização pode precisar ser reaberto, e um corte de energia no meio exige voltar pela cópia.

## D72. Integridade dos arquivos e do disco (N-14, lista de 29/12)
- **Opções:** (a) botão em Ajustes > Armazenamento: `pacman -Qkk` em `/usr` e `btrfs scrub`; (b) conferência automática periódica; (c) dm-verity (imagem imutável).
- **Custo:** (a) pede a senha e demora alguns minutos; (b) trabalho de disco sem ninguém pedir (M-02); (c) deixa de usar os pacotes oficiais.
- **Escolha:** (a). Com o `/usr` somente leitura (D70), mudança nele fora de uma instalação é defeito de disco ou ato de administrador.

## D73. Correções de segurança (N-16, lista de 29/12)
- **Premissa que não bate:** o Arch não permite instalar só algumas atualizações (instalação parcial não é suportada), então "aplicar só as de segurança" não é seguro.
- **Opções:** (a) marcar e avisar quais atualizações corrigem falhas (`arch-audit`, lista pública do Arch), aplicar com o resto e registrar; (b) instalar só elas (quebra o sistema).
- **Escolha:** (a). O registro fica em `/var/log/cxos-seguranca.log`.

## D74. Monitor de memória com ação (N-06, lista de 29/12)
- **Escolha:** em Ajustes > Desempenho, os programas que mais usam memória e têm janela ganham "Fechar", que pede confirmação e fecha como o X da janela (o programa pergunta se há algo a salvar). Nada é encerrado à força. "Pausar" é a opção do alto da página (N-04) e o aviso de pouca memória já existe (N-07).

## D75. Consumo por programa em 7 dias (N-09, lista de 29/12)
- **Opções:** (a) a interface anota de 5 em 5 minutos o tempo de processador de cada programa; (b) um serviço com contadores do kernel (cgroups por programa); (c) medir energia por programa (não há medida confiável por processo).
- **Custo:** (a) um comando curto a cada 5 minutos; programas que abrem e fecham entre duas anotações não entram; (b) cada programa precisaria de um grupo próprio; (c) número inventado.
- **Escolha:** (a). Mostra "tempo de processador", não "bateria", porque é o que se mede.

## D76. Atualizar por pasta ou rede local (N-17): parado
- **Contradição:** sem assinatura nos pacotes do próprio Cx OS, aceitar uma pasta da rede deixaria quem escreve nela virar administrador; aceitar só os pacotes assinados do Arch deixa a atualização pela metade (o Cx OS exige a versão exata do Hyprland).
- **Alternativa proposta:** primeiro assinar os pacotes do Cx OS (a chave é sua; o projeto não guarda chaves). Com isso, a pasta vira um repositório local completo, com conferência de assinatura.

## D77. NPU (N-02, lista de 29/12; verificado em 29/12)
- **Verificação:** o Arch oficial tem o driver de usuário da NPU da Intel (`intel-npu-driver`, repositório extra); para a da AMD (XDNA) só há o driver do kernel, e a parte de usuário não está nos repositórios oficiais. Nenhum programa do Cx OS usa NPU, e recursos de IA ficam fora da 1.0 (seção 9).
- **Escolha:** FORA DO ESCOPO da 1.0; nada instalado.

## D78. Nada de celular (seção 8 da lista de 29/12; decisão do dono em 29/12)
- **Pedido:** esquecer completamente a parte de adicionar qualquer coisa de celular.
- **Escolha:** modo celular (8.1), app complementar ou KDE Connect (8.3) e o resto da seção 8 ficam FORA DO ESCOPO, também se a lista for reenviada. O que tinha sido começado do 8.1 não foi enviado ao repositório e foi apagado.
