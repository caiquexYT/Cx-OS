# Modo "opcoes" da ISO, no sistema instalado (incluído por instalar-vm.sh): cada opção dos painéis faz
# efeito, continua fazendo depois de reiniciar o computador de verdade, e volta ao de fábrica.
# Os valores de cada botão dos painéis que precisam do clique de verdade são clicados pela tela.
entrar() { python3 -I "$AQUI/serial.py" "$SERIAL" "$SENHA" "$@"; }
rodar() { entrar "$@" || true; }
o() { rodar "cx-opcoes $*"; }
passou() { echo "PASSOU opções: $1"; }
falhou() { instalou=nao; echo "FALHOU opções: $1"; }
# nome, texto, padrão (grep -E); com "nao" no fim, o padrão não pode aparecer
tem() {
  if grep -qE -- "$3" <<<"$2"; then [ "${4:-}" != nao ] && passou "$1" || falhou "$1"
  else [ "${4:-}" = nao ] && passou "$1" || falhou "$1"; fi
}
recorte() { convert "$R/$1.png" -crop "$2" +repage "$3"; }
# pontos diferentes entre duas capturas numa região (LxA+X+Y)
pontos() {
  recorte "$1" "$3" /tmp/a.png; recorte "$2" "$3" /tmp/b.png
  compare -metric AE -fuzz "${4:-8%}" /tmp/a.png /tmp/b.png null: 2>&1 | awk '{printf "%d", $1}' || true
}
# nome, captura, captura, região[, mínimo de pontos, tolerância de cor]
mudou() { local n; n=$(pontos "$2" "$3" "$4" "${6:-}"); if [ "$n" -gt "${5:-150}" ]; then passou "$1 ($n pontos)"; else falhou "$1: só $n pontos mudaram"; fi; }
igual() { local n; n=$(pontos "$2" "$3" "$4" "${5:-}"); if [ "$n" -le 150 ]; then passou "$1 ($n pontos)"; else falhou "$1: $n pontos mudaram"; fi; }
# o relógio da barra (hora e data pequenas) só é lido bem ampliado; o segundo argumento é a altura na tela
ler_relogio() { recorte "$1" "200x60+1720+${2:-1020}" /tmp/c.png; convert /tmp/c.png -colorspace Gray -resize 500% /tmp/ocr.png; tesseract --psm 6 /tmp/ocr.png - 2>/dev/null || true; }
# Duas leituras (a segunda invertida e maior): desenhada pelo processador, a letra miúda escapa de uma só.
ler_tela() { recorte "$1" "$2" /tmp/c.png; for op in "-resize 200%" "-negate -resize 300%"; do convert /tmp/c.png -colorspace Gray $op /tmp/ocr.png; tesseract /tmp/ocr.png - 2>/dev/null || true; done; }
# só a caixa de pesquisa da barra, ampliada: basta para saber que ela está lá
ler_caixa() { recorte "$1" 230x44+710+1030 /tmp/c.png; convert /tmp/c.png -colorspace Gray -negate -resize 400% /tmp/ocr.png; tesseract --psm 7 /tmp/ocr.png - 2>/dev/null || true; }
# tela de bloqueio: letra clara ou escura conforme o tema, então lê das duas formas
ler_bloqueio() {
  ler_tela "$1" 1920x1080+0+0
  convert "$R/$1.png" -colorspace Gray -resize 200% -level 50%,100% -negate /tmp/ocr2.png; tesseract /tmp/ocr2.png - 2>/dev/null || true
  # o relógio grande se lê melhor reduzido
  convert "$R/$1.png" -colorspace Gray -resize 50% /tmp/ocr3.png; tesseract /tmp/ocr3.png - 2>/dev/null || true
}
barra=1920x60+0+1020
icones=1700x60+0+1020 # a barra sem o relógio, que muda sozinho a cada minuto
relogio_barra=200x60+1720+1020

