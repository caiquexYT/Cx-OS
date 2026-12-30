# Cx OS: guia de uso

Veio do Windows? Veja [onde está cada coisa](VEIO-DO-WINDOWS.md), [jogos](JOGOS.md), [certificado digital](CERTIFICADO-DIGITAL.md), [limitações](../PROBLEMAS-CONHECIDOS.md), [compatibilidade](COMPATIBILIDADE.md), [acessibilidade](ACESSIBILIDADE.md), [privacidade](../PRIVACY.md), [licenças](../LICENCAS.md) e [suporte](SUPORTE.md).

Sem terminal: tudo se faz pelas telas. Para experimentar pelo pendrive antes de instalar, veja [Testar no seu computador](TESTAR-NO-PC.md). O que não foi testado está marcado em [limitações](../PROBLEMAS-CONHECIDOS.md).

## Antes de instalar
1. Guarde uma cópia dos seus arquivos em outro lugar.
2. No Windows: desligue a Inicialização Rápida e, se o disco tiver BitLocker, suspenda a proteção.
3. Na BIOS/UEFI, **desligue o Secure Boot** (o Cx OS ainda não é assinado). Costuma-se entrar na BIOS apertando Del ou F2 logo ao ligar; a tecla e o nome do menu mudam com o fabricante (confira o manual).
4. Grave a imagem num pendrive (por exemplo, com o Rufus ou o balenaEtcher) e ligue o computador por ele.

## Instalar
No pendrive dá para usar o Cx OS sem instalar. O botão **Instalar**, na faixa do topo, mostra primeiro o que vai funcionar neste computador. O instalador pergunta idioma, teclado, disco (apagar tudo, ao lado do Windows ou manual), nome e senha, e só mexe no disco depois que você digita o nome dele.

**Disco criptografado.** A opção vem marcada: sem a senha do disco, ninguém lê seus arquivos. No fim da instalação aparece uma **chave de recuperação** (seis grupos de letras e números). Anote num papel e guarde fora do computador: se você esquecer a senha, digite a chave, com os hífens, quando o computador pedir a senha do disco. Ela não é enviada nem guardada em lugar nenhum; sem a senha e sem a chave, os arquivos não voltam. No particionamento manual a criptografia se marca em cada partição. Quem desmarcar liga sem senha do disco.

## Primeiros passos
- **Menu Cx** (botão do símbolo ou tecla do Windows): abre apps e acha arquivos, ajustes e contas.
- **Modelos visuais** (Super+C): clique num modelo para usar. O "+" cria o seu; os três pontos dele editam, clonam, renomeiam, exportam e excluem. No editor você muda cores, fundo, widgets, tela de bloqueio, barra, janelas e letras, vendo na hora.
- **Os atalhos são os do Windows**: Super+E arquivos, Super+I Ajustes, Super+A configurações rápidas, Super+X sair e desligar, Alt+Tab, Super+setas. A lista completa está em [ATALHOS.md](ATALHOS.md) e em Ajustes > Atalhos.
- **Dia e hora na área de trabalho**: arraste para mudar de lugar; o botão direito neles abre as opções (o que aparece, letras, tamanho, cor, travar). O mesmo está em Ajustes > Aparência.

## Tirar o Cx OS
Se o Cx OS foi instalado ao lado do Windows: ligue pelo pendrive, abra **Reparar inicialização** e, embaixo, confirme digitando o nome do disco. A partição do Cx OS é apagada (com os arquivos dele) e o computador volta a ligar no Windows; depois, no Gerenciamento de Disco do Windows, aumente a partição dele. Em computador antigo (BIOS) isso não é automático: use o reparo de inicialização do Windows antes de apagar a partição.

## Atualizar e voltar atrás
Ajustes > Atualizações: **Procurar** e **Atualizar agora**. Antes de cada instalação, remoção ou atualização o Cx OS guarda uma cópia do sistema (só em disco preparado pelo instalador, em btrfs). Para voltar:
- em Ajustes > Atualizações, "Voltar a como estava antes", escolha a data e reinicie; ou
- se o computador não ligar direito, no menu de inicialização escolha **Voltar a uma cópia anterior**, ligue por uma cópia e toque em **Voltar para esta cópia** em Ajustes > Atualizações.

Seus arquivos não mudam quando o sistema volta.

## Pausar programas minimizados

Em Ajustes > Desempenho, "Pausar programas minimizados" (desligado de fábrica). Depois do tempo escolhido, o programa minimizado e parado deixa de usar o processador. Nos abertos pelo menu ou pela barra, com a opção já ligada, a memória vai para a área comprimida (zram); nos outros, o sistema só a comprime quando precisar. Ele volta na hora ao ser restaurado, fechado ou aberto de novo.

- **Fica como estava:** janelas, texto digitado e não salvo, abas, posição de rolagem.
- **Pode se perder:** conexões de internet abertas (um site pode pedir para recarregar), chamadas e mensagens que chegariam enquanto pausado, alarmes e lembretes do próprio programa.
- **Não é pausado:** terminais, quem está tocando ou gravando som, quem está baixando ou copiando arquivos e o programa de onde veio o que você copiou por último.
- Programa de conversa, e-mail ou agenda minimizado não avisa nada enquanto pausado. Se precisar dos avisos, deixe em "Nunca".

## Impressoras
Impressoras de rede e USB modernas (IPP Everywhere) aparecem sozinhas. Ajustes > Impressoras abre o gerenciador para as outras. NÃO TESTADO com impressora de verdade.

## Wi-Fi, Bluetooth e som
Pelos botões da barra ou Super + A. NÃO TESTADO em computador de verdade.

## Placa NVIDIA
O Cx OS começa com o driver livre; o desempenho e a suspensão podem ser ruins. Em placas GTX 16, RTX ou mais novas, **Ajustes > Sistema > Driver da NVIDIA > Instalar** baixa o driver oficial (precisa de internet; reinicie depois). Antes é feita uma cópia do sistema: se a tela não aparecer, escolha a cópia no menu de inicialização. Placas mais antigas ficam com o driver livre. A instalação nunca foi executada numa placa real.

## Programas do Windows
Ao abrir um .exe, o Cx OS explica os limites e oferece instalar o Bottles. Jogos com anti-cheat de sistema, Office e Adobe em geral não funcionam. NÃO TESTADO com programas reais.

## Leitor de tela
Super + Alt + S liga e desliga o Orca. NÃO TESTADO por uma pessoa que usa leitor de tela.

## Se o computador não ligar depois de uma atualização
No menu de inicialização, escolha **Cx OS com o kernel anterior** (ou aperte `k`), que aparece depois da primeira atualização do kernel. Se ainda assim não ligar, escolha **Voltar a uma cópia anterior**.
