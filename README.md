<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/pagina/logo-escuro.svg">
    <img alt="Cx OS" src="docs/pagina/logo-claro.svg" width="260">
  </picture>
</p>

<p align="center">
  <b>Um Linux em português, com os atalhos do Windows, para usar sem abrir o terminal.</b><br>
  Baseado em Arch Linux. Código aberto (GPL-3.0).
</p>

<p align="center">
  <a href="#por-que-fazer-dele-o-seu-sistema">Por que usar</a> ·
  <a href="#por-dentro">Telas</a> ·
  <a href="#vindo-do-windows">Vindo do Windows</a> ·
  <a href="#requisitos">Requisitos</a> ·
  <a href="#o-que-ainda-falta">O que ainda falta</a> ·
  <a href="docs/GUIA.md">Guia de uso</a>
</p>

<p align="center">
  <img src="docs/pagina/inicio.webp" alt="Área de trabalho do Cx OS com o gerenciador de arquivos e o editor de texto lado a lado e a barra embaixo">
</p>

> [!IMPORTANT]
> O Cx OS está em desenvolvimento (versão 0.1). Até aqui ele só rodou em máquina virtual, nunca em um computador de verdade, e ainda não há imagem de instalação para baixar.

## Por que fazer dele o seu sistema

### Você já sabe mexer

Barra embaixo, menu com pesquisa, janelas que encaixam nas bordas. Os atalhos seguem os do Windows 11: a tecla do Windows abre o menu, <kbd>Win</kbd> + <kbd>E</kbd> abre os arquivos, <kbd>Win</kbd> + <kbd>I</kbd> abre os Ajustes, <kbd>Alt</kbd> + <kbd>Tab</kbd> troca de janela e <kbd>Win</kbd> + setas encaixa.

### Se algo der errado, dá para voltar

Num disco preparado pelo instalador, o Cx OS guarda uma cópia do sistema antes de atualizar ou mudar partes dele. Se algo quebrar, você volta a ela pelos Ajustes ou pelo menu que aparece ao ligar, e os seus arquivos ficam como estavam. Se um kernel novo não ligar, o mesmo menu oferece o anterior.

### Ninguém recebe seus dados

Não há telemetria, conta obrigatória nem relatório automático, e o firewall já vem ligado. O sistema usa a internet para coisas como acertar o relógio, testar a conexão, carregar a loja de programas e buscar atualizações. A lista completa está em [PRIVACY.md](PRIVACY.md).

### Ele fica com a sua cara

Cores, papel de parede, posição e tamanho da barra, botões das janelas, letras, ponteiro, ícones, sons e widgets mudam por telas, sem editar arquivo nenhum. Não gostou? <kbd>Win</kbd> + <kbd>Ctrl</kbd> + <kbd>Z</kbd> desfaz.

### Já vem pronto para o dia a dia

Navegador, pacote de escritório, arquivos, fotos, PDF, vídeo, calculadora e loja de programas vêm instalados, em português.

### O Windows pode continuar ali

O instalador coloca o Cx OS ao lado do Windows, os Ajustes copiam os seus documentos e um botão reinicia no Windows. Se você desistir, dá para remover o Cx OS pelo próprio pendrive (em computadores com UEFI).

### O código é de todo mundo

Qualquer pessoa pode pegar o código, estudar, mudar e redistribuir, mantendo a mesma licença.

## Por dentro

Todas as imagens desta página são do próprio Cx OS rodando em máquina virtual, com arquivos de exemplo.

### Menu e pesquisa

O menu reúne os apps fixados e os arquivos recentes. A pesquisa acha apps, ajustes e arquivos, e também faz contas.

<table>
  <tr>
    <td width="50%"><img src="docs/pagina/menu.webp" alt="Menu iniciar com apps fixados e botões de bloquear, sair, reiniciar e desligar"></td>
    <td width="50%"><img src="docs/pagina/busca.webp" alt="Pesquisa do menu mostrando resultados para a palavra tela"></td>
  </tr>