tecla esc 2; tecla alt-f4 3 # o menu Iniciar e as boas-vindas do primeiro login
rodar 'pkill -x hypridle; true' # sem isto a tela apaga no meio das capturas
sleep 5; foto 43-fabrica
t="$(ler_caixa 43-fabrica) $(ler_tela 43-fabrica $barra) $(ler_relogio 43-fabrica)"; echo "$t"
tem "controle: a barra de fábrica tem a pesquisa e a data" "$(tr '\n' ' ' <<<"$t")" 'Pesq.*202[0-9]'
# um arquivo recente, para o menu ter o que mostrar
rodar 'a=$(date -u +%Y-%m-%dT%H:%M:%SZ); printf "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<xbel version=\"1.0\">\n<bookmark href=\"file:///home/cx/Relatorio%%20da%%20escola.txt\" added=\"%s\" modified=\"%s\" visited=\"%s\">\n</bookmark>\n</xbel>\n" $a $a $a > ~/.local/share/recently-used.xbel; touch "$HOME/Relatorio da escola.txt"'
usar clicar 673 1054; sleep 4; foto 43-menu-fabrica; tecla esc 2
t=$(ler_tela 43-menu-fabrica 1920x1080+0+0); tem "controle: o menu de fábrica mostra os recentes" "$t" 'escola'; tem "controle: o título do menu é lido" "$t" 'Fixados'
o "ipc lock lock"; sleep 5; foto 43-bloqueio-fabrica
digitar "$SENHA"; tecla ret 6

# --- Antes de reiniciar. Primeiro um widget arrastado pelo título: o lugar novo tem de continuar depois.
o "mudar mostrarNotas=true mostrarUso=true mostrarCalendario=true mostrarFotos=true"; sleep 4; foto 44-antes-de-arrastar
usar arrastar 1700 500 1300 700; sleep 3; foto 44-widgets
g=$(rodar 'grep -o "\"calendario[XY]\": *[0-9.]*" ~/.config/cxos/usuario/ajustes.json | tr -d " " | tr "\n" " "'); echo "$g"
tem "arrastar o calendário grava o lugar novo" "$g" '"calendarioX":0\.[0-7]'
# Depois muda o resto de uma vez.
o "mudar tema='\"claro\"' destaque='\"#7455b5\"' altoContraste=true textoEscala=1.25 cursorTamanho=48 fonte='\"Noto Serif\"'" \
  "material='\"vidro\"' movimento='\"nenhum\"' cantos='\"quadrado\"' sombras=true opacidadeJanelas=0.8 borda=3 bordaDestaque=true" \
  "tituloAltura='\"grande\"' botoesEsquerda=true tituloCentro=true barraTopo=true barraAltura='\"grande\"'" \
  "iconeTamanho='\"grande\"' mostrarPesquisa=false mostrarData=false mostrarRecentes=false avisoSegundos=2" \
  "bloqueioData=false bloqueioAvatar=false bloqueioRelogio='\"grande\"' bloqueioFundo='\"cor\"' corFundo='\"#800000\"'" \
  "temaIcones='\"Adwaita\"'"
