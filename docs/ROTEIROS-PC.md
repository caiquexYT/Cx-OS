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
| A-10 | Notebook com Intel e NVIDIA, driver da NVIDIA instalado: ligue e abra um app Electron (por exemplo, o Discord) | Abre em até 10 segundos |
| A-11 | Mesmo notebook: hibernar e voltar 5 vezes. **Ainda não dá:** o Cx OS não configura hibernação (M-04) | Volta nas 5 |
| A-12 | Mesmo notebook parado por 10 minutos: anote o processador e a temperatura em Ajustes > Desempenho | Sem uso alto sem motivo |
| A-13 | Impressora HP: imprima uma página de texto e uma com imagem, pela rede e por USB | As duas saem certas; anote qual caminho funcionou |
| A-15 | Segure um clique no touchpad e arraste até a borda | Anote se o arrasto continua ou para |
| A-16 | Wi-Fi MediaTek ou Realtek: suspenda e acorde 20 vezes, navegando entre uma e outra | O Wi-Fi volta nas 20 |
| M-06 | ThinkPad, Dell ou Framework: Ajustes > Energia > Parar de carregar em 80% | A bateria para de carregar no limite |
| M-07 | Em Ajustes > Mouse, faça cada gesto de três e quatro dedos | Cada um faz o que está escrito |
| M-08 | Impressora de rede e USB que também digitalizam: imprima e digitalize nas duas | Imprime e digitaliza |
| M-20 | Teclado brasileiro físico (e um externo): digite á é ã ç ? / e os atalhos Super+E e Alt+Tab | Tudo sai certo |
| D-01 | Computador com Windows 11, BitLocker e Inicialização Rápida ligada: abra o instalador | Avisa dos dois e só avança depois da sua confirmação; escolher o disco pede o nome dele |
| D-03 | Depois de instalado ao lado: Super+X > Reiniciar no Windows | Entra direto no Windows; anote se ele pediu a chave do BitLocker |
| D-09 | Leitor de digital. **Ainda não há** entrada por digital | |
| D-11 | Dock e SSD: Ajustes > Atualizações > Procurar firmware | Atualiza ou diz que não há |
| D-25 | Monitor HDR | HDR só nele; monitores comuns não mudam |
| T-07 | Notebook com dock: suspenda por 8 horas | Anote a bateria antes e depois |

## Como mandar o resultado

Mande o formulário, os resultados e as capturas. Para problemas de desempenho ou calor: Ajustes > Desempenho > gravar medição (o arquivo fica em Documentos).
