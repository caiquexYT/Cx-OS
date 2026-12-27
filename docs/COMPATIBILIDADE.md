# Compatibilidade: matriz e roteiro de teste em computador real

Os testes em máquina real são feitos pelo dono do projeto (documento mestre, regra 2). Nenhum computador real foi testado até agora.

## Matriz

| Data | Versão | Modelo | Processador | Vídeo | Wi-Fi | Bluetooth | RAM | Tela | Resultado |
|---|---|---|---|---|---|---|---|---|---|
| | | | | | | | | | |

Passo a passo para quem vai testar: [TESTAR-NO-PC.md](TESTAR-NO-PC.md). Itens que só o computador real prova: [ROTEIROS-PC.md](ROTEIROS-PC.md).

## Documentos do Office

O LibreOffice abre e salva .docx, .xlsx e .pptx (abertura conferida em máquina virtual). **Não comparamos lado a lado com o Microsoft Office**, que não temos; a lista abaixo é a da ajuda do LibreOffice sobre o que pode mudar na conversão ([About Converting Microsoft Office Documents](https://help.libreoffice.org/latest/mk/text/shared/guide/ms_import_export_limitations.html)).

| Arquivo | O que pode mudar | Exemplo |
|---|---|---|
| Word | controle de alterações, formulários e controles, índices, tabelas, molduras e colunas, links e marcadores, WordArt, texto animado | um contrato com revisões ou um formulário para preencher |
| Excel | tabelas dinâmicas, tipos novos de gráfico, formatação condicional, algumas funções, controles de formulário | uma planilha de controle com tabela dinâmica |
| PowerPoint | formas automáticas, espaçamento de texto, fundo do slide mestre, objetos agrupados, alguns efeitos de mídia | uma apresentação com o modelo da empresa |

- **Macros (VBA):** o LibreOffice não roda todas; algumas de Excel rodam se a opção estiver ligada.
- **Arquivos com senha:** abre os protegidos com AES128; outros tipos de proteção, não.
- **Fontes:** as da Microsoft não vêm. Carlito, Caladea e Liberation têm as mesmas medidas de Calibri, Cambria, Arial e Times New Roman, então as linhas quebram no mesmo lugar.
- Antes de enviar um documento importante, confira no Office ou na versão web.

**Adobe:** os programas não rodam. Para tarefas simples há o Photopea no navegador e o GIMP ou o Inkscape pela Loja; arquivos .psd e .ai podem abrir com diferenças.

## Programas do Windows
Ao abrir um .exe ou .msi, o Cx OS explica o que pode falhar e, no botão **Abrir**, instala o Bottles (Wine, do Flathub) na primeira vez, cria o ambiente "cx" e abre o programa. Três programas gratuitos, testados em 27/12 com o mesmo script do botão e o Bottles 67.13, em máquina virtual Ubuntu com tela virtual (sem placa de vídeo):

| Programa | Resultado |
|---|---|
| Notepad++ 8.9.9.1 (portátil) | abre |
| 7-Zip 26.06 | instala e o gerenciador abre |
| WinMerge 2.16.60.2 | instala e abre |

No Cx OS instalado (máquina virtual, 27/12), os três também abriram pela janela "Programa do Windows": o Notepad++ na tela e os instaladores do 7-Zip e do WinMerge (junto do WinMerge aparece uma janela branca a mais).

Isso não vale para qualquer programa. Jogos com proteção contra trapaça no sistema, Office, Adobe e drivers de aparelhos continuam sem promessa.

## Leitor de digital
O Cx OS usa o fprintd/libfprint; a lista de sensores aceitos é a [do projeto libfprint](https://fprint.freedesktop.org/supported-devices.html). Cadastro em **Ajustes > Contas > Digital**: vale para destravar a tela, no `sudo` e nas janelas de administrador. Ao ligar o computador, a senha continua sendo pedida. O relatório "Este computador" avisa quando há um leitor sem suporte. Nenhum sensor real foi testado.

## Peças com histórico de problema
| Peça | Driver no kernel | Situação |
|---|---|---|
| Wi-Fi MediaTek MT7921, MT7922, MT7925 | mt7921e / mt7925e, firmware incluído | não testado (A-16) |
| Wi-Fi Realtek (RTL8852 e outros) | rtw88 / rtw89, firmware incluído | não testado (A-16) |
| NVIDIA GTX 16 e RTX | nouveau, ou nvidia-open pelo botão | não testado (D-12) |
| Impressoras HP | CUPS sem driver (IPP); HPLIP não vem | não testado (A-13) |

## Roteiro (cerca de 30 minutos)
Para cada item, anote **funciona**, **funciona com ajuste** (diga qual) ou **não funciona**.

1. Ligar pelo pendrive; o botão Instalar mostra "Este computador": anote o veredito e as linhas.
2. Sessão ao vivo: Wi-Fi, som, vídeo num site, câmera e microfone numa chamada pelo navegador.
3. Instalar (anote o modo: apagar, ao lado, manual) e ligar pelo disco.
4. Brilho, volume pelas teclas, touchpad (tocar, rolar, três dedos).
5. Fechar a tampa, abrir: voltou? Pediu a senha?
6. Monitor externo, pendrive USB, cartão de memória (FAT, exFAT, NTFS).
7. Impressora (USB ou rede): imprimir uma página.
8. Bluetooth: parear um fone.
9. Atualizar pela tela de Ajustes e voltar a uma cópia anterior.
10. Ajustes > Desempenho > Gravar 1 hora, com uso leve; mande o arquivo.

## Formulário
```
Versão do Cx OS:            Data:
Computador (modelo):        Processador:         Memória:
Vídeo:                      Disco (SSD ou HD):   BIOS ou UEFI:
Resultado "Este computador":
Itens 1 a 10:
Problemas, com o que você estava fazendo:
```
