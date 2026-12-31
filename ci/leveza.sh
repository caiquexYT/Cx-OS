# Trecho do leve.sh (LEVEZA=1): a interface desenhada pelo processador (sem placa de vídeo) e a página de Leveza.
# shellcheck disable=SC2154
usar mover 1900 200
foto l-1-area
tecla meta_l-l 5;          foto l-2-bloqueio; digitar teste123; tecla ret 8
tecla meta_l 6;            foto l-3-menu;     tecla esc 2
tecla meta_l-ctrl-alt-shift-s 10; foto l-4-desempenho
tecla meta_l-e 8
tecla meta_l-tab 5;        foto l-5-visao-geral; tecla esc 2
monitor "sendkey alt-tab 6000"; sleep 4; foto l-6-alt-tab; sleep 6
foto l-7-depois
tecla meta_l-ctrl-alt-shift-t 8
