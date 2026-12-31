# Trecho do leve.sh (LEVEZA=1): a interface desenhada pelo processador (sem placa de vídeo) e a página de Leveza.
# shellcheck disable=SC2154
usar mover 1900 200
foto l-1-area
tecla meta_l 6;            foto l-2-menu;    tecla esc 2
tecla meta_l-ctrl-alt-shift-s 10; foto l-3-desempenho
tecla meta_l-e 8
monitor "sendkey alt-tab 6000"; sleep 4; foto l-4-alt-tab; sleep 4
tecla alt-f4 3; tecla alt-f4 3
tecla meta_l-l 5;          foto l-5-bloqueio; digitar teste123; tecla ret 6
