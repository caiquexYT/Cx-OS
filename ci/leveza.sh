# Trecho do leve.sh (LEVEZA=1): a interface desenhada pelo processador (sem placa de vídeo) e a página de Leveza.
# shellcheck disable=SC2154
usar mover 1900 200
foto l-1-area
tecla meta_l-l 5;          foto l-2-bloqueio; digitar teste123; tecla ret 8
tecla meta_l 6;            foto l-3-menu;     tecla esc 2
tecla meta_l-ctrl-alt-shift-s 10; foto l-4-desempenho
tecla meta_l-e 8
tecla meta_l-tab 5;        foto l-5-visao-geral; tecla esc 2
usar baixar alt tocar tab; foto l-6-alt-tab; usar soltar alt; foto l-7-depois
# Quem levanta o Alt antes do Tab: o alternador tem de fechar do mesmo jeito.
usar baixar alt baixar tab; usar soltar alt; usar soltar tab; foto l-11-alt-antes; tecla meta_l-ctrl-alt-shift-t 8; tecla esc 2
tecla meta_l-a 4;          foto l-9-rapidas;  tecla esc 2
tecla meta_l-c 6;          foto l-10-modelos; tecla esc 2
tecla meta_l-ctrl-alt-shift-t 8
tecla alt-f4 3; tecla alt-f4 3
for l in en es; do
  tecla meta_l-ctrl-alt-shift-w 22
  foto l-$l-1-area
  tecla meta_l 6;                  foto l-$l-2-menu; tecla esc 2
  tecla meta_l-ctrl-alt-shift-s 10; foto l-$l-3-desempenho; tecla alt-f4 3
done
# A mesma barra, em tamanho real, pelo processador e pela placa, para comparar a letra.
convert "$R/l-1-area.png" -crop 420x56+1500+1024 "$R/barra-processador.png"
tecla meta_l-ctrl-alt-shift-v 20; usar mover 1900 200; foto l-8-pela-placa
convert "$R/l-8-pela-placa.png" -crop 420x56+1500+1024 "$R/barra-placa.png"
for b in barra-processador barra-placa; do echo "--- BASE64 $b"; base64 -w 120 "$R/$b.png"; echo "--- FIM-BASE64"; done