</table>

### Janelas

Encaixe pelo teclado ou arrastando até a borda, <kbd>Alt</kbd> + <kbd>Tab</kbd> com prévia das janelas, visão geral e várias áreas de trabalho.

<table>
  <tr>
    <td width="50%"><img src="docs/pagina/alttab.webp" alt="Alt+Tab mostrando miniaturas das janelas abertas"></td>
    <td width="50%"><img src="docs/pagina/writer.webp" alt="LibreOffice Writer com um trabalho de História aberto"></td>
  </tr>
</table>

### Configurações rápidas e avisos

Wi-Fi, Bluetooth, volume, luz noturna e Não perturbe ficam a um clique. Os avisos aparecem junto do calendário.

<table>
  <tr>
    <td width="50%"><img src="docs/pagina/rapidas.webp" alt="Painel de configurações rápidas"></td>
    <td width="50%"><img src="docs/pagina/avisos.webp" alt="Central de avisos com calendário"></td>
  </tr>
</table>

### Modelos visuais

<kbd>Win</kbd> + <kbd>C</kbd> abre os modelos. Comece pelo Escuro ou pelo Claro, ou crie o seu e veja cada mudança na hora. Um tema pode ser exportado num arquivo só e levado para outro computador.

<table>
  <tr>
    <td width="50%"><img src="docs/pagina/modelos.webp" alt="Tela para escolher um modelo visual"></td>
    <td width="50%"><img src="docs/pagina/editor.webp" alt="Editor visual com as abas de cores, fundo, widgets, barra e janelas"></td>
  </tr>
</table>

<p align="center">
  <img src="docs/pagina/claro.webp" alt="Tema claro com o papel de parede Amanhecer e os widgets de notas, calendário e uso do computador">
</p>

<p align="center">
  <img src="docs/pagina/orbita.webp" alt="Tema escuro com o papel de parede Órbita">
</p>

Há widgets de calendário, notas, uso do computador, "tocando agora" e porta-retrato. O dia e a hora da área de trabalho podem ser arrastados, mudar de letra, tamanho e cor, ou sumir.

### Ajustes completos

São 28 telas, da resolução do monitor às contas de usuário. A tela de histórico mostra o que foi mudado no visual e deixa voltar um item, uma parte ou tudo.

<table>
  <tr>
    <td width="50%"><img src="docs/pagina/ajustes.webp" alt="Tela Sobre o computador nos Ajustes"></td>
    <td width="50%"><img src="docs/pagina/historico.webp" alt="Tela de histórico e restauração nos Ajustes"></td>
  </tr>
</table>

### Capturar e gravar a tela

Capture um retângulo, uma forma livre, uma janela ou a tela toda, risque por cima no editor e copie. Grave a tela com o som do computador e o microfone, ou copie o texto de dentro de uma imagem (português e inglês).

<p align="center">
  <img src="docs/pagina/captura.webp" alt="Editor de capturas com ferramentas de desenho">
</p>

### Tela de bloqueio

Com a hora, a data e, se quiser, uma mensagem sua. A tela que aparece ao ligar pode usar o mesmo fundo. Há suporte a leitor de digital para destravar, testado até agora só com um leitor virtual.

<p align="center">
  <img src="docs/pagina/bloqueio.webp" alt="Tela de bloqueio com hora, data e uma mensagem">
</p>

## Instalação

O Cx OS liga direto do pendrive e dá para usar **sem instalar nada**. Se gostar, o botão **Instalar** mostra primeiro o relatório **Este computador**, que diz o que deve funcionar e o que pede atenção, antes de qualquer mudança no disco.

<p align="center">
  <img src="docs/pagina/este-computador.webp" alt="Relatório Este computador listando processador, memória, vídeo, rede, som e disco" width="70%">
</p>

No instalador você escolhe entre instalar ao lado do Windows, substituir uma partição, apagar o disco inteiro ou dividir o disco à mão, com criptografia opcional. Antes de mexer no disco, ele pede que você digite o nome dele.