sleep 15 # o estilo de ícones reabre a interface
conferir_sistema() { # quando
  local s; s=$(rodar 'cx-opcoes ler'); echo "$s"
  tem "$1: cantos quadrados" "$s" '^decoration:rounding = int: 3'
  tem "$1: sombras" "$s" '^decoration:shadow:enabled = (int|bool): (1|true)'
  tem "$1: vidro (desfoque)" "$s" '^decoration:blur:enabled = (int|bool): (1|true)'
  tem "$1: opacidade das janelas" "$s" '^decoration:active_opacity = float: 0\.80'
  tem "$1: borda grossa" "$s" '^general:border_size = int: 3'
  tem "$1: borda na cor de destaque" "$s" '^general:col.active_border = .*7455b5'
  tem "$1: sem animações" "$s" '^animations:enabled = (int|bool): (0|false)'
  tem "$1: barra de título grande" "$s" '^plugin:hyprbars:bar_height = int: 44'
  tem "$1: título no centro" "$s" '^plugin:hyprbars:bar_text_align = str: center'
  tem "$1: botões à esquerda" "$s" '^plugin:hyprbars:bar_buttons_alignment = str: left'
  tem "$1: fonte das janelas" "$s" '^plugin:hyprbars:bar_text_font = str: Noto Serif'
  tem "$1: tema claro nos apps" "$s" '^color-scheme = default'
  tem "$1: cor de destaque nos apps" "$s" '^accent-color = purple'
  tem "$1: ícones nos apps" "$s" '^icon-theme = Adwaita'
  tem "$1: fonte nos apps" "$s" '^font-name = Noto Serif 11'
  tem "$1: texto maior" "$s" '^text-scaling-factor = 1\.25'
  tem "$1: alto contraste" "$s" '^high-contrast = true'
  tem "$1: ponteiro grande" "$s" '^cursor-size = 48'
  tem "$1: barra em cima e alta" "$s" '^reservado = 0 [5-9][0-9] 0 0'
}
conferir_sistema "na hora"
rodar 's systemctl reboot'
sleep 75; digitar "$SENHA"; tecla ret 40
rodar 'for i in $(seq 90); do pgrep -f "[c]x\.qml" >/dev/null && break; sleep 2; done; pkill -x hypridle; true'
sleep 15; foto 45-depois-de-reiniciar
conferir_sistema "depois de reiniciar"
s=$(rodar 'cx-opcoes ler')
tem "depois de reiniciar: o ponteiro grande vale para os programas" "$s" '^XCURSOR_SIZE = 48'
t=$(ler_tela 45-depois-de-reiniciar 1920x70+0+0); echo "$t"
tem "controle: a barra de cima é lida" "$t" '[0-2]?[0-9]:[0-5][0-9]'
tem "depois de reiniciar: barra sem a pesquisa" "$t" 'Pesquisar' nao
tem "depois de reiniciar: barra sem a data" "$t $(ler_relogio 45-depois-de-reiniciar 0)" '202[0-9]' nao
tem "depois de reiniciar: as boas-vindas fechadas no X não voltam" "$(ler_tela 45-depois-de-reiniciar 1920x900+0+0)" 'Bem-vindo' nao
g2=$(rodar 'grep -o "\"calendario[XY]\": *[0-9.]*" ~/.config/cxos/usuario/ajustes.json | tr -d " " | tr "\n" " "')
[ "$(grep -o '"calendario.*' <<<"$g2")" = "$(grep -o '"calendario.*' <<<"$g")" ] && passou "depois de reiniciar: o widget continua no lugar" || falhou "depois de reiniciar: o widget mudou de lugar ($g2)"
foto 45-widgets
# O menu agora abre a partir da barra em cima.
o "ipc drawers toggle launcher"; sleep 4; foto 45-menu; tecla esc 2
t=$(ler_tela 45-menu 1920x1080+0+0); tem "controle: o menu abriu" "$t" 'Fixados'
tem "depois de reiniciar: menu sem os recentes" "$t" 'escola' nao
# depois de reiniciar o ponteiro nasce no meio da tela, em cima da hora
o "ipc lock lock"; sleep 5; usar mover 1800 100; sleep 1; foto 45-bloqueio
ano='202[0-9]' # não o ano de quem roda o teste: na virada a VM (São Paulo) ainda está no ano anterior
tem "controle: o bloqueio de fábrica mostra a data" "$(ler_bloqueio 43-bloqueio-fabrica)" "$ano"
t=$(ler_bloqueio 45-bloqueio); tem "controle: o bloqueio escolhido é lido (a hora)" "$t" '[0-2]?[0-9]:[0-5][0-9]'
tem "depois de reiniciar: bloqueio sem a data" "$t" "$ano" nao
cor=$(convert "$R/45-bloqueio.png" -crop 100x100+20+20 +repage -resize 1x1\! -format '%[fx:int(255*r)] %[fx:int(255*g)] %[fx:int(255*b)]' info:)
awk '{exit !($1 > 2 * $2 + 20 && $1 > 2 * $3 + 20)}' <<<"$cor" && passou "depois de reiniciar: fundo do bloqueio na cor escolhida ($cor)" || falhou "o fundo do bloqueio não é a cor escolhida ($cor)"
digitar "$SENHA"; tecla ret 8
o avisar; sleep 1; a=$(rodar 'cx-opcoes avisos'); sleep 6; b=$(rodar 'cx-opcoes avisos')
tem "aviso aparece" "$a" 'avisos=[1-9]'
tem "com 2 segundos, o aviso some" "$b" 'avisos=0'
o "mudar avisoSegundos=30"; o avisar; sleep 9; b=$(rodar 'cx-opcoes avisos')
tem "com 30 segundos, o aviso fica" "$b" 'avisos=[1-9]'

