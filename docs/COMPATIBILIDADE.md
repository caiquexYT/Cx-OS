# Compatibilidade: matriz e roteiro de teste em computador real

Os testes em máquina real são feitos pelo dono do projeto (documento mestre, regra 2). Nenhum computador real foi testado até agora.

## Matriz

| Data | Versão | Modelo | Processador | Vídeo | Wi-Fi | Bluetooth | RAM | Tela | Resultado |
|---|---|---|---|---|---|---|---|---|---|
| | | | | | | | | | |

Passo a passo para quem vai testar: [TESTAR-NO-PC.md](TESTAR-NO-PC.md). Itens que só o computador real prova: [ROTEIROS-PC.md](ROTEIROS-PC.md).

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
