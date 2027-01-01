<p align="center">
  <img src="docs/pagina/banner.webp" alt="Cx OS. Um Linux que você já sabe usar: em português, com os atalhos do Windows e sem precisar de terminal">
</p>

<p align="center">
  <a href="https://github.com/caiquexYT/Cx-OS/actions/workflows/cx-os.yml"><img src="https://github.com/caiquexYT/Cx-OS/actions/workflows/cx-os.yml/badge.svg?branch=cx-os" alt="Situação dos testes"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licen%C3%A7a-GPL--3.0-555" alt="Licença GPL-3.0"></a>
  <img src="https://img.shields.io/badge/base-Arch%20Linux-555" alt="Baseado em Arch Linux">
  <img src="https://img.shields.io/badge/vers%C3%A3o-0.1%20em%20desenvolvimento-555" alt="Versão 0.1, em desenvolvimento">
</p>

<p align="center">
  <a href="https://caiquexyt.github.io/Cx-OS/"><b>Abrir o site</b></a> ·
  <a href="#por-que-fazer-dele-o-seu-sistema">Por que usar</a> ·
  <a href="#por-dentro">Por dentro</a> ·
  <a href="#requisitos">Requisitos</a> ·
  <a href="#vindo-do-windows">Vindo do Windows</a> ·
  <a href="#perguntas">Perguntas</a> ·
  <a href="#como-ajudar">Como ajudar</a>
</p>

O Cx OS é um sistema operacional em português, feito sobre o Arch Linux, para quem vem do Windows. Barra embaixo, menu com pesquisa, os atalhos que você já usa e tudo ajustado por telas.

<p align="center">
  <img src="docs/pagina/tour.webp" alt="Demonstração do Cx OS: menu, janelas encaixadas, configurações rápidas, modelos visuais, temas e tela de bloqueio">
</p>

> [!IMPORTANT]
> O Cx OS está em desenvolvimento (versão 0.1). Até aqui ele só rodou em máquina virtual, nunca em um computador de verdade, e ainda não há imagem de instalação para baixar.

## Por que fazer dele o seu sistema

<table>
  <tr>
    <td width="50%" valign="top">
      <b>Você já sabe mexer</b><br>
      Os atalhos seguem os do Windows 11: <kbd>Win</kbd> abre o menu, <kbd>Win</kbd> + <kbd>E</kbd> os arquivos, <kbd>Win</kbd> + <kbd>I</kbd> os Ajustes.
    </td>
    <td width="50%" valign="top">
      <b>Dá para voltar atrás</b><br>
      Num disco preparado pelo instalador, o sistema guarda uma cópia antes de se atualizar. Seus arquivos ficam como estavam.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <b>Ninguém recebe seus dados</b><br>
      Sem telemetria, conta obrigatória ou relatório automático, e com o firewall ligado. <a href="PRIVACY.md">O que acessa a internet</a>.
    </td>
    <td valign="top">
      <b>Fica com a sua cara</b><br>
      Cores, fundo, barra, janelas, letras, ícones e sons mudam por telas. <kbd>Win</kbd> + <kbd>Ctrl</kbd> + <kbd>Z</kbd> desfaz.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <b>Pronto ao ligar</b><br>
      Navegador, pacote de escritório, fotos, PDF, vídeo e loja de programas já vêm instalados, em português.
    </td>
    <td valign="top">
      <b>O Windows pode continuar ali</b><br>
      Instale ao lado dele e volte com um botão. Instalar mexe no disco: copie seus arquivos antes.
    </td>
  </tr>
</table>

## Por dentro

As imagens desta seção são do próprio Cx OS rodando em máquina virtual, com arquivos de exemplo.

### Menu e pesquisa

O menu reúne os apps fixados e os arquivos recentes. A pesquisa acha apps, ajustes e arquivos, e também faz contas.

<p align="center">
  <img src="docs/pagina/menu.webp" alt="Menu iniciar com apps fixados e botões de bloquear, sair, reiniciar e desligar" width="49%">
  <img src="docs/pagina/busca.webp" alt="Pesquisa do menu mostrando resultados para a palavra tela" width="49%">