# --- Voltar ao padrão: tudo de fábrica de novo.
o "restaurar cores fundo barra janelas letras icones bloqueio widgets"; sleep 15
s=$(rodar 'cx-opcoes ler'); echo "$s"
tem "restaurar: cantos, borda e barra de título de fábrica" "$(tr '\n' ';' <<<"$s")" 'rounding = int: 12;.*border_size = int: 1;.*bar_height = int: 36;'
tem "restaurar: sem sombra e sem vidro" "$(tr '\n' ';' <<<"$s")" 'shadow:enabled = (int|bool): (0|false);.*blur:enabled = (int|bool): (0|false);'
tem "restaurar: tema escuro, fonte e ponteiro de fábrica" "$(tr '\n' ';' <<<"$s")" 'color-scheme = prefer-dark;.*font-name = Open Sans 11;.*cursor-size = 24;'
tem "restaurar: barra embaixo" "$s" '^reservado = 0 0 0 [1-9]'
sleep 5; foto 46-restaurado
t="$(ler_caixa 46-restaurado) $(ler_tela 46-restaurado $barra) $(ler_relogio 46-restaurado)"; echo "restaurado, lido na barra: $t"; tem "restaurar: a pesquisa e a data voltam" "$(tr '\n' ' ' <<<"$t")" 'Pesq.*202[0-9]'

