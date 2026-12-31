# Trecho do leve.sh (VISUAL=1): as mesmas telas no visual de hoje e em cada visual pronto, para escolher.
# shellcheck disable=SC2154
for v in hoje fluent adwaita breeze ondas; do
  if [ $v != hoje ]; then tecla meta_l-ctrl-alt-shift-q 30; fi
  if [ $v = ondas ]; then sleep 15; fi
  usar mover 1900 200
  foto v-$v-1-area
  tecla meta_l 6;            foto v-$v-2-menu;     tecla esc 2
  tecla meta_l-a 4;          foto v-$v-3-rapidas;  tecla esc 2
  tecla meta_l-ctrl-alt-o 8; foto v-$v-4-ajustes;  tecla alt-f4 3
  tecla meta_l-l 5;          foto v-$v-5-bloqueio; digitar teste123; tecla ret 6
done
tecla meta_l-ctrl-alt-shift-q 5
