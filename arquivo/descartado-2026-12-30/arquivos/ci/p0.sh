# Trecho do leve.sh: itens P0 da lista mestre que a VM prova (A-01, A-02, A-03, A-05, A-08, X-03).
# Cada toque roda o passo seguinte do cx-p0 (ci/teste-desktop.sh).
passo0() { tecla meta_l-ctrl-alt-shift-k 2; }
esperar_linha() { for _ in $(seq "$2"); do grep -q "^$1" "$S" && return 0; sleep 2; done; return 0; }

passo0; esperar_linha APPS: 150; foto 160-dez-apps
confere "A-02: dez programas de tipos diferentes abertos" "$(linha APPS)" 'total=1[0-9] '
confere "A-09: o app Electron abre em Wayland" "$(linha APPS)" 'xwayland_electron=0'
vistas=
for i in $(seq 10); do
  python3 -I "$AQUI/entrada.py" "$Q" baixar alt $(for _ in $(seq 9); do printf 'tocar tab esperar 0.3 '; done)
  [ "$i" != 1 ] || { sleep 1; foto 160b-alttab-nove-tabs; } # o cartão destacado tem de ser o último
  python3 -I "$AQUI/entrada.py" "$Q" soltar alt; sleep 2
  vistas="$vistas $(ler ATIVA meta_l-ctrl-alt-shift-l | sed 's/ATIVA: //')"
done
total=$(tr ' ' '\n' <<<"$vistas" | grep -v '^$' | sort -u | wc -l)
confere "A-02: o Alt+Tab passa por todas as janelas" "distintas=$total :$vistas" 'distintas=1[0-9] '
passo0; esperar_linha FECHADOS: 60

passo0; esperar_linha CICLOS: 150
confere "A-03: 20 ciclos de monitor sem perder janela" "$(linha CICLOS)" 'ok=20 janelas=3 hyprland=1'

for a in editor writer firefox; do
  passo0; sleep 20; tecla ctrl-o 8; foto "161-dialogo-$a"; passo0; sleep 2
  tecla esc 3
done
confere "A-05: tela cheia continua com diálogo no editor" "$(linha CHEIA5)" 'janelas_novas=[1-9] cheias=[1-9]'
confere "A-05: tela cheia continua com diálogo no Writer" "$(linha CHEIA7)" 'janelas_novas=[1-9] cheias=[1-9]'
confere "A-05: tela cheia continua com diálogo no Firefox" "$(linha CHEIA9)" 'janelas_novas=[1-9] cheias=[1-9]'

passo0; esperar_linha PRONTO: 40
passo0; for k in a b c d e f g h i j a b c d e f g h i j a b c d e f g h i j; do tecla "$k" 0.3; done; sleep 3; tecla ctrl-s 3
passo0; esperar_linha FUNDO: 30
confere "A-01: o que se digita não se perde com 20 avisos e um monitor" "$(linha DIGITADO)" 'DIGITADO: abcdefghijabcdefghijabcdefghij$'
echo "$(linha FUNDO) (janela nova aberta por programa em segundo plano)"

passo0; esperar_linha 'BANDEJA: depois' 60; foto 162-bandeja-depois-de-reiniciar
confere "A-08: ícones de bandeja aparecem, com o de um programa do Windows" "$(grep '^BANDEJA: antes' "$S" | tr -d '\r')" 'antes=([3-9]|[1-9][0-9]) windows=[1-9]'
confere "A-08: o ícone do programa do Windows tem imagem" "$(linha ICONE)" ' 1 32 32 4096'
c1=$(convert "$R/162-bandeja-depois-de-reiniciar.png" -format "%[fx:int(255*p{16,16}.r)]" info:)
c2=$(convert "$R/162-bandeja-depois-de-reiniciar.png" -format "%[fx:int(255*p{80,16}.r)]" info:)
confere "A-08: a janela que guarda o ícone não aparece no canto" "canto=$c1 ao_lado=$c2 dif=$((c1 > c2 ? c1 - c2 : c2 - c1))" 'dif=[0-9]$'
confere "A-08: e voltam depois de reiniciar a interface" "$(grep '^BANDEJA: depois' "$S" | tr -d '\r')" 'depois=([3-9]|[1-9][0-9]) windows=[1-9]'