# --- Uma opção por vez, olhando a tela.
o "mudar segundos=true"; sleep 3; foto 46-segundos-a; sleep 3; foto 46-segundos-b
mudou "segundos na barra: o relógio anda" 46-segundos-a 46-segundos-b $relogio_barra 25 # um dígito só: ~130 pontos pela placa, ~45 pelo processador
o "mudar segundos=false barraCentro=false"; sleep 3; foto 46-a-esquerda
mudou "ícones à esquerda" 46-restaurado 46-a-esquerda $icones
o "mudar barraCentro=true ocultarBarra=true"; sleep 4
tem "ocultar a barra libera a tela" "$(rodar 'cx-opcoes ler')" '^reservado = 0 0 0 [0-9]$'
o "mudar ocultarBarra=false densidade='\"compacta\"'"; sleep 3; a=$(rodar 'cx-opcoes ler' | sed -n 's/^reservado = 0 0 0 //p')
o "mudar densidade='\"confortavel\"'"; sleep 3; b=$(rodar 'cx-opcoes ler' | sed -n 's/^reservado = 0 0 0 //p')
[ "${a%%[!0-9]*}" -lt "${b%%[!0-9]*}" ] 2>/dev/null && passou "densidade muda a altura da barra ($a, $b)" || falhou "densidade não mudou a altura ($a, $b)"
o "mudar densidade='\"normal\"' simbolos='\"arredondado\"' simbolosCheios=true"; sleep 4; foto 46-simbolos
mudou "desenho dos ícones da barra" 46-restaurado 46-simbolos 220x60+1600+1020 40
o "mudar simbolos='\"fluent\"' simbolosCheios=false material='\"vidro\"' opacidadeVidro=1"; sleep 3; foto 46-vidro-opaco
o "mudar opacidadeVidro=0.5"; sleep 3; foto 46-vidro-transparente
# vidro escuro sobre papel escuro: a diferença é pequena, então a tolerância de cor é de 1%
mudou "opacidade do vidro" 46-vidro-opaco 46-vidro-transparente $icones 150 1%
o "mudar material='\"solido\"' opacidadeVidro=0.85 mostrarNotas=true widgetsOpacidade=1"; sleep 3; foto 46-notas
o "mudar widgetsOpacidade=0.5"; sleep 3; foto 46-notas-transparente
mudou "opacidade dos widgets" 46-notas 46-notas-transparente 300x220+1600+80
o "mudar mostrarNotas=false widgetsOpacidade=1"
# Porta-retrato trocando sozinho a cada minuto.
rodar 'mkdir -p ~/Imagens && cp /etc/xdg/quickshell/cxos/assets/dunas.webp /etc/xdg/quickshell/cxos/assets/orbita.webp ~/Imagens/'
o "mudar mostrarFotos=true fotosMinutos=1"; sleep 5; foto 47-foto-a; sleep 65; foto 47-foto-b
# fotos e papel escuros: comparar com tolerância de cor de 1%
mudou "porta-retrato troca em 1 minuto" 47-foto-a 47-foto-b 300x220+20+600 150 1%
o "mudar mostrarFotos=false"
# Ondas animadas: nesta máquina sem placa de vídeo, só com a variável que o teste usa.
o "reabrir CXOS_ANIMAR=1"; foto 47-ondas-a; sleep 4; foto 47-ondas-b
mudou "fundo animado se mexe" 47-ondas-a 47-ondas-b 600x300+0+600 150 1%
o "mudar animarFundo=false"; sleep 3; foto 47-parado-a; sleep 4; foto 47-parado-b
igual "fundo animado desligado fica parado" 47-parado-a 47-parado-b 600x300+0+600 1%
o "mudar animarFundo=true"; o reabrir

# --- Escolhas dos Ajustes sem comando: captura, gravação, luz noturna e Não perturbe.
o "gravar capFormato='\"jpg\"' capPasta='\"/home/cx/cxfotos\"' capCopiar=false capAtraso=0" \
  "gravFps=60 gravAltura=720 gravFormato='\"mkv\"' gravSistema=false gravMic=false gravPasta='\"/home/cx/cxvideos\"'" \
  "luzNoturna=true temperaturaNoturna=3500 naoPerturbe=true"
