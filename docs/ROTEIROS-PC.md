# Testes que só um computador real prova

A máquina virtual não tem dock, placa NVIDIA, Wi-Fi, Bluetooth, digital, impressora, bateria nem BitLocker de verdade. Estes itens da lista mestre ficam **PENDENTE DE HARDWARE** até alguém rodar o roteiro e preencher o formulário.

## Antes de qualquer teste

1. Se o computador tem Windows com BitLocker (ou "Criptografia do dispositivo"), **guarde a chave de recuperação de 48 dígitos fora deste computador** (impressa, em outro aparelho ou conferida na sua conta Microsoft). Sem ela o acesso aos arquivos pode se perder. Não envie a chave a ninguém.
2. Guarde uma cópia dos seus arquivos em outro disco.
3. Testar pelo pendrive não muda nada no computador. Instalar muda: faça primeiro num computador que possa ser apagado.

## Formulário (um por computador)

| Campo | Resposta |
|---|---|
| Fabricante e modelo | |
| Processador | |
| Placa(s) de vídeo | |
| Memória | |
| Placa de Wi-Fi e Bluetooth (nome do chip) | |
| Inicialização (UEFI ou BIOS) | |
| Data e versão do Cx OS testada | |

O relatório "Este computador" (botão **Instalar**, no pendrive) mostra quase tudo isso: tire uma captura.

## Roteiros

Em cada um, anote **passou**, **falhou** (com o que aconteceu) ou **não dá para testar**.

| ID | O que fazer | Passa se |
|---|---|---|
| A-04 | Com dock e até 3 monitores: suspenda e acorde 10 vezes. Depois ligue com os monitores conectados e, em outra vez, conecte só depois de ligar | As telas voltam nas 10 vezes e nos dois jeitos de ligar |
| A-08 | Instale o Discord e o Steam pela Loja (ou outros apps com ícone perto do relógio) e um programa do Windows: entre, depois reinicie o computador | Os ícones aparecem depois de ligar |
| A-09 | Em um PC Intel e um AMD: abra o Chromium e um app de conversa e use por 10 minutos | Sem piscar nem travar |
| A-10 | Notebook com Intel e NVIDIA, driver da NVIDIA instalado: ligue e abra um app Electron (por exemplo, o Discord) | Abre em até 10 segundos |
| M-04 | Notebook, instalado com "Apagar o disco": Ajustes > Energia > ligar "Hibernar quando a bateria estiver no fim" e reiniciar. Com um texto aberto, no Terminal: `systemctl hibernate`; ligue de novo. Depois deixe a bateria chegar ao fim com o texto aberto | O computador desliga e volta com o texto como estava, nas duas vezes |
| A-11 | No notebook com NVIDIA, com a hibernação do M-04 ligada: hibernar e voltar 5 vezes | Volta nas 5 |
| A-19 | Windows 11 com BitLocker: **chave salva fora do PC primeiro**. Instale ao lado; depois ligue o Windows pelo menu do Cx OS | O instalador avisa e não mexe no volume sem confirmação; anote se o Windows pediu a chave |
| A-12 | Mesmo notebook parado por 10 minutos: anote o processador e a temperatura em Ajustes > Desempenho | Sem uso alto sem motivo |
| A-13 | Impressora HP: imprima uma página de texto e uma com imagem, pela rede e por USB | As duas saem certas; anote qual caminho funcionou |
| A-15 | Segure um clique no touchpad e arraste até a borda | Anote se o arrasto continua ou para |
| A-16 | Wi-Fi MediaTek ou Realtek: suspenda e acorde 20 vezes, navegando entre uma e outra | O Wi-Fi volta nas 20 |
| M-03 | Na bateria, em cada modo de energia, use 30 minutos e anote a queda em % | O modo de economia gasta menos |
| M-06 | ThinkPad, Dell ou Framework: Ajustes > Energia > Parar de carregar em 80% | A bateria para de carregar no limite |
| M-07 | Em Ajustes > Mouse, faça cada gesto de três e quatro dedos | Cada um faz o que está escrito |
| M-08 | Impressora de rede e USB que também digitalizam: imprima e digitalize nas duas | Imprime e digitaliza |
| M-20 | Teclado brasileiro físico (e um externo): digite á é ã ç ? / e os atalhos Super+E e Alt+Tab | Tudo sai certo |
| M-23 | Filme em câmera lenta uma tecla sendo apertada e a letra surgindo; digite por uma hora e filme de novo | O atraso não cresce |
| M-24 | Monitor 4K: troque tema claro/escuro e papel de parede 5 vezes | Sem piscar nem travar |
| M-01/M-02 | Só nas máquinas de nível 1: meça o tempo para ligar e 1 hora parado como em [MEDICAO.md](MEDICAO.md) | Os arquivos das medições chegam; a primeira vira a linha de base |
| Nível | No pendrive, clique em **Instalar** e anote o nível que o relatório mostra | O nível bate com a tabela de [HARDWARE.md](../HARDWARE.md) |
| D-01 | Computador com Windows 11, BitLocker e Inicialização Rápida ligada: abra o instalador | Avisa dos dois e só avança depois da sua confirmação; escolher o disco pede o nome dele |
| D-03 | Depois de instalado ao lado: Super+X > Reiniciar no Windows | Entra direto no Windows; anote se ele pediu a chave do BitLocker |
| D-05/D-06 | No dual boot: Ajustes > Armazenamento > Copiar | Documentos e favoritos aparecem na pasta Windows |
| D-08 | Notebook com leitor: Ajustes > Contas > Digital > Cadastrar. Depois Super+L e encoste o dedo (e, em outra vez, um dedo não cadastrado) | Destrava com o dedo cadastrado e não com o outro; a senha continua funcionando. Anote o modelo |
| D-10 | Dock e SSD: Ajustes > Atualizações > Procurar firmware | Atualiza ou diz que não há |
| D-11 | Placa GTX 16 ou RTX: Ajustes > Sistema > Driver da NVIDIA > Instalar; reinicie | A tela volta; anote o que Ajustes mostra |
| D-20 | Abra 3 programas do Windows que você usa (dê dois cliques no .exe e em **Abrir**) | Anote, para cada um, se abre e o que falha |
| D-22 / M-09 | Zoom, Teams, Meet, Discord e OBS: reunião de teste compartilhando a tela e uma janela | Os outros veem; anote versão e data |
| D-25 | Certificado A1: siga o guia de certificado digital e entre num site que o peça | O site aceita |
| D-26 | Com sua conta, entre no banco e no gov.br pelo Firefox; se quiser testar pagamento, um PIX de R$ 0,01 para você mesmo. **Não anote senhas, chaves nem saldos** | Entra e conclui |
| A-25 | Deixe a bateria chegar a 15% e a 7% | O aviso aparece com texto calmo |
| D-24 | Monitor HDR | HDR só nele; monitores comuns não mudam |
| T-07 | Notebook com dock: suspenda por 8 horas | Anote a bateria antes e depois |

