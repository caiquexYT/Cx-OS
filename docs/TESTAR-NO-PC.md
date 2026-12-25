# Testar o Cx OS no seu computador

Sem terminal. Primeiro pelo pendrive, **sem instalar**: nada é gravado no computador. O Cx OS só foi testado em máquina virtual; o seu teste é o primeiro em computador de verdade.

## Antes
1. Copie seus arquivos importantes para outro lugar (HD externo ou nuvem). Faça isso mesmo que só vá testar.
2. Separe um pendrive de 4 GB ou mais. Tudo nele será apagado.
3. Se o Windows usa BitLocker, suspenda a proteção antes de mexer na BIOS e guarde a chave de recuperação.

## 1. Pegar o Cx OS
O arquivo `cxos-….iso` (cerca de 2 GB) ainda não está publicado.

## 2. Gravar no pendrive (no Windows)
Abra o [Rufus](https://rufus.ie/), escolha o pendrive, selecione o arquivo `.iso` e toque em **Iniciar**. Se o Rufus perguntar o modo, escolha **Imagem DD**.

## 3. Ligar pelo pendrive
Desligue o **Secure Boot** na BIOS (o Cx OS ainda não é assinado; o menu costuma se chamar *Security* ou *Boot*). Depois, com o pendrive ligado no computador, ligue e aperte a tecla do menu de inicialização:

| Marca | Tecla | Fonte |
|---|---|---|
| Dell | F12 ao ligar | [manual Latitude](https://www.dell.com/support/manuals/en-us/latitude-14-7420-2-in-1-laptop/latitude_7420_sm/f12-one-time-boot-menu?guid=guid-71da763a-3f2f-4021-8ef7-3e50da009c74&lang=en-us) |
| HP | Esc ao ligar e depois F9 | [fórum da HP](https://h30434.www3.hp.com/t5/Desktop-Boot-and-Lockup/How-do-I-boot-from-a-USB-drive/td-p/8591255) (resposta de usuário) |
| Acer | F12 ao ligar; se nada acontecer, F2 > Main > F12 Boot Menu > Enabled | [Acer](https://community.acer.com/en/kb/articles/563-why-cant-i-get-the-f12-boot-menu-to-work-on-my-notebook-or-netbook) |
| ASUS notebook | segure Esc e aperte o botão de ligar | [ASUS](https://www.asus.com/support/faq/1013017/) |
| ASUS desktop | entre na BIOS e aperte F8 | [ASUS](https://www.asus.com/support/faq/1013017/) |
| Lenovo ThinkPad | F1 entra na BIOS; lá, em *Startup*, ponha o pendrive em primeiro | [manual](https://download.lenovo.com/pccbbs/mobiles_pdf/x1_carbon_gen13_ug_en.pdf) |

Outras marcas: procure "menu de inicialização" e o modelo do computador no site do fabricante.

## 4. Testar sem instalar (cerca de 20 minutos)
Para cada item, anote **funciona**, **funciona com ajuste** ou **não funciona**.

1. Toque em **Instalar** (faixa do topo) só para ler **Este computador**: tire uma foto e feche o instalador.
2. Wi-Fi: botão da rede na barra, escolher a sua e digitar a senha.
3. Som e vídeo num site; volume e brilho pelas teclas.
4. Câmera e microfone num site de chamada.
5. Touchpad: tocar, rolar com dois dedos.
6. Fechar a tampa e abrir: voltou?
7. Pendrive ou cartão: abrir em Arquivos e copiar um arquivo.
8. Fone Bluetooth e impressora, se tiver.

## 5. Instalar, se quiser
1. No Windows, antes: desligue a **Inicialização Rápida** nas opções de energia.
2. No instalador, para **manter o Windows**, escolha **Instalar ao lado** (só testado com um Windows simulado). **Apagar tudo** pede o nome do disco antes de começar.
3. Depois de instalado: Ajustes > Atualizações > **Procurar**.

## 6. Mandar o resultado
```
Computador (marca e modelo):     Processador e memória:
Vídeo:                           BIOS ou UEFI:
Resultado "Este computador":
Itens 1 a 8:
O que deu errado, e o que você estava fazendo:
```
