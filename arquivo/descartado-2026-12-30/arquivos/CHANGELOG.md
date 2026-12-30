# Mudanças

## 0.1.0 (em desenvolvimento)

**Atenção, o que pode mudar para você:** o menu de inicialização ficou mais curto (sem entradas internas da placa-mãe) e ganhou "Cx OS com o kernel anterior" depois da primeira atualização do kernel. No instalador, a criptografia do disco passa a vir marcada. A pasta do sistema (/usr) passa a ficar somente leitura; instalar e atualizar pelo Cx OS ou por "sudo pacman" continua igual.

- Atualizações: mostra quais corrigem falhas de segurança e registra as aplicadas em /var/log/cxos-seguranca.log.
- Ajustes > Armazenamento: "Arquivos do sistema > Conferir" acha arquivo corrompido ou erro de disco.
- Super+Shift+T também lê código QR. Novos programas: gravador de voz, calendário, relógio e galeria de fotos (Shotwell).
- Correção: as boas-vindas fechadas no X voltavam a cada vez que você entrava.
- Correção: "menos movimento" agora vale também para os programas, não só para a interface.
- Ajustes > Desempenho: os programas que mais usaram o processador nos últimos 7 dias (fica só no computador).
- Ajustes > Desempenho: botão "Fechar" (com confirmação) nos programas que mais usam memória.
- Ajustes > Desempenho: "Pausar programas minimizados" (desligado de fábrica). Voltam como estavam; enquanto pausados, não recebem mensagens.
- Ajustes > Atualizações: opção "Avisar quando houver atualização" (desligada de fábrica). Ligada, procura uma vez por dia e só avisa.
- O instalador mostra uma chave de recuperação do disco criptografado e espera você confirmar que anotou.

- Novo no painel de modelos (Super+C): sons do sistema (vêm desligados; dois conjuntos, um por momento), estilo dos ícones, widgets de calendário, "tocando agora" e porta-retrato, mensagem na tela de bloqueio.
- A tela de entrada (quando o computador liga) pode usar o fundo, a hora, a data e a mensagem do bloqueio; pede a senha de administrador.
- Correção: os arquivos abertos há pouco não apareciam em "Recentes", no menu Iniciar.
- Correção: no Super+C, a altura da barra de título aplicava a escolha anterior.
- Correção: o tamanho do ponteiro mudado no Super+C (ou restaurado em Acessibilidade) não era gravado para o próximo início.
- A economia automática na bateria tem o nível escolhido em Ajustes > Energia e passa a usar o perfil de economia do computador.
- "Este computador" diz o nível de suporte (1 a 4) e avisa antes de instalar num computador não suportado.
- A medição gravada em Ajustes > Desempenho traz o tempo para ligar.
- Tudo se usa só com o teclado: barra, menu, avisos, configurações rápidas e histórico de copiar, com o item escolhido sempre marcado.
- Sinais na barra quando um programa está abrindo, quando há atualização em andamento, modo avião ou som desligado; aviso de disco cheio ou com defeito.
- A atualização continua mesmo se você fechar a janela dos Ajustes.
- Redes Wi-Fi exportadas do Windows entram junto com os arquivos.
- Programa do Windows (.exe): um botão "Abrir" faz tudo, inclusive a preparação da primeira vez.
- Leitor de digital: cadastre em Ajustes > Contas para destravar a tela e confirmar ações de administrador.
- Em notebook, dá para ligar a hibernação (em teste) em Ajustes > Energia.
- Trocar entre programas com Alt+Tab, monitor que sai e volta, tela cheia e foco: corrigidos e testados.
- Programas do Windows: os menus abrem onde devem, e o ícone deles fica na barra em vez de solto na tela.
- Trazer arquivos e favoritos do Windows, voltar ao Windows (remover o Cx OS) e reparar a inicialização.
- Botão para o driver oficial da NVIDIA; aviso de disco com defeito; texto dos apps até 200%.
- Janelas flutuantes lembram o lugar; Super+Alt+E troca o modo de energia.
- Papéis de parede novos e tela "O que é normal" nas boas-vindas.
- Visual preto e minimalista com o símbolo Órbita; o tema claro continua nos Ajustes.
- Fundo de ondas animado, quase preto, com o dia e a hora à parte; o botão direito neles abre as opções.
- Widgets Notas e Uso do computador na área de trabalho e opções da tela de bloqueio.
- Modelos visuais (Super+C): tela de escolher (Escuro, Claro e os seus, com menu "...") e editor ao lado; exportar e importar. Fotos da pasta Imagens voltam a aparecer no papel de parede.
- Os atalhos do Windows 11 (veja docs/ATALHOS.md), menu rápido (Super+X) e teclas de volume, brilho e música.
- Central de avisos com calendário, configurações rápidas, histórico de copiar, captura de área, miniaturas na barra.
- Ajustes visuais com presets, desfazer, exportar e importar; busca do menu acha arquivos, ajustes e contas.
- Antes de cada mudança o sistema é copiado; dá para voltar pelos Ajustes ou pelo menu de inicialização.
- Antes de instalar, o relatório "Este computador". Impressoras de rede e USB, leitor de tela e ajuda para programas do Windows.
- Captura e gravação de tela como no Windows: área, forma livre, janela e tela; gravar com som e microfone; editor, texto da imagem, painel Super+G.
- Atualizações por um endereço próprio no GitHub.
- Área de trabalho com barra de tarefas no estilo Windows, menu com busca, Alt+Tab, encaixe de janelas e várias áreas de trabalho.
- Ajustes com 25 telas, boas-vindas, tela de entrada e bloqueio.
- Instalador gráfico que só apaga um disco depois que a pessoa digita o nome dele.
- Tela Desempenho e memória comprimida para computadores com pouca memória.
- Interface derivada do Caelestia shell (GPL-3.0); veja shell/MODIFICACOES.md e LICENCAS.md.

Problemas e limites: PROBLEMAS-CONHECIDOS.md.