</p>

### Janelas

Encaixe pelo teclado ou arrastando até a borda, <kbd>Alt</kbd> + <kbd>Tab</kbd> com prévia, visão geral e várias áreas de trabalho.

<p align="center">
  <img src="docs/pagina/alttab.webp" alt="Alt+Tab mostrando miniaturas das janelas abertas">
</p>

### O mesmo sistema, do seu jeito

<kbd>Win</kbd> + <kbd>C</kbd> abre os modelos visuais. Escolha o escuro ou o claro, mude a barra de lugar, os cantos, as cores e o fundo, e veja na hora. Um tema pode ser levado para outro computador num arquivo só.

<p align="center">
  <img src="docs/pagina/visuais.webp" alt="Quatro visuais do mesmo sistema: o escuro padrão, o claro com widgets, um com a barra em cima e outro de cantos retos">
</p>

<p align="center">
  <img src="docs/pagina/modelos.webp" alt="Tela para escolher um modelo visual" width="49%">
  <img src="docs/pagina/editor.webp" alt="Editor visual com as abas de cores, fundo, widgets, barra e janelas" width="49%">
</p>

### Ajustes, sem nenhum comando

São 28 telas, da resolução do monitor às contas de usuário. O histórico guarda o que você mudou no visual e deixa voltar um item, uma parte ou tudo.

<p align="center">
  <img src="docs/pagina/ajustes.webp" alt="Tela Sobre o computador nos Ajustes" width="80%">
</p>

### Configurações rápidas e avisos

Wi-Fi, Bluetooth, volume, luz noturna e Não perturbe ficam a um clique. Os avisos aparecem junto do calendário.

<p align="center">
  <img src="docs/pagina/rapidas.webp" alt="Painel de configurações rápidas" width="40%">
  <img src="docs/pagina/avisos.webp" alt="Central de avisos com calendário" width="40%">
</p>

### Capturar e gravar a tela

Capture um pedaço, uma janela ou a tela toda e risque por cima. Grave a tela com o som do computador e o microfone, ou copie o texto de dentro de uma imagem.

<p align="center">
  <img src="docs/pagina/captura.webp" alt="Editor de capturas com ferramentas de desenho" width="80%">
</p>

### Tela de bloqueio

Com a hora, a data e, se quiser, uma mensagem sua. Há suporte a leitor de digital, testado até agora só com um leitor virtual.

<p align="center">
  <img src="docs/pagina/bloqueio.webp" alt="Tela de bloqueio com hora, data e uma mensagem" width="80%">
</p>

## Requisitos

