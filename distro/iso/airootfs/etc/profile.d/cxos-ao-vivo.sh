# Só no pendrive: o usuário "cx" entra direto na área de trabalho. O instalador apaga este arquivo.
if [ -d /run/archiso ] && [ "$(id -un)" = cx ] && [ "$(tty)" = /dev/tty1 ]; then
  export CXOS_AO_VIVO=1
  exec start-hyprland
fi
