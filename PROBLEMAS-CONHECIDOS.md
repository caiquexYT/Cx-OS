# Cx OS: o que ainda não funciona ou não foi testado

Atualizado em 28/12/2026. O Cx OS só rodou em máquina virtual. Nenhum computador real.

## Testado em máquina virtual (passou)

- Instalar em disco vazio, ao lado de um Windows falso (em computador novo e antigo) e em computador antigo (BIOS); ligar o pendrive em BIOS e UEFI.
- Voltar a uma cópia do sistema, atualizar pelo endereço do Cx OS e atualizar o kernel.
- Instalar com o disco criptografado e ligar.
- Suspender e voltar, pendrive USB, impressora de rede sem driver, discos NTFS e exFAT, achar uma rede Wi-Fi simulada.
- Abrir três programas do Windows pela janela do Cx OS, hibernar e voltar, trazer redes Wi-Fi exportadas do Windows, e digital (com leitor virtual) na tela de bloqueio e no `sudo`.

## Riscos para quem for instalar

- **Secure Boot** precisa estar desligado.
- **Ao lado do Windows:** testado só com um Windows falso (arquivos de boot e documentos). Antes, desligue a Inicialização Rápida do Windows e suspenda o BitLocker. Faça cópia dos seus arquivos.
- **Os pacotes publicados ainda não têm assinatura:** o código já assina e confere, mas falta o dono criar a chave (docs/ASSINATURA.md). Até lá a proteção é o HTTPS e a conta do GitHub.
- **Aviso de atualização:** só aparece quando há versão nova do Cx OS. Atualizações só da base ficam nos Ajustes > Atualizações.
- **Versão nova do Hyprland:** quando a base trocar a versão dele, o "Atualizar" para com um aviso até o Cx OS ser publicado de novo para ela. Nada é alterado.
- **Disco criptografado** (testado em máquina virtual, UEFI, disco inteiro): a frase é pedida **duas vezes** ao ligar, em inglês. No primeiro pedido o teclado é o americano, então use só letras e números na frase. Sem a frase não há como recuperar os arquivos.
- A instalação manual em ext4 não tem cópias para voltar o sistema.
- **Na imagem de teste 1.0-teste1** (de 26/12), "Procurar atualizações" sempre falha, por faltar um programa (fakeroot). O sistema montado a partir do código atual já o inclui.
- A primeira impressão numa impressora de rede recém-achada às vezes falha na máquina virtual ("arquivo inexistente"). Na maioria das rodadas, imprimir de novo funcionou; numa rodada de 28/12 falhou nas três tentativas, porque o nome da impressora na rede não respondeu. Em computador real não foi testado.
- A Loja (GNOME Software) fechou sozinha algumas vezes nos testes de horas. Abrir de novo resolve.
- **Suspender na máquina virtual:** com a placa virtual virtio a imagem não volta depois de acordar; com outra placa virtual (qxl) voltou normal, com a senha pedida. Em computador real não foi testado.
- **Programa travado:** o aviso "encerrar ou esperar" é desenhado pelo Hyprland e precisa de aceleração de vídeo. Na máquina virtual sem 3D ele é pedido e não aparece; use o Gerenciador de tarefas (Super + X). Em computador real não foi testado.
- O pacote Quickshell da base foi compilado para uma versão anterior do Qt e avisa que pode travar. Não travou nos testes.

## Não testado em computador real

Wi-Fi e Bluetooth de verdade, touchpad, brilho, bateria, suspensão com a tampa, luz noturna, monitor externo, temperatura e ventoinha (use Ajustes > Desempenho > Gravar 1 hora), som pela placa do computador.

## Captura e gravação

- A gravação pela placa de vídeo (mais leve) não tem prova; sem ela, grava pelo processador.
- Microfone e dois monitores reais não têm prova.
- Gravar uma janela grava a área que ela ocupa: se ela se mover, o vídeo não acompanha.
- A seleção por retângulo fica dentro de um monitor ("Todos os monitores" captura tudo).
- "Copiar texto da tela" pode perder um acento numa palavra ou outra; confira antes de usar.

## Placas NVIDIA

Começam com o driver livre (nouveau). O driver oficial é opcional, em Ajustes > Sistema, só para GTX 16, RTX ou mais novas, e nunca foi instalado numa placa.

## Fora dos Ajustes por enquanto

Teclas de aderência, OneDrive e Google Drive (fora da 1.0: use o site), limite de tempo e filtro de sites para crianças (fora da 1.0; há conta sem administrador), cópia de segurança dos arquivos pessoais.

## Sem placa de vídeo

A interface desenha pelo processador para gastar menos memória (Ajustes > Desempenho). Assim o Alt+Tab e a barra mostram o ícone do programa no lugar da foto da janela, e o fundo fica parado.

## Idiomas

Português, inglês e espanhol; qualquer outro cai no inglês. Ainda em português nos três: avisos que vêm de scripts do sistema e as mensagens de um valor de ajuste inválido.

## O que não há

- Hibernação de fábrica: com a bateria no fim, o computador não guarda a sessão. Em notebook dá para ligar em Ajustes > Energia (em teste, só provado em máquina virtual).
- Entrada por digital ao ligar o computador (a digital só destrava a tela e confirma ações; nenhum sensor real foi testado) e entrada por rosto (fora da 1.0).
- Certificado digital A3 (token ou cartão): ver [o guia](docs/CERTIFICADO-DIGITAL.md).
- Trazer senhas salvas e redes Wi-Fi do Windows sozinho: exporte antes no Windows (veja docs/VEIO-DO-WINDOWS.md). Redes de empresa e de escola não vêm.
- Desinstalar e voltar só ao Windows em computador antigo (BIOS); em UEFI há.
- Canal beta ou espera antes de um kernel novo: há um canal só, por decisão do dono.

## Teclado e leitor de tela

A barra se navega com Super + T e Super + B; num app, a tecla Menu ou Shift + F10 abre as opções. O leitor de tela não foi testado por quem usa um.

## Programas do Windows

Não há promessa de que funcionem. Jogos com proteção contra trapaça e vários programas profissionais não têm versão para Linux.