tem "luz noturna: ligada na temperatura escolhida depois de reabrir" "$(rodar 'pgrep -a hyprsunset')" 'hyprsunset --temperature 3500'
o avisar; sleep 2; tem "Não perturbe: o aviso não aparece" "$(o avisos)" 'avisos=0'
rodar 'wl-copy --clear; true'
tecla meta_l-print 6
tem "captura: formato e pasta escolhidos" "$(rodar 'ls ~/cxfotos; echo; wl-paste --list-types 2>&1')" '\.jpg'
tem "captura: sem copiar, quando desligado" "$(rodar 'wl-paste --list-types 2>&1')" '^image/' nao
o "ipc captura rapida"; sleep 7; o "ipc captura rapida"; sleep 6
s=$(rodar 'f=$(ls -t ~/cxvideos/* | head -1); echo "$f"; ffprobe -v error -show_entries stream=codec_type,codec_name,height,r_frame_rate -of compact "$f"')
echo "$s"
tem "gravação: MKV na pasta escolhida" "$s" '/cxvideos/.*\.mkv'
tem "gravação: 720p a 60 quadros" "$(grep -a video <<<"$s")" 'height=720.*r_frame_rate=(60/1|125/2)' # o MKV marca o tempo em ms: 60 quadros saem como 62,5
tem "gravação: sem som, com o som desligado" "$s" 'codec_type=audio' nao
o "gravar capSalvar=false capCopiar=true capAtraso=3"
rodar 'wl-copy --clear; true'; antes=$(rodar 'ls ~/cxfotos | wc -l' | grep -x '[0-9][0-9]*')
tecla meta_l-e 8; tecla alt-print 6; tecla alt-f4 3
tem "captura: sem salvar, quando desligado" "$(rodar 'ls ~/cxfotos | wc -l')" "^$antes\$"
tem "captura: e a imagem vai para a área de transferência" "$(rodar 'wl-paste --list-types 2>&1')" '^image/png'
o "ipc captura abrir foto"; a=$(rodar 'hyprctl layers | grep -c cxos-selecao'); sleep 5; b=$(rodar 'hyprctl layers | grep -c cxos-selecao')
tem "captura: o atraso de 3 segundos segura a tela de escolha" "$a" '^0$'
tem "captura: e depois ela abre" "$b" '^[1-9]'
tecla esc 3
# A lupa amplia e volta ao normal.
tecla meta_l-equal 2; tem "lupa: Super+= amplia" "$(rodar 'hyprctl getoption cursor:zoom_factor')" 'float: 1\.5'
tecla meta_l-esc 2; tem "lupa: Super+Esc volta ao normal" "$(rodar 'hyprctl getoption cursor:zoom_factor')" 'float: 1\.0'
# Sozinho, sem ninguém mexer: bloquear em 1 minuto e apagar a tela em 2.
o "gravar bloquearMin=1 telaMin=2 capSalvar=true capAtraso=0 naoPerturbe=false luzNoturna=false"
c=$(rodar 'grep -w "^ *timeout" ~/.config/hypr/hypridle.conf | tr -d " " | tr "\n" ";"'); echo "$c" # sem as linhas "on-timeout"
tem "energia: os tempos escolhidos vão para o arquivo depois de reabrir" "$c" 'timeout=60;timeout=120;'
sleep 75
tem "energia: bloqueia sozinho no tempo escolhido" "$(o 'ipc lock travado')" '^true'
sleep 70
tem "energia: apaga a tela no tempo escolhido" "$(rodar 'hyprctl monitors -j | grep dpmsStatus')" 'false'
tecla shift 3; digitar "$SENHA"; tecla ret 8
o "gravar bloquearMin=10 telaMin=15"

# --- Pelos botões do Super+C (o comando reaplica tudo e esconderia um botão que não aplica).
acha() { # captura, padrão: centro vertical da primeira palavra do painel, abaixo das abas
  recorte "$1" 660x1080+1260+0 /tmp/p.png
  tesseract /tmp/p.png - tsv 2>/dev/null | awk -F'\t' -v p="$2" '$8 > 260 && $12 ~ p {print int($8 + $10 / 2); exit}' || true
}
pelo_painel() { # aba, palavra da linha, nome
  o "ipc modelos editar $1"; sleep 4; foto "48-$1"
  local y; y=$(acha "48-$1" "$2")
  if [ -z "$y" ]; then falhou "$3: não achei a linha no painel"; return 1; fi
  usar clicar 1740 "$y"; sleep 1; tecla down 1; tecla ret 3; foto "48-$1-depois"
}
if pelo_painel janelas 't.tulo' "barra de título"; then
  tem "pelo Super+C: a barra de título grande vale na hora" "$(rodar 'cx-opcoes ler')" '^plugin:hyprbars:bar_height = int: 44'
fi
tecla esc 2; tecla esc 2
if pelo_painel letras 'ponteiro' "tamanho do ponteiro"; then
  tem "pelo Super+C: o tamanho do ponteiro fica gravado para o próximo início" "$(rodar 'cx-opcoes ler')" '^cx_cursor = 32'
fi
tecla esc 2; tecla esc 2
o "restaurar janelas letras"

l=$(rodar 's /usr/local/bin/cx-log-shell'); echo "$l"
tem "interface: nenhum erro de QML/JS" "$l" 'LOG-SHELL: instancias=[1-9][0-9]* linhas=[1-9][0-9]* erros=0'