<p align="center">
  <img src="docs/pagina/instalador.webp" alt="Instalador do Cx OS com as opções de instalar ao lado do Windows, substituir uma partição, apagar o disco ou particionar à mão">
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

**Programas .exe:** o Cx OS explica os limites e abre pelo Bottles com um botão (na primeira vez precisa de internet). Funciona com vários programas, não com todos.

<p align="center">
  <img src="docs/pagina/windows.webp" alt="Janela que aparece ao abrir um programa do Windows" width="70%">
</p>

**Não rodam:** Microsoft Office, programas da Adobe e jogos cujo anti-cheat bloqueia o Linux, como Valorant, League of Legends, Fortnite e Roblox. Antes de trocar, veja [a lista de jogos](docs/JOGOS.md). Se você depende de algum deles, instale o Cx OS ao lado do Windows.

Mais tarefas, uma a uma, em [Veio do Windows](docs/VEIO-DO-WINDOWS.md).

## Requisitos

| Item | Mínimo |
|---|---|
| Processador | 64 bits (x86_64). Computadores ARM não servem |
| Memória | 4 GB |
| Disco | 15 GB |
| Vídeo | Intel ou AMD. NVIDIA tem ressalvas e nunca foi testada numa placa |
| Inicialização | UEFI ou BIOS, com o Secure Boot desligado |
| Pendrive | 4 GB |

Como o instalador classifica cada computador está em [HARDWARE.md](HARDWARE.md).

## O que ainda falta

Para você decidir sem surpresa:

- Nenhum computador real foi testado. Wi-Fi, Bluetooth, som, touchpad, bateria, tampa do notebook e impressora de verdade ainda não têm prova.
- Não há imagem pública para baixar.
- O Secure Boot precisa ficar desligado.
- Os pacotes de atualização ainda não têm assinatura própria. A proteção é o HTTPS e a conta do GitHub que os publica.
- Nenhuma pessoa que usa leitor de tela testou o Cx OS.
- Não há ditado por voz, transmissão para a TV nem cliente do OneDrive.

A lista completa está em [PROBLEMAS-CONHECIDOS.md](PROBLEMAS-CONHECIDOS.md). Achou um defeito? [Abra um aviso](https://github.com/caiquexYT/Cx-OS/issues).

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

- A personalização tem três camadas: a tela de Ajustes, arquivos de texto conferidos antes de valer e componentes feitos por outras pessoas, que rodam isolados. Se a interface não abrir três vezes seguidas, ela volta ao padrão sem apagar o que é seu. Veja [PERSONALIZACAO.md](docs/PERSONALIZACAO.md).
- [Criar um tema](docs/CRIAR-TEMA.md), [criar um componente](docs/CRIAR-COMPONENTE.md) e a [API para scripts](docs/API.md) (`cxos api`).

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

A imagem aparece em `out/iso/`. Antes de contribuir, leia [CONTRIBUINDO.md](CONTRIBUINDO.md). As decisões do projeto estão em [DECISIONS.md](DECISIONS.md).

## Créditos e licença

O Cx OS é construído em cima do [Arch Linux](https://archlinux.org), com o [Hyprland](https://hyprland.org) cuidando das janelas. A interface partiu do [Caelestia shell](https://github.com/caelestia-dots/shell) ([o que mudou](shell/MODIFICACOES.md)) e roda no [Quickshell](https://quickshell.org). O instalador é o [Calamares](https://calamares.io).

O código do Cx OS é aberto sob a [GPL-3.0-only](LICENSE). Partes de terceiros mantêm as próprias licenças. A imagem de instalação também leva itens que não são código aberto, como os firmwares dos fabricantes e o microcódigo dos processadores, listados em [LICENCAS.md](LICENCAS.md).

<sub>Windows e Microsoft Office são marcas da Microsoft. Arch Linux é marca do projeto Arch Linux. O Cx OS é um projeto independente, sem vínculo com eles.</sub>
