# Trecho do leve.sh: o notch, pelo mouse e pelo teclado. Cada toque roda o passo seguinte do cx-notch
# (ci/notch-dentro.sh, na VM); "PASSOU"/"FALHOU" por linha e uma captura de cada estado.
# shellcheck disable=SC2154
passo() { tecla meta_l-ctrl-alt-shift-q 2; }
linha() { grep -a "^$1:" "$S" | tail -1 | tr -d '\r' || true; }
esperar_linha() { for _ in $(seq "$2"); do grep -qa "^$1:" "$S" && return 0; sleep 2; done; echo "faltou: $1"; falhou=1; return 0; }
# nome, linha, o que tem de aparecer nela
confere() {
  if grep -qE -- "$3" <<<"$2"; then echo "PASSOU $1"; else echo "FALHOU $1: $2"; falhou=1; fi
}
# roda o passo e espera a linha dele: rodar RÓTULO [segundos/2]
rodar() { passo; esperar_linha "$1" "${2:-30}"; }
T=Virtual-1

tecla esc 2
rodar PRONTO1; tecla meta_l-up 3
rodar REPOUSO; foto n01-repouso
confere "N-02/D-01: repouso, sem relógio rodando" "$(linha REPOUSO)" "telas=$T:repouso\[\] relogios=0 "
confere "N-01: faixa de 8 px reservada e janela maximizada abaixo dela" "$(linha REPOUSO)" 'janela=[01],4[45]:.* nivel=2 xywh=900,0,120,8 faixa=1'
usar mover 960 3
rodar MOUSE; foto n02-mouse-em-cima
confere "N-02: o mouse em cima abre" "$(linha MOUSE)" "$T:expandido\[vazio\]"
usar mover 960 500
rodar FORA
confere "N-02: tirar o mouse fecha" "$(linha FORA)" "$T:repouso\[\]"

# Música (F-01, T-02).
rodar MUSICA 40; foto n03-musica
confere "F-01: tocar abre o notch com título e capa" "$(linha MUSICA)" "expandido\[midia\] relogios=1 .*Faixa_um capa=(file:/|data:im)"
rodar MUSICA-DEPOIS
confere "F-01/D-01: depois do tempo volta ao repouso, sem relógio" "$(linha MUSICA-DEPOIS)" "$T:repouso\[\] relogios=0 "
usar mover 960 3; sleep 1; usar clicar 1066 38
rodar PAUSOU; foto n04-musica-pausada
confere "F-01: o botão pausa" "$(linha PAUSOU)" 'PAUSOU: Paused'
usar clicar 1110 38
rodar PROXIMA
confere "F-01: o botão próxima troca a faixa" "$(linha PROXIMA)" 'Faixa_dois'
usar mover 100 500; sleep 6
tecla meta_l-j 2
rodar TECLADO; foto n05-teclado
confere "A-01/N-02: Super+J abre" "$(linha TECLADO)" "$T:expandido\[midia\]"
confere "A-02: o leitor de tela encontra os três botões pelo nome" "$(linha TECLADO)" 'leitor=3'
tecla right 1; tecla ret 2
rodar TECLADO-ACAO
confere "A-01: seta e Enter apertam tocar/pausar" "$(linha TECLADO-ACAO)" 'TECLADO-ACAO: (Paused|Playing)'
tecla esc 2
rodar ESC
confere "A-01: Esc fecha" "$(linha ESC)" "$T:repouso\[\]"

# Bateria de mentira (F-02, T-03).
rodar BATERIA-REPOUSO 60
confere "F-02: com bateria e sem novidade, fica em repouso" "$(linha BATERIA-REPOUSO)" "$T:repouso\[\]"
rodar TOMADA; foto n06-carregando
confere "F-02: ligar o carregador abre o notch" "$(linha TOMADA)" "expandido\[bateria\]"
rodar TOMADA-DEPOIS
confere "F-02: e some sozinho" "$(linha TOMADA-DEPOIS)" "$T:repouso\[\] relogios=0 "
rodar SOLTA; foto n07-na-bateria
confere "F-02: tirar o carregador abre de novo" "$(linha SOLTA)" "expandido\[bateria\]"
rodar SOLTA-DEPOIS 60
confere "F-02: e some sozinho" "$(linha SOLTA-DEPOIS)" "$T:repouso\[\]"

