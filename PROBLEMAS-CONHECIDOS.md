# Cx OS 0.1: o que ainda não funciona ou não foi testado

Atualizado em 25/12/2026. O Cx OS só rodou em máquina virtual. Nenhum computador real.

## Riscos para quem for instalar

- **Atualizar pode tirar a barra de título das janelas.** O Cx OS ainda não tem repositório próprio. Quando a base atualizar o Hyprland, o complemento que desenha os botões de fechar e minimizar deixa de carregar. Dá para fechar com Alt+F4. A interface do Cx OS também não recebe atualizações por enquanto. Decisão pendente do dono: onde publicar os pacotes (D4 e D22).
- **Secure Boot** precisa estar desligado.
- **Ao lado do Windows:** testado só com um Windows falso (arquivos de boot e documentos). Antes, desligue a Inicialização Rápida do Windows e suspenda o BitLocker. Faça cópia dos seus arquivos.
- **Voltar o sistema** (cópias em btrfs) está em teste na máquina virtual. Instalação manual em ext4 não tem cópias.
- **Criptografia do disco:** NÃO TESTADA.
- A Loja (GNOME Software) fechou sozinha algumas vezes nos testes de horas. Abrir de novo resolve.
- O pacote Quickshell da base foi compilado para uma versão anterior do Qt e avisa que pode travar. Não travou nos testes.

## Não testado

- Wi-Fi, Bluetooth, impressora, touchpad, brilho, bateria, suspensão, luz noturna, monitor externo.
- Temperatura e ventoinha: a máquina virtual não tem sensor. Em um computador real, use Ajustes > Desempenho > Gravar 1 hora.
- Computadores antigos (BIOS): a instalação em disco vazio passou em máquina virtual. Ao lado do Windows, nesse modo, não foi testada.
- Placas NVIDIA: usa o driver livre (nouveau). O driver da NVIDIA não vem nem é oferecido ainda.

## Fora dos Ajustes por enquanto

Teclas de aderência, contas on-line (OneDrive e Google Drive: sem cliente incluído; use a web), controle dos pais, cópia de segurança dos arquivos pessoais, rede com IP manual, importar arquivo de VPN, instalar driver de vídeo, papel de parede fora da pasta Imagens.

## Teclado e leitor de tela

Os botões da barra e das configurações rápidas ainda não se navegam só pelo teclado (o menu, o Alt+Tab e os Ajustes em parte sim). O leitor de tela não foi testado por quem usa um.

## Discos e cartões

NTFS e exFAT: leitura e escrita pelos drivers do kernel (NTFS também com ntfs-3g); escrita NÃO TESTADA.

## Programas do Windows

Não há promessa de que funcionem. Jogos com proteção contra trapaça e vários programas profissionais não têm versão para Linux.