passo0; esperar_linha FECHAR: 30
confere "A-08: fechar todas as janelas não derruba a ponte dos ícones" "$(linha SOBRA)" 'SOBRA: ponte=1 '
read -r _ fx fy < <(grep '^FECHAR:' "$S" | tail -1 | tr -d '\r')
usar mover "$fx" "$fy"; foto 163-fechar-vermelho
cor=$(convert "$R/163-fechar-vermelho.png" -format "%[fx:int(255*p{$fx,$((fy - 7))}.r)] %[fx:int(255*p{$fx,$((fy - 7))}.g)]" info:)
usar mover 960 500; foto 164-fechar-sem-ponteiro
cor2=$(convert "$R/164-fechar-sem-ponteiro.png" -format "%[fx:int(255*p{$fx,$((fy - 7))}.r)] %[fx:int(255*p{$fx,$((fy - 7))}.g)]" info:)
confere "X-03: o fechar fica vermelho só com o ponteiro em cima" "com=$(awk '{print ($1 > 150 && $2 < 90) ? "vermelho" : "outro"}' <<<"$cor") sem=$(awk '{print ($1 > 150 && $2 < 90) ? "vermelho" : "outro"}' <<<"$cor2") $cor | $cor2" 'com=vermelho sem=outro'
passo0; esperar_linha ZRAM: 70; foto 165-dez-abas
confere "M-05: memória comprimida ativa com 10 abas do navegador" "$(linha ZRAM)" 'zram0 zstd'
passo0; sleep 8
usar clicar 1500 300; for k in c a l c; do tecla "$k" 0.3; done; sleep 3; foto 166-digitar-na-area
passo0; esperar_linha MENU: 20
confere "X-10: digitar na área de trabalho vazia abre o menu pesquisando" "$(linha MENU)" 'MENU: [1-9]'
tecla esc 3
# A área de trabalho não pode levar o teclado de uma janela: nem com o ponteiro em cima, nem de uma janela nova.
passo0; sleep 10; usar mover 60 500; for k in a b c; do tecla "$k" 0.3; done; tecla ctrl-s 3
passo0; esperar_linha FOCO1: 20; foto 167-ponteiro-na-area
confere "A-01: o ponteiro sobre a área de trabalho não tira o teclado da janela" "$(linha FOCO1)" 'texto=abc menu=0'
usar clicar 60 500; passo0; sleep 10; for k in d e f; do tecla "$k" 0.3; done; tecla ctrl-s 3
passo0; esperar_linha FOCO2: 20
confere "A-01: janela aberta depois de um clique na área de trabalho recebe o teclado" "$(linha FOCO2)" 'texto=def menu=0'
passo0; esperar_linha LUGAR: 40
confere "A-06: o programa reabre no lugar e no tamanho em que foi fechado" "$(linha LUGAR)" 'LUGAR: 120,140 600,640 '
passo0; esperar_linha M19-FIM 150
confere "M-19: a interface aparece nas 12 combinações de resolução e escala" "total=$(grep -c '^ESCALA ' "$S")" 'total=12$'
passo0; sleep 4; foto 169-barra-a-esquerda; passo0 # X-02: e volta ao centro
passo0; esperar_linha ATSPI-FIM 60; grep '^ATSPI:' "$S" | tr -d '\r'
confere "M-12: o leitor de tela enxerga nomes de controles da interface" "$(grep -E '^ATSPI: (quickshell|qs) ' "$S" | tr -d '\r')" 'com_nome=([1-9][0-9]+|[5-9]) '
antes=$(ler ENERGIA meta_l-ctrl-alt-shift-n); tecla meta_l-alt-e 4; foto 168-modo-de-energia; depois=$(ler ENERGIA meta_l-ctrl-alt-shift-n)
confere "D-14: o atalho troca o modo de energia" "antes=${antes#ENERGIA: } depois=${depois#ENERGIA: }" 'antes=(balanced depois=power-saver|balanced depois=performance|performance depois=power-saver|power-saver depois=balanced)'
passo0; esperar_linha NOTEPAD: 80; sleep 2; tecla alt-a 4; foto 170-menu-do-wine
read -r jx jy < <(linha NOTEPAD | sed -n 's/^NOTEPAD: \([0-9]*\),\([0-9]*\).*/\1 \2/p') || true # sem resposta vira FALHOU
# O item marcado do menu "Arquivo" é azul; fora dele a janela é branca.
cor=$([ -n "$jy" ] && convert "$R/170-menu-do-wine.png" -format "%[fx:int(255*p{$((jx + 100)),$((jy + 30))}.r)] %[fx:int(255*p{$((jx + 100)),$((jy + 30))}.b)]" info:) || true
confere "X11: o menu de um programa do Windows abre junto da janela" "$jx,$jy $(awk '{print ($1 < 100 && $2 > 200) ? "junto" : "longe"}' <<<"$cor") $cor" ' junto '
tecla esc 2
passo0; esperar_linha MENUWINE: 20
passo0; esperar_linha GASTO: 40; foto 171-gastando
confere "M-14: a tela Desempenho mostra o programa que gasta processador" "$(linha GASTO)" ' [0-9]+:yes'
passo0; esperar_linha RELATORIO: 40; foto 172-relatorio
confere "D-34: o relatório com os erros abre para a pessoa ler" "$(linha RELATORIO)" 'relatorio-cxos.*erros=1'
passo0; esperar_linha OCR-PDF: 90; foto 173-ocr-pdf
confere "D-29: o leitor lê o texto de um app Electron por imagem" "$(linha OCR-ELECTRON)" 'leitura'
confere "D-29: e o de um PDF digitalizado" "$(linha OCR-PDF)" 'OCR-PDF: [^ ]*[Pp]apers.*leitura'
confere "D-28: o Orca fala (som gravado da saída; antes de ligar, silêncio)" "$(linha FALA)" 'antes=0 orca=([3-9]|[1-9][0-9]+)$'
esperar_linha OCR-FIM 30; passo0; esperar_linha IMPORTADOS: 60
confere "D-07: o Firefox importa os favoritos do Windows" "$(linha IMPORTADOS)" 'favoritos=1'
confere "D-07: o Firefox importa as senhas exportadas em CSV" "$(linha IMPORTADOS)" 'senhas=1$'
passo0; esperar_linha TECLADO: 30
tecla tab 1; tecla down 2; foto 174-ajustes-teclado; passo0; esperar_linha TECLADO34: 20
tecla tab 1; tecla down 2; passo0; esperar_linha TECLADO35: 20
confere "M-12: os Ajustes trocam de seção só com o teclado" "$(linha TECLADO34) $(linha TECLADO35)" ': tela'
passo0; esperar_linha ONDAS: 60; foto 180-ondas-na-bateria
confere "T-01: as ondas se mexem com placa e param na bateria" "$(linha ONDAS)" 'forcadas=mexe bateria=parado'
passo0; esperar_linha 'ESTADO: bateria' 30; foto 181-bateria-baixa
confere "N-07: bateria abaixo do nível liga o modo de economia" "$(grep -ao 'ECONOMIA: baixa=[a-z-]*' "$S")" 'baixa=power-saver'
passo0; esperar_linha ONDAS2: 40
confere "N-07: de volta à energia, o modo de antes, mesmo com a interface reiniciada" "$(grep -ao 'ECONOMIA2: depois=[a-z-]*' "$S")" 'depois=balanced'
confere "T-01: sem placa de vídeo as ondas ficam paradas" "$(grep -ao 'ONDAS2: semplaca=[a-z]*' "$S")" 'semplaca=parado'
passo0; esperar_linha 'ESTADO: rede' 30; foto 182-sem-rede
confere "M-18: sem rede" "$(grep -ao 'ESTADO: rede=[a-z]*' "$S")" 'rede=disabled'
passo0; esperar_linha 'ESTADO: som' 30; foto 183-sem-som
passo0; esperar_linha 'ESTADO: aviao' 30; foto 184-modo-aviao
passo0; esperar_linha 'ESTADO: atualizando' 40; foto 185-atualizando
passo0; esperar_linha 'ESTADO: fechado' 30; foto 185b-atualizando-na-barra
passo0; esperar_linha 'ESTADO: atualizou' 60
usar clicar 1386 274; sleep 45; foto 185c-em-dia # "Procurar" de verdade: em dia ou quantos pacotes
confere "M-18: procurar atualizações responde (0 há, 2 em dia)" "$(grep -ao 'PROCURA: codigo=[0-9]*' "$S")" 'codigo=[02]$'
confere "M-18: a atualização termina mesmo com os Ajustes fechados e a interface reiniciada" "$(grep '^ESTADO: atualizou' "$S" | tr -d '\r')" 'atualizou=ok'
passo0; esperar_linha 'ESTADO: disco' 30; foto 186-disco
passo0; esperar_linha 'ESTADO: travado' 40; foto 187-travado
confere "M-18: programa travado faz o Hyprland pedir o aviso de encerrar ou esperar (o desenho dele só se vê num PC)" "$(grep '^ESTADO: travado' "$S" | tr -d '\r')" 'travado=[1-9]'
passo0; esperar_linha 'ESTADO: livre' 30
tecla meta_l 2; for k in l e n t o; do tecla "$k" 0.2; done; tecla ret 3; foto 188-abrindo
passo0; esperar_linha ABRIU: 30
confere "M-18: o programa demorado aberto pelo menu chega a abrir" "$(linha ABRIU)" 'alculator'
tecla meta_l 2; tecla tab 1; tecla tab 1; foto 189-menu-teclado; tecla ret 2
passo0; esperar_linha TECLADO-MENU: 30
confere "M-12: o menu abre um fixado só com o teclado" "$(linha TECLADO-MENU)" 'TECLADO-MENU: [a-zA-Z]'
tecla meta_l-t 3; tecla right 1; tecla shift-f10 2; tecla down 1; tecla up 1; foto 189b-barra-teclado; tecla ret 4
passo0; esperar_linha TECLADO-BARRA: 30
confere "M-12: o menu de um app da barra abre e age só com o teclado" "$(linha TECLADO-BARRA)" 'TECLADO-BARRA: [a-zA-Z]'
tecla meta_l-v 3; tecla tab 1; tecla spc 2; tecla esc 1
passo0; esperar_linha COPIA: 30
tecla meta_l-v 3; foto 190-copiados; tecla down 1; tecla ret 2
passo0; esperar_linha COPIA2: 30
confere "M-12: a área de transferência funciona só com o teclado" "$(linha COPIA2)" 'COPIA2: primeiro'
tecla meta_l-a 3; tecla tab 1; foto 191-rapidas-teclado; tecla tab 1; tecla tab 1; tecla spc 3; foto 192-rapidas-acionado; tecla spc 2; tecla esc 2
tecla meta_l-n 3; tecla tab 1; tecla tab 1; tecla ret 2; foto 193-central-teclado; tecla esc 2
tecla meta_l-x 3; tecla down 1; tecla ret 3
passo0; esperar_linha TECLADO-RAPIDO: 30
confere "M-12: o menu do Super+X abre os Arquivos só com o teclado" "$(grep -ao 'TECLADO-RAPIDO: [A-Za-z.]*' "$S")" 'Nautilus'
tecla meta_l-ctrl-alt-w 6; tecla tab 1; tecla tab 1; foto 194-boas-vindas-teclado; tecla ret 3; foto 195-boas-vindas-depois-do-enter; tecla alt-f4 3
tecla meta_l-c 4; tecla tab 1; foto 196-modelos-teclado; tecla esc 2
passo0; esperar_linha '.*WIFIWIN: .*arquivo=' 60 # pode vir depois de códigos do terminal
confere "D-06: a rede Wi-Fi exportada do Windows conecta sem digitar a senha" "$(grep -ao 'WIFIWIN: .*arquivo=[0-9]*' "$S")" 'wlan0:connected:CasaCx arquivo=1'
grep '^ESCALA ' "$S" | tr -d '\r'

