# Só no pendrive: o usuário "cx" entra direto na área de trabalho. O instalador apaga este arquivo.
# O "zz" é proposital: precisa rodar depois de locale.sh, senão a sessão fica em inglês.
if [ -d /run/archiso ] && [ "$(id -un)" = cx ] && [ "$(tty)" = /dev/tty1 ]; then
  export CXOS_AO_VIVO=1
  exec start-hyprland
fi