## Notch

O notch só foi testado em máquina virtual, com carregador e monitores de mentira. Faça num computador de verdade e anote **passou**, **falhou** (o que aconteceu, com foto da tela) ou **não dá para testar**.

| ID | O que fazer | Passa se |
|---|---|---|
| NT-01 | Maximize uma janela e olhe o alto da tela | A tira do notch aparece e a janela não fica embaixo dela |
| NT-02 | Passe o mouse no alto, no meio; depois aperte Super + J, setas, Enter e Esc | Abre, anda pelos botões e fecha |
| F-01 | Toque música no navegador e num programa de música; use anterior, pausar e próxima | Título aparece; os botões obedecem. Capa só quando o programa a guarda no computador |
| F-02 | Notebook: ligue e tire o carregador 5 vezes | Aparece com a porcentagem certa e some sozinho |
| F-03 | Super + Alt + R para gravar a tela; pare pelo botão do notch. Depois grave áudio num programa e compartilhe a tela numa reunião de teste | O indicador aparece em cada caso e o botão de parar funciona |
| F-04 | Deixe o disco com menos de 5% livre, ou use um programa que mande aviso urgente; bloqueie a tela com o aviso aberto | Aparece no notch; bloqueado, só o nome do app |
| N-03 | Ligue um monitor externo; em Ajustes > Notch troque a tela principal e ligue nas duas | O notch vai para a tela escolhida |
| N-04 | Só notebook com a câmera dentro da tela: Ajustes > Notch > Posição > Em volta do recorte, e acerte largura e altura | O notch cobre o recorte e o conteúdo aberto fica abaixo dele; no monitor externo continua a barra |
| D-01 | Ajustes > Desempenho: anote o processador com o computador parado, com o notch ligado e desligado | Mesma faixa |

## Como mandar o resultado

Mande o formulário, os resultados e as capturas. Para problemas de desempenho ou calor: Ajustes > Desempenho > gravar medição (o arquivo fica em Documentos).

## Revisão por alguém de fora (M-16, M-25, X-14)

Peça a uma pessoa que não conhece o projeto para usar o computador por 20 minutos e preencher:

| Pergunta | Resposta |
|---|---|
| Alguma frase das telas de boas-vindas ou dos Ajustes não fez sentido? Qual? | |
| As notas de versão (CHANGELOG.md) deixam claro o que mudou? | |
| O que você tentou fazer e não achou? | |
