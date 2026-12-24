# Cx OS: dependências do shell, com justificativa (F0)

Base: release v2.6.0. Fontes: README, `CMakeLists.txt`, `nix/default.nix` e os comandos chamados no QML. "Fica" ainda precisa passar pela medição da F2.

## Execução

| Dependência | Para que o original usa | Cx |
|---|---|---|
| quickshell | base do shell | fica (oficial, D5) |
| hyprland | compositor | fica (D4) |
| qt6-base, -declarative, -svg, -wayland, -imageformats | interface | fica |
| qt6-multimedia | som e vídeo na interface | fica até provar que sai |
| pipewire, wireplumber | áudio | fica |
| networkmanager | rede, via `nmcli` | fica |
| brightnessctl | brilho de notebook | fica |
| ddcutil | brilho de monitor externo | fica, opcional |
| power-profiles-daemon, upower | energia e bateria | fica |
| wl-clipboard | copiar | fica |
| libqalculate | calculadora no menu | fica |
| swappy | anotar capturas | fica |
| libnotify (`notify-send`) | avisos do próprio shell | fica |
| libxml2 (`xmllint`) | lista de layouts de teclado | fica |
| sh, bash | scripts | fica |
| fish | abrir a calculadora no terminal; compilar traduções | sai |
| aubio | detectar batida da música | sai |
| libcava (só no AUR) | visualizador de áudio | sai |
| qt6-m3shapes (só no AUR) | formas decorativas | sai |
| lm_sensors | painel de temperatura | sai com o painel |
| caelestia-cli (Python, Pillow, materialyoucolor) | cores, papel de parede, captura | trocar por um `cxos` pequeno (D16) |
| material-symbols | ícones | fica (D10) |
| Rubik, Cascadia Code Nerd, Google Sans Flex | fontes | sai (D9) |
| asdbctl, warp-cli, netbird, tailscale, wg-quick | monitor Apple e VPNs | sai |

## Só para compilar

cmake, ninja, qt6-shadertools, gettext.

## Do CLI e dos dotfiles (não entram, D16)

python-pillow, python-materialyoucolor, dart-sass, grim, slurp, cliphist, fuzzel, gpu-screen-recorder, ffmpeg, ydotool, hyprpicker, trash-cli, polkit-gnome, papirus, starship, btop, fastfetch.

## Acrescentados pelo Cx

hyprbars (compilado com o Hyprland), greetd, nftables, xdg-desktop-portal-hyprland e -gtk, gnome-keyring, bluez, cups, calamares (compilado pelo Cx, só na ISO) e os aplicativos da D21.