O suporte normal do Windows 10 acabou em 14 de outubro de 2025, com atualizações estendidas até 12 de outubro de 2027 ([Microsoft](https://www.microsoft.com/en-us/windows/extended-security-updates)). Se o seu computador ficou de fora do Windows 11, veja o que cada um pede:

| Para instalar | Windows 11 | Cx OS |
|---|---|---|
| Processador | 64 bits, dentro da lista da Microsoft | 64 bits (x86_64). ARM não serve |
| Memória | 4 GB | 4 GB |
| Disco | 64 GB | 15 GB |
| Chip TPM 2.0 | obrigatório | não usa |
| Placa-mãe | UEFI com suporte a Secure Boot | UEFI ou BIOS, com o Secure Boot desligado |
| Conta na primeira vez | conta Microsoft (uso pessoal) | conta local, sem precisar de internet |

Requisitos do Windows 11 segundo a [Microsoft](https://www.microsoft.com/en-us/windows/windows-11-specifications), consultados em 31 de dezembro de 2026. Para o Cx OS, o vídeo deve ser Intel ou AMD (NVIDIA tem ressalvas) e o pendrive precisa ter 4 GB. Atender aos requisitos não garante que o seu modelo funcione: nenhum computador real foi testado. Detalhes em [HARDWARE.md](HARDWARE.md).

## Instalação

O Cx OS liga direto do pendrive e dá para usar **sem instalar nada**. O botão **Instalar** mostra primeiro o relatório **Este computador**, que diz o que deve funcionar e o que pede atenção, antes de qualquer mudança no disco.

<p align="center">
  <img src="docs/pagina/este-computador.webp" alt="Relatório Este computador listando processador, memória, vídeo, rede, som e disco" width="70%">
</p>

No instalador você escolhe entre instalar ao lado do Windows, substituir uma partição, apagar o disco inteiro ou dividir o disco à mão, com criptografia opcional. Antes de mexer no disco, ele pede que você digite o nome dele.

<p align="center">
  <img src="docs/pagina/instalador.webp" alt="Instalador do Cx OS com as opções de instalar ao lado do Windows, substituir uma partição, apagar o disco ou particionar à mão" width="80%">
</p>

Quando a imagem for publicada, o caminho será este:

1. Copiar seus arquivos para outro lugar.
2. No Windows, desligar a Inicialização Rápida e suspender o BitLocker, guardando a chave de recuperação.
3. Desligar o **Secure Boot** na BIOS.
4. Gravar a imagem num pendrive e ligar o computador por ele.

> [!WARNING]
> Instalar mexe no disco e pode apagar dados. A instalação ao lado do Windows só foi testada com um Windows simulado.

O roteiro completo está em [Testar no seu computador](docs/TESTAR-NO-PC.md).

## Vindo do Windows

| Para | No Cx OS |
|---|---|
| Abrir o menu e procurar um programa | tecla do Windows |
| Abrir os arquivos | <kbd>Win</kbd> + <kbd>E</kbd> |
| Abrir o gerenciador de tarefas | <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>Esc</kbd> |
| Colar algo que copiou antes | <kbd>Win</kbd> + <kbd>V</kbd> (ligue o histórico antes) |
| Inserir um emoji | <kbd>Win</kbd> + ponto |
| Capturar um pedaço da tela | <kbd>Win</kbd> + <kbd>Shift</kbd> + <kbd>S</kbd> |
| Bloquear | <kbd>Win</kbd> + <kbd>L</kbd> |
| Trazer seus arquivos | Ajustes > Armazenamento > Copiar |
| Voltar ao Windows | botão no menu ou em <kbd>Win</kbd> + <kbd>X</kbd> |

**Documentos do Office** abrem no LibreOffice. Vêm fontes com as mesmas medidas de Arial, Times, Calibri e Cambria, mas macros e alguns efeitos podem se perder. Confira antes de mandar um documento importante.

<p align="center">
  <img src="docs/pagina/writer.webp" alt="LibreOffice Writer com um trabalho de História aberto" width="80%">
</p>

**Programas .exe:** o Cx OS explica os limites e abre pelo Bottles com um botão (na primeira vez precisa de internet). Funciona com vários programas, não com todos.

<p align="center">
  <img src="docs/pagina/windows.webp" alt="Janela que aparece ao abrir um programa do Windows" width="70%">
</p>

**Não rodam:** Microsoft Office, programas da Adobe e jogos cujo anti-cheat bloqueia o Linux, como Valorant, League of Legends, Fortnite e Roblox. Antes de trocar, veja [a lista de jogos](docs/JOGOS.md). Se você depende de algum deles, instale o Cx OS ao lado do Windows.

Mais tarefas, uma a uma, em [Veio do Windows](docs/VEIO-DO-WINDOWS.md).

## Perguntas

<details>
<summary><b>É de graça?</b></summary>

Sim. O código é aberto sob a GPL-3.0: qualquer pessoa pode usar, estudar, mudar e redistribuir, mantendo a mesma licença.

</details>

<details>
<summary><b>Já dá para baixar?</b></summary>

Ainda não há imagem publicada. Ela sai depois do teste em computador de verdade. Quem usa Linux com Docker já pode montar a imagem a partir do código (veja [Para quem quer mexer no código](#para-quem-quer-mexer-no-código)).

</details>

<details>
<summary><b>Preciso saber Linux ou usar o terminal?</b></summary>

Não. Instalar, ajustar, atualizar e voltar atrás é tudo por telas. O terminal vem instalado para quem quiser.

</details>

<details>
<summary><b>Vai apagar o meu Windows?</b></summary>

Só se você escolher apagar o disco. Dá para instalar ao lado. Antes, copie seus arquivos, desligue a Inicialização Rápida e suspenda o BitLocker, guardando a chave de recuperação.

</details>

<details>
<summary><b>Roda jogos da Steam?</b></summary>

Jogos da Steam sem anti-cheat costumam rodar pelo Proton, mas a instalação da Steam no Cx OS ainda não foi testada. [Lista de jogos](docs/JOGOS.md).

</details>

<details>
<summary><b>E se der problema?</b></summary>

Você pode voltar a uma cópia do sistema ou ligar pelo kernel anterior, pelo menu que aparece ao ligar. Para avisar um defeito, [abra um aviso](https://github.com/caiquexYT/Cx-OS/issues). É um projeto pequeno, sem prazo prometido de resposta.

</details>

## Onde o projeto está

- [x] Instalação e área de trabalho testadas em máquina virtual
- [ ] Testar em computadores de verdade
- [ ] Publicar a imagem para baixar
- [ ] Assinar os pacotes de atualização

Para você decidir sem surpresa:

- Wi-Fi, Bluetooth, som, touchpad, bateria, tampa do notebook e impressora de verdade ainda não têm prova.
- O Secure Boot precisa ficar desligado.
- Os pacotes de atualização ainda não têm assinatura própria. A proteção é o HTTPS e a conta do GitHub que os publica.
- Nenhuma pessoa que usa leitor de tela testou o Cx OS.
- Não há ditado por voz, transmissão para a TV nem cliente do OneDrive.

A lista completa está em [PROBLEMAS-CONHECIDOS.md](PROBLEMAS-CONHECIDOS.md).

## Como ajudar

- **Testar num computador de verdade.** É o que mais falta. Dá para testar pelo pendrive, sem instalar, seguindo [o roteiro](docs/TESTAR-NO-PC.md) (por enquanto você precisa montar a imagem). Depois, [mande o resultado](https://github.com/caiquexYT/Cx-OS/issues/new?template=teste-no-computador.yml).
- **Avisar um defeito** em [Issues](https://github.com/caiquexYT/Cx-OS/issues).
- **Criar um [tema](docs/CRIAR-TEMA.md) ou um [componente](docs/CRIAR-COMPONENTE.md)**, ou mandar código: leia [CONTRIBUINDO.md](CONTRIBUINDO.md).

## Tudo o que vem junto

<details>
<summary><b>Programas instalados</b></summary>

| Para | Programa |
|---|---|
| Internet | Firefox |
| Textos, planilhas e apresentações | LibreOffice |
| Arquivos e pastas | Arquivos (Nautilus) |
| Anotações | Editor de Texto |
| Fotos | Visualizador de imagens (Loupe) |
| PDF | Visualizador de documentos (Papers) |
| Vídeo e música | mpv |
| Arquivos compactados (.zip, .rar, .7z) | File Roller |
| Contas, emojis e uso do computador | Calculadora, Caracteres e Monitor do sistema |
| Mais programas | Loja, com o catálogo do Flathub |
| Impressoras | CUPS |
| Terminal (opcional) | foot |

</details>

<details>
<summary><b>As 28 telas dos Ajustes</b></summary>

- **Sistema:** Sobre o computador, Tela, Som, Notificações, Energia, Captura e gravação, Armazenamento, Desempenho
- **Dispositivos:** Bluetooth, Mouse e touchpad, Teclado, Impressoras
- **Rede:** Rede e internet
- **Personalização:** Aparência, Barra e menu, Histórico e restauração, Componentes
- **Apps:** Apps instalados, Apps padrão, Ao ligar
- **Geral:** Contas e senha, Data e hora, Idioma e região, Acessibilidade, Privacidade e segurança, Atalhos, Atualizações, Sobre o Cx OS

</details>

<details>
<summary><b>Atalhos do teclado</b></summary>

"Win" é a tecla com o símbolo do Windows. Os atalhos podem ser vistos e trocados em Ajustes > Atalhos.

| Teclas | O que faz |
|---|---|
| Win | Menu de apps |
| Win + S | Pesquisar |
| Win + A | Configurações rápidas |
| Win + N | Notificações e calendário |
| Win + X | Sair, desligar e ferramentas |
| Win + E | Arquivos |
| Win + I | Ajustes |
| Win + C | Modelos visuais |
| Win + V | Histórico do que foi copiado |
| Win + L | Bloquear |
| Win + D | Mostrar a área de trabalho |
| Win + Tab | Ver todas as janelas |
| Win + setas | Encaixar, maximizar, minimizar |
| Win + Ctrl + D | Nova área de trabalho |
| Win + 1 a 0 | Abrir o app daquela posição da barra |
| Win + P | Tela e monitores |
| Win + Shift + S | Capturar a tela |
| Win + Alt + R | Gravar a tela |
| Win + Shift + T | Copiar o texto de uma imagem na tela |
| Win + mais / menos | Lupa |

A lista inteira está em [ATALHOS.md](docs/ATALHOS.md).

</details>

<details>
<summary><b>Acessibilidade</b></summary>

Leitor de tela (Orca, <kbd>Win</kbd> + <kbd>Alt</kbd> + <kbd>S</kbd>), leitura em voz do texto de uma janela, lupa, alto contraste, sem animações, ponteiro maior, avisos por mais tempo, texto dos apps em até 200% e barra e menu pelo teclado. O que foi verificado está em [ACESSIBILIDADE.md](docs/ACESSIBILIDADE.md).

</details>

<details>
<summary><b>Para quem gosta de ir mais fundo</b></summary>

A personalização tem três camadas: a tela de Ajustes, arquivos de texto conferidos antes de valer e componentes feitos por outras pessoas, que rodam isolados. Se a interface não abrir três vezes seguidas, ela volta ao padrão sem apagar o que é seu. Veja [PERSONALIZACAO.md](docs/PERSONALIZACAO.md) e a [API para scripts](docs/API.md) (`cxos api`).

</details>

## Para quem quer mexer no código

| Pasta | O que tem |
|---|---|
| `shell/cx/` | a interface (Quickshell, QML) |
| `design/` | cores, tempos e fontes, num lugar só |
| `distro/` | pacotes, instalador, imagem de instalação e atalhos |
| `ci/` | testes que ligam o sistema numa máquina virtual e conferem cada tela |

Para montar a imagem de instalação num Linux com Docker:

```sh
git clone https://github.com/caiquexYT/Cx-OS.git && cd Cx-OS
docker run --rm --privileged -v "$PWD:/repo:ro" -v "$PWD/out/iso:/out" \
  archlinux:base-devel bash /repo/ci/construir.sh iso
```

A imagem aparece em `out/iso/`. As decisões do projeto estão em [DECISIONS.md](DECISIONS.md).

## Créditos e licença

O Cx OS é construído em cima do [Arch Linux](https://archlinux.org), com o [Hyprland](https://hyprland.org) cuidando das janelas. A interface partiu do [Caelestia shell](https://github.com/caelestia-dots/shell) ([o que mudou](shell/MODIFICACOES.md)) e roda no [Quickshell](https://quickshell.org). O instalador é o [Calamares](https://calamares.io).

O código do Cx OS é aberto sob a [GPL-3.0-only](LICENSE). Partes de terceiros mantêm as próprias licenças. A imagem de instalação também leva itens que não são código aberto, como os firmwares dos fabricantes e o microcódigo dos processadores, listados em [LICENCAS.md](LICENCAS.md).

<sub>Windows e Microsoft Office são marcas da Microsoft. Arch Linux é marca do projeto Arch Linux. O Cx OS é um projeto independente, sem vínculo com eles.</sub>