# Gravação de tela (F-03, T-04, P-03).
rodar GRAVA 60; foto n08-gravando
confere "F-03: gravando, o notch mostra o indicador (e a pílula de baixo some)" "$(linha GRAVA)" 'atividade\[gravacao\].*gravar=gravando_.* pilula=0'
usar mover 960 14
rodar GRAVA-MOUSE; foto n09-gravando-aberto
confere "F-03: com o mouse, os controles" "$(linha GRAVA-MOUSE)" "expandido\[gravacao"
usar mover 100 500; sleep 1
rodar P03; foto n10-desligado-durante-a-gravacao
confere "P-03: desligar durante a gravação não tira o indicador" "$(linha P03)" 'atividade\[gravacao\].*gravar=gravando_.*nivel=3 .*pilula=0'
tecla meta_l-j 2; tecla right 1; tecla ret 2
rodar PAROU 60; tecla esc 2
confere "F-03/A-01: parar pelo notch, só no teclado, salva o vídeo" "$(linha PAROU)" 'gravar=parado.* videos=1 '
rodar PILULA 60
confere "P-03: com o notch desligado antes, a gravação mostra a pílula de sempre" "$(linha PILULA)" 'pilula=1 notch=0'
tecla alt-f4 3 # a prévia da gravação

# Microfone em uso (F-03).
rodar MIC; foto n11-microfone
confere "F-03: um programa gravando o microfone aparece" "$(linha MIC)" 'atividade\[gravacao\].* microfones=1 '
usar mover 960 14
rodar MIC-MOUSE; foto n12-microfone-aberto
usar mover 100 500; sleep 1
tecla meta_l-j 2; tecla ret 2
rodar MIC-CORTADO; tecla esc 2
confere "F-03: o botão corta o microfone" "$(linha MIC-CORTADO)" 'parecord=0 .*microfones=0'
rodar FECHOU
confere "A-01: Esc fecha mesmo depois de o botão usado sumir" "$(linha FECHOU)" "$T:repouso\[\]"

# Outro programa compartilhando a tela pelo portal (F-03).
rodar PORTAL 60; foto n13-tela-compartilhada
confere "F-03: compartilhamento de tela por outro programa aparece" "$(linha PORTAL)" 'PORTAL-NO: [0-9]+ .*atividade\[gravacao\].* capturas=[1-9]'
tecla meta_l-j 2; tecla ret 2
rodar PORTAL-PAROU 60; tecla esc 2
confere "F-03: o botão para o compartilhamento" "$(linha PORTAL-PAROU)" 'cliente=0 .*PORTAL-FIM.*capturas=0'

# Notificação urgente e comum (F-04, T-05).
rodar COMUM
confere "F-04: notificação comum não aparece no notch" "$(linha COMUM)" "$T:repouso\[\].* urgentes=0.* avisos=1"
rodar URGENTE; foto n14-urgente
confere "F-04: a urgente aparece no notch e não no canto" "$(linha URGENTE)" 'expandido\[urgente\].* urgentes=1.* avisos=0 nivel=3'
tecla meta_l-j 2; tecla right 1; tecla right 1; tecla ret 2
rodar ACAO
confere "F-04/A-01: a ação da notificação, pelo teclado" "$(linha ACAO)" 'ACAO: ok .*urgentes=0'
tecla esc 2

# Tela bloqueada (P-02).
rodar BLOQUEIO
tecla meta_l-l 8; foto n15-bloqueado; sleep 8; digitar teste123; tecla ret 5
rodar BLOQUEIO-LIDO 60
confere "P-02: bloqueado aparece só o nome do app, nunca o texto" "$(linha BLOQUEIO-LIDO)" 'nome=1 texto=0'

# Tela cheia (N-02).
rodar CHEIA 40; foto n16-tela-cheia
confere "N-02: em tela cheia a janela cobre o notch" "$(linha CHEIA)" 'nivel=2 '
rodar CHEIA-URGENTE; foto n17-tela-cheia-urgente
confere "N-02: a urgente passa por cima da tela cheia" "$(linha CHEIA-URGENTE)" 'nivel=3 .*expandido\[urgente\]'
rodar CHEIA-FIM 60

# Monitores (N-03) e recorte (N-04, numa saída virtual com nome de tela de notebook).
rodar DUAS
confere "N-03: por padrão só na tela principal" "$(linha DUAS)" "telas=$T:repouso\[\] .*notches=1"
rodar OUTRA
confere "N-03: trocar a principal leva o notch junto" "$(linha OUTRA)" 'telas=CX-B:repouso\[\] .*notches=1'
rodar AMBAS 40
confere "N-03: nas duas quando a pessoa escolhe" "$(linha AMBAS)" "telas=$T:repouso\[\],CX-B:repouso\[\] .*notches=2"
rodar RECORTE-FIM 60
confere "N-04: no recorte, gruda no alto com a medida escolhida" "$(linha RECORTE)" 'telas=eDP-1:repouso\[\].*xywh=[0-9]+,0,200,32'

