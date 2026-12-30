# Trecho do leve.sh: captura e gravação de tela como a pessoa usa (atalhos e mouse). Os comandos de
# dentro (cx-cap, cx-editar, cx-fundo-cap, cx-ocr) vêm do teste-desktop.sh.
# shellcheck disable=SC2154
cap() { ler cap meta_l-ctrl-alt-1; }
num() { cap | grep -o " $1=[0-9]*" | cut -d= -f2 || true; }
tem() { confere "captura: $1" "$(cap)" "$2" "${3:-}"; } # nome, padrão, [nao]

f=$(num fotos); f=${f:-0}
tecla meta_l-shift-s 4; tem "Super+Shift+S abre a escolha" 'camadas=[^=]*cxos-selecao'; foto 140-escolha
usar arrastar 300 300 900 700; foto 141-retangulo; tecla ret 4
tem "retângulo salvo e copiado" "fotos=$((f + 1)) .*clip=image/png"
tecla meta_l-shift-s 4; tecla esc 3; tem "Esc cancela sem salvar" "fotos=$((f + 1)) "
tecla meta_l-shift-s 4; tecla l 1; usar arrastar 400 300 800 650; foto 142-forma-livre; tecla ret 5
tem "forma livre salva" "fotos=$((f + 2)) "
tecla meta_l-print 5; foto 141b-aviso; tem "Super+PrtScn salva a tela inteira" "fotos=$((f + 3)) "
tecla meta_l-e 8; tecla alt-print 5; tem "Alt+PrtScn salva a janela" "fotos=$((f + 4)) "
tecla meta_l-alt-print 4; usar mover 960 500; foto 143-janela; usar clicar 960 500; sleep 3
tem "escolher a janela com o mouse" "fotos=$((f + 5)) "
tecla alt-f4 3

# Gravar uma área, ligar o microfone durante e parar pelo mesmo atalho.
v=$(num videos); v=${v:-0}
tecla meta_l-ctrl-alt-2 1
tecla meta_l-shift-r 4; tem "Super+Shift+R abre a escolha" 'camadas=[^=]*cxos-selecao'
usar arrastar 200 200 1000 700; tecla ret 5
tem "gravando a área" 'gravar=gravando_.*cxos-gravando'; foto 144-gravando
tecla meta_l-alt-m 3; tecla meta_l-shift-r 5; foto 145-previa; sleep 10; foto 145b-previa-no-fim
tem "gravação salva em MP4 com som" "videos=$((v + 1)) dur=([2-9]|[1-9][0-9]+) som=h264,aac"
tem "o vídeo gravado tem imagem" "luz=(1[0-9][0-9]|2[0-9][0-9]) "
tecla alt-f4 3

# Gravação rápida com pausa: o tempo parado não entra no arquivo.
tecla meta_l-ctrl-alt-2 1
tecla meta_l-alt-r 6; tem "Super+Alt+R grava o monitor" 'gravar=gravando_'
tecla meta_l-ctrl-alt-3 8; tem "pausar" 'gravar=pausado_'
tecla meta_l-ctrl-alt-3 5; tecla meta_l-alt-r 10
tem "gravação rápida salva, com o som do computador" "videos=$((v + 2)) dur=[0-9]+ som=h264,aac, vol=-([0-9]|[1-5][0-9]) "
d=$(num dur); if [ "${d:-99}" -le 16 ]; then echo "PASSOU captura: a pausa não entra no arquivo (${d}s)"; else echo "FALHOU captura: pausa entrou no arquivo (${d}s)"; falhou=1; fi
tecla alt-f4 3

# Painel (Super+G) e gravação em segundo plano.
tecla meta_l-g 5; tem "Super+G abre o painel" 'camadas=[^=]*cxos-menu'; foto 146-painel; tecla esc 3
tecla meta_l-ctrl-alt-5 20; tecla meta_l-alt-g 8
tem "Super+Alt+G salva os últimos momentos" "videos=$((v + 3)) "
tecla meta_l-ctrl-alt-5 4; tecla alt-f4 3

# Editor: riscar e salvar como outra imagem; o original continua lá.
f=$(num fotos)
tecla meta_l-ctrl-alt-4 6; foto 147-editor
usar arrastar 500 400 900 600; sleep 1; foto 148-editor-riscado; tecla ctrl-s 6
tem "editor salva uma cópia" "fotos=$((f + 1)) "
tecla alt-f4 3

# Escala 150%: a área escolhida sai com os pixels de verdade (600x400), não com os lógicos (400x267).
tecla meta_l-ctrl-alt-9 8
tecla meta_l-shift-s 4; foto 150-escala; usar arrastar 300 300 900 700; tecla ret 4
tem "escala 150%: imagem com os pixels da área" 'dim=(59[0-9]|60[0-9]),(39[0-9]|40[0-9]) '
tecla meta_l-ctrl-alt-9 8

# Duas telas (a segunda virtual): a escolha aparece nas duas e Super+PrtScn junta as duas.
# Sem mouse aqui: com duas telas o ponteiro da VM passa a valer para o conjunto.
tecla meta_l-ctrl-alt-0 8
tecla meta_l-shift-s 4; tem "duas telas: a escolha aparece nas duas" 'selecoes=2 '; tecla esc 3
tecla meta_l-print 6; tem "duas telas: Super+PrtScn junta as duas" 'dim=3[0-9]{3},'
tecla meta_l-ctrl-alt-0 8

# A página dos Ajustes.
tecla meta_l-ctrl-alt-8 8; atalho "Ajustes abre Captura e gravação" 'janela=org\.quickshell'; foto 151-ajustes-captura; tecla alt-f4 3

# Texto da imagem (no próprio computador) e o dicionário em português.
tecla meta_l-shift-t 4; usar arrastar 100 100 1200 600; tecla ret 15; foto 149-texto; tecla alt-f4 3
tecla meta_l-ctrl-alt-6 2; esperar '^DICIONARIO:' 40 || true
confere "texto da imagem em português" "$(grep '^OCR:' "$S" | tail -1 | tr -d '\r')" 'Ação e [Ii]nforma(ç|c)(ã|a)o no Cx OS em 2026' # o leitor às vezes perde um acento (PROBLEMAS-CONHECIDOS)
confere "D-17: código QR de uma imagem vira texto" "$(grep '^QR:' "$S" | tail -1 | tr -d '\r')" 'QR: Cx OS leu o codigo 4721'
confere "D-17: gravador de voz, calendário e relógio instalados" "$(grep '^ESSENCIAIS:' "$S" | tail -1 | tr -d '\r')" 'ESSENCIAIS: 3'
confere "dicionário pt-BR instalado" "$(grep '^DICIONARIO:' "$S" | tail -1 | tr -d '\r')" 'pt_BR.dic IDIOMAS:.* por'
