# Cx OS: auditoria de licenças (F0)

Data: 24/12/2026; lista de todos os pacotes da ISO em [docs/LICENCAS-PACOTES.txt](docs/LICENCAS-PACOTES.txt) (26/12/2026). Não é aconselhamento jurídico.

## O que não é código aberto na imagem

Conferido em 31/12/2026 pelo rótulo de licença de cada pacote (mais de 700) de uma montagem da cx-os. O projeto em si é GPL-3.0-only (arquivo `LICENSE`).

| Item | Por que não é aberto |
|---|---|
| `linux-firmware-*` | firmwares dos fabricantes, sem código-fonte (Wi-Fi, Bluetooth, vídeo, rede) |
| `intel-ucode`, `amd-ucode` | correções do processador, sem código-fonte |
| `7zip`, trecho unRAR | o código está disponível, mas a licença proíbe usá-lo para recriar a compressão RAR |
| `libfdk-aac` | licença própria da Fraunhofer; o Debian a classifica como não livre |

Não vão na imagem, mas o sistema oferece: o driver da NVIDIA (`nvidia-utils` é proprietário; botão em Ajustes > Sistema) e a Flathub, adicionada ao abrir o primeiro programa do Windows, que também distribui programas fechados.

## Problemas encontrados no código de origem

| Item | Problema | Ação |
|---|---|---|
| `m3colours` (só no main atual, na biblioteca auxiliar e no CLI novo; o release v2.6.0 não usa) | o repositório não tem arquivo de licença; sem licença, não há permissão para redistribuir | não incluir (D8) |
| `assets/kurukuru.gif` | desenho de personagem que parece ser de Honkai: Star Rail (inferência pela imagem), sem licença | remover |
| `assets/bongocat.gif` | meme de autoria de terceiros, sem licença no repositório | remover |
| `assets/dino.png` | parece o dinossauro do Chrome (inferência), origem não declarada | remover |
| `assets/wallpaper.webp` e a cópia na biblioteca auxiliar | origem e licença não declaradas | remover; fazer papéis próprios |
| `assets/logo.svg` e o nome antigo | identidade do projeto de origem | trocar pelo Cx OS, mantendo créditos |
| Arquivos do shell | não têm cabeçalho de copyright; o aviso está no `LICENSE` e no histórico git | manter os dois; marcar cada arquivo modificado com aviso e data |

## Componentes mantidos

| Componente | Licença | Onde conferi |
|---|---|---|
| Shell, CLI, biblioteca e dotfiles de origem | GPL-3.0 (o shell declara GPL-3.0-only) | arquivo LICENSE e build Nix |
| Quickshell | LGPL-3.0 | LICENSE |
| Hyprland, hyprland-plugins | BSD-3-Clause | LICENSE; o hyprbars leva um patch nosso (distro/patches), sob a mesma licença |
| fuzzysort.js / fzf.js (dentro do shell) | MIT / BSD-3-Clause | cabeçalhos |
| rgbcx (dentro do plugin) | MIT ou domínio público | LICENSE |
| archiso | GPL-3.0-or-later | cabeçalho |
| Calamares | GPL-3.0-or-later (há arquivos sob outras licenças livres na pasta LICENSES) | cabeçalhos |
| greetd | GPL-3.0-only | página do Arch |
| libqalculate | GPL-2.0-or-later no código. A página do Arch diz GPL-2.0-only, o que seria incompatível com o shell; vale o código | cabeçalhos do fonte |
| Qt 6 | LGPL-3.0 ou GPL-3.0 | página |
| ddcutil, upower, networkmanager, lm_sensors, bluez, nftables, power-profiles-daemon | GPL (ou LGPL) 2 ou 3 | páginas |
| brightnessctl, swappy, foot, wireplumber, xdg-desktop-portal-hyprland | MIT (rótulo da página) | páginas |
| pipewire, mesa | MIT, LGPL, BSD | páginas |
| wl-clipboard, thunar, mousepad, loupe, papers, gnome-calculator, gnome-software, flatpak | GPL ou LGPL | páginas |
| firefox | MPL-2.0 (marca Mozilla tem regras próprias) | página |
| cups | Apache-2.0 e outras | página |
| Material Symbols | Apache-2.0 | página |
| Inter, Source Serif 4, Source Code Pro, Noto, Liberation | OFL-1.1 | páginas |
| nvidia-open | MIT e GPL-2.0 | página |
| nvidia-utils | licença proprietária da NVIDIA | página |
| Omarchy (só referência, nada copiado) | MIT | LICENSE |

Não conferidos nesta fase: gnome-system-monitor, gnome-characters, kernel, fish, libnotify, libxml2, cliphist, pacotes puxados como dependência indireta. Antes de cada release, gerar a lista completa a partir dos pacotes da ISO.

## Marca Arch Linux

A política (terms.archlinux.org/docs/trademark-policy) permite dizer "baseado em Arch Linux" quando as mudanças são grandes, proíbe usar as marcas para nomear o produto e exige permissão para uso comercial.

## Pontos para um advogado antes de distribuir

1. Oferta do código-fonte de tudo que for GPL dentro da ISO, inclusive pacotes do Arch sem modificação. Apontar para os servidores do Arch pode não bastar.
2. Redistribuição dos firmwares do `linux-firmware` (várias licenças de fabricantes; o rótulo "CC0-1.0" da página do Arch não parece descrever os binários, inferência).
3. Driver proprietário da NVIDIA, se um dia entrar na ISO.
4. Patentes de codecs de áudio e vídeo.
5. Disponibilidade do nome "Cx OS" como marca.
6. Uso da marca Firefox numa distribuição com configuração própria.
7. LGPD, se qualquer recurso enviar dados (clima, por exemplo).
8. Semelhança com o Windows: copiamos comportamento, não visual; confirmar que nada de identidade entrou.
9. Se o projeto virar comercial: a política do Arch deixa de autorizar qualquer uso das marcas.

## Arte própria

- Sons (`shell/assets/sons/`): sintetizados por `design/sons.py`, sem amostra de terceiros; GPL-3.0, como o projeto.
- Símbolo Órbita (`shell/assets/marca/`): criado para o Cx OS; a assinatura usa letras da Inter (OFL-1.1) convertidas em curvas.
- Papel de parede preto e tela de ligar (`distro/arte/papel-preto.py`), amanhecer (`distro/arte/papel.py`) e órbita, dunas, horizonte e pontos (`distro/arte/minimos.py`): desenhos próprios, sem imagem de terceiros.

- Visuais prontos: fontes de símbolos geradas de Fluent UI System Icons (MIT), Adwaita (LGPL-3.0 ou CC-BY-SA-3.0) e Breeze (LGPL-3.0+), em `shell/assets/fontes/`; papéis de parede do GNOME (CC-BY-SA-3.0) e do KDE (LGPL-3.0), em `shell/assets/papeis/`. Créditos nas pastas.