# Movimento (D-03): animando, a superfície passa por vários tamanhos; sem movimento, só o fechado e o aberto.
rodar MOVIMENTO 60
confere "D-03: sem movimento, o notch não passa por tamanhos intermediários" "$(linha MOVIMENTO)" 'com=([3-9]|[1-9][0-9]+) sem=1$'

# Texto em 200% e tema claro (A-03, V-01).
rodar GRANDE 60; foto n18-texto-200
confere "A-03: com texto em 200% o notch dobra" "$(linha GRANDE)" 'expandido.*xywh=600,0,720,'
rodar CLARO; foto n19-tema-claro
rodar POS 60; foto n22-ajustes
# Ajustes: o botão de ligar da primeira linha e o "Desfazer" no fim da página (N-05).
read -r _ mx my _ <<<"$(linha POS)"
usar clicar 1320 "${my:-313}"
rodar LIGA
confere "N-05: o botão dos Ajustes desliga o notch" "$(linha LIGA)" '"notch":false'
usar mover 960 600
usar arrastar 960 800 960 200; usar arrastar 960 800 960 200; usar arrastar 960 800 960 200; sleep 2; foto n23-ajustes-fim
rodar POS2 60
read -r _ dx dy <<<"$(linha POS2)"
usar clicar "${dx:-1300}" "${dy:-800}"
rodar DESFEZ
confere "N-05: desfazer volta, sem reiniciar a interface" "$(linha DESFEZ)" '"notch":(true|padrao)'

# Cada opção vale na hora (N-06) e muda, desfaz e restaura (N-05); desligada, a função não age (N-07).
rodar AOVIVO 150
confere "N-06: cor grafite na hora" "$(linha AOVIVO)" 'cor=202020 '
confere "N-06: tamanho grande na hora" "$(linha AOVIVO)" 'tam=144,9 '
confere "N-06/N-07: música desligada não aparece; ligada, volta" "$(linha AOVIVO)" 'semmidia=expandido\[vazio\] commidia=expandido\[midia\]'
confere "N-06: tempo da música: 10 s ainda aberto aos 6; 2 s fechado aos 6" "$(linha AOVIVO)" 'dez=expandido\[midia\] dois=repouso\[\]'
confere "N-07: gravação desligada não olha o microfone" "$(linha AOVIVO)" 'mic=repouso\[\],microfones=0 '
confere "N-07: urgente desligada vai para o canto" "$(linha AOVIVO)" 'semurg=repouso\[\],avisos=1 '
confere "N-06: tempo da urgente" "$(linha AOVIVO)" 'urg=expandido\[urgente\],repouso\[\] '
confere "N-06: em tela cheia quando a pessoa pede" "$(linha AOVIVO)" 'cheia=nivel=3 '
rodar BATERIA-OPCAO 90
confere "N-06/N-07: bateria desligada não aparece; ligada, volta" "$(linha BATERIA-OPCAO)" 'sem=repouso\[\] com=expandido\[bateria\]'
rodar OPCOES 200
confere "N-05: as 17 opções mudam, desfazem e restauram sem reiniciar a interface" "$(linha OPCOES)" 'ok=17 de=17 mesma_interface=sim'
rodar BLOQUEIO2
tecla meta_l-l 8; sleep 8; digitar teste123; tecla ret 5
rodar BLOQUEIO2-LIDO 60
confere "P-02/N-06: com a opção de não mostrar, nada aparece bloqueado" "$(linha BLOQUEIO2-LIDO)" 'nome=0 texto=0'

# Reinício: as escolhas continuam.
prontos=$(grep -ac '^CX-PRONTO' "$S" || true)
rodar GRAVADO 60
confere "P-01: nenhuma conexão de rede da interface durante o teste" "$(linha GRAVADO)" 'rede=0'
for _ in $(seq 150); do [ "$(grep -ac '^CX-PRONTO' "$S" || true)" -gt "$prontos" ] && break; sleep 2; done
sleep 10
rodar DEPOIS 60; foto n24-depois-de-reiniciar
confere "N-05: depois de reiniciar, as escolhas continuam" "$(linha DEPOIS)" '"notchCor":"grafite" "notchTamanho":"grande" "notchMidiaSegundos":6 .*repouso'
confere "interface: nenhum erro de QML/JS" "$(grep -a '^LOG-SHELL:' "$S" | tr -d '\r' | tr '\n' ';')" '^(LOG-SHELL: instancias=[1-9][0-9]* linhas=[1-9][0-9]* erros=0;){2,}$'
