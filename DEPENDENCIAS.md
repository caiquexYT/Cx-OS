# Dependências e serviços, com o motivo de cada um

Atualizado em 26/12/2026, pelo que o Cx OS instala hoje (`distro/pkg/cxos-desktop/PKGBUILD` e `distro/apps.txt`). Fish, ddcutil, swappy, aubio, cava e as fontes do shell de origem não são instalados.

## Do pacote do Cx OS

| Pacote | Para quê |
|---|---|
| hyprland, quickshell | janelas e interface |
| qt6-base, -declarative, -svg, -wayland, -imageformats, -multimedia | a interface (imagens, vídeo da pré-visualização) |
| mesa | vídeo |
| pipewire, wireplumber, pipewire-pulse, pipewire-alsa | som |
| networkmanager, bluez | rede e Bluetooth |
| upower, power-profiles-daemon, brightnessctl | bateria, modos de energia, brilho |
| hypridle | apagar a tela, bloquear e suspender sozinho |
| polkit, greetd | senha de administrador e tela de entrada |
| xkeyboard-config | teclados |
| pacman-contrib | procurar atualizações sem instalar |
| pciutils | relatório "Este computador" |
| udisks2 | aviso de disco com defeito (SMART) |
| zram-generator | memória comprimida |
| cliphist, wl-clipboard, xdg-user-dirs, libnotify | histórico de copiar, pastas da pessoa, avisos |
| grim, wf-recorder, ffmpeg, libpulse | capturas e gravação (e desfocar o fundo do bloqueio) |
| tesseract (por, eng) | copiar texto de imagens, no próprio computador |
| btrfs-progs, snapper, snap-pac, grub-btrfs, inotify-tools | cópias do sistema antes de cada mudança |
| cups-filters, avahi, nss-mdns, ipp-usb | impressoras de rede e USB sem driver |
| orca, espeak-ng | leitor de tela |
| nftables | firewall |
| ntfs-3g, os-prober, efibootmgr | discos do Windows e Windows no menu de boot |
| ttf-material-symbols-variable, inter-font, noto-fonts, noto-fonts-emoji | símbolos e letras |
| adwaita-icon-theme, papirus-icon-theme | ícones dos programas |
| xdg-desktop-portal-hyprland, -gtk | captura de tela pelos programas, abrir arquivos |
| fwupd | firmware de dock, SSD e sensores, quando pedido |
| python, python-gobject, python-xlib | ícones de bandeja de programas do Windows (só roda se houver Wine ou Bottles) |

## Programas que vêm instalados
Firefox, LibreOffice, Arquivos (Nautilus), Editor de texto, Terminal (foot), Fotos (Loupe), Papers (PDF), Calculadora, mpv (vídeo e música), File Roller e 7zip (arquivos compactados), Loja (GNOME Software e Flatpak), CUPS e gerenciador de impressoras, Monitor do sistema, Caracteres, luz noturna (hyprsunset), acesso a celular, câmera, iPhone e pastas do Windows na rede (gvfs, usbmuxd) e as fontes com as medidas de Arial, Times, Calibri e Cambria.

## Serviços ligados no sistema instalado
Vistos rodando na máquina virtual (instalação em disco vazio, 26/12/2026).

| Serviço | Para quê |
|---|---|
| NetworkManager | rede |
| dbus-broker, systemd-logind, systemd-journald, systemd-udevd, systemd-userdbd | base do sistema |
| polkit | pedir senha para mudanças |
| greetd | tela de entrada |
| upower, power-profiles-daemon | bateria e modos de energia |
| systemd-timesyncd | acertar o relógio |
| avahi-daemon | achar impressoras na rede (não anuncia o computador) |
| grub-btrfsd | pôr as cópias do sistema no menu de boot |

O Bluetooth só sobe quando há placa (a máquina virtual não tem), e o CUPS quando alguém vai imprimir.