tecla meta_l-ctrl-alt-shift-m 2; esperar_linha RESTAURAR: 60
confere "M-10: cada parte muda, restaura e desfaz sem reabrir" "$(linha RESTAURAR)" 'ok=8 mesma_interface=sim'
esperar_linha MIGRADO: 30
confere "A-20: atualizar a versão guarda a configuração e escreve o relatório" "$(linha MIGRADO)" 'linha=1 antiga=nao nova=sim semerros=1'
esperar_linha NOMEANTIGO: 60
confere "T-06: nenhum ativo da Apple ou da Microsoft instalado" "$(linha PROPRIETARIOS)" 'PROPRIETARIOS: 0$'
confere "X-01: nome antigo só no crédito e na mudança da pasta" "$(linha NOMEANTIGO)" 'NOMEANTIGO: AjSobre.qml cxos-migrar $'
confere "M-07: os gestos de três e quatro dedos foram aceitos" "$(linha GESTOS)" 'GESTOS: ok'
passo0; esperar_linha LATENCIA: 150
confere "S-04: um app Electron minimiza, volta para a mesma área e continua aberto" "$(linha MINELECTRON)" 'antes=([0-9]+) guardado=special:minimized depois=\1 vivo=[1-9]'
grep -a '^LATENCIA-SEM:' "$S" | tail -1 || true
confere "N-01: com todos os núcleos ocupados, o programa em uso responde em até 50 ms (95% das teclas)" "$(grep -a '^LATENCIA:' "$S" | tail -1 | tr -d '\r')" 'amostras=60 .* p95=([0-9]|[1-4][0-9]|50) '
esperar_linha CONSUMO: 60 # a medição vem depois da de latência
confere "N-09: o programa que gastou processador aparece no consumo dos últimos 7 dias" "$(linha CONSUMO)" 'CONSUMO: [1-9][0-9]* [1-5]$'
esperar_linha GALERIA: 40; foto 161-galeria
confere "D-18: a galeria de fotos abre" "$(linha GALERIA)" 'GALERIA: janelas=[1-9]'
