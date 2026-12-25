# Trecho do leve.sh: cada opção do painel do dia e hora e cada atalho do Windows, um a um, conferindo
# o que mudou na VM (cx-estado e cx-gravado escrevem na porta serial). "PASSOU"/"FALHOU" por linha.
# shellcheck disable=SC2154
ler() { # prefixo, tecla
  local antes
  antes=$(grep -c "^$1:" "$S" || true)
  tecla "$2" 1
  for _ in $(seq 10); do [ "$(grep -c "^$1:" "$S" || true)" -gt "$antes" ] && break; sleep 0.5; done
  grep "^$1:" "$S" | tail -1 | tr -d '\r'
}
confere() { # nome, texto, padrão, [nao]
  local achou=nao
  grep -qE -- "$3" <<<"$2" && achou=sim
  if { [ "${4:-}" = nao ] && [ $achou = nao ]; } || { [ -z "${4:-}" ] && [ $achou = sim ]; }; then
    echo "PASSOU $1"
  else
    echo "FALHOU $1 :: $2"; falhou=1
  fi
}
atalho() { confere "atalho: $1" "$(ler estado meta_l-ctrl-alt-e)" "$2" "${3:-}"; }
gravado() { confere "relogio: $1" "$(ler gravado meta_l-ctrl-alt-a)" "$2" "${3:-}"; }
toque() { usar clicar "$1" "$2"; }

# --- Painel do dia e hora (posições do painel aberto sobre o relógio no lugar de fábrica).
tecla meta_l-ctrl-alt-c 10
usar direito 960 420; sleep 1; foto 84-relogio-painel
toque 1520 401; gravado "segundos ligados" '"relogioSegundos":true'; foto 86-segundos
toque 1520 401; gravado "segundos desligados" '"relogioSegundos":false'
toque 1284 401; gravado "sem o dia" '"relogioDia":false'; foto 86-sem-dia
toque 1284 401; gravado "com o dia" '"relogioDia":true'
toque 1378 401; gravado "sem a data" '"relogioData":false'; foto 86-sem-data
toque 1378 401; gravado "com a data" '"relogioData":true'
toque 1441 401; gravado "sem a hora" '"relogioHora":false'; foto 86-sem-hora
toque 1441 401; gravado "com a hora" '"relogioHora":true'
toque 1353 463; gravado "12 horas" '"relogio12h":true'; foto 87-12-horas
toque 1266 463; gravado "24 horas" '"relogio12h":false'
toque 1346 564; gravado "letras finas" '"relogioEstilo":"fina"'; foto 88-finas
toque 1416 564; gravado "letras fortes" '"relogioEstilo":"forte"'; foto 89-fortes
toque 1506 564; gravado "letras de máquina" '"relogioEstilo":"mono"'; foto 90-maquina
toque 1267 564; gravado "letras traçadas" '"relogioEstilo":"tracado"'
toque 1570 605; gravado "tamanho maior" '"relogioTamanho":1\.[678]'; foto 91-grande
toque 1397 605; gravado "tamanho menor" '"relogioTamanho":0\.[67]'; foto 92-pequeno
toque 1397 656; gravado "quase transparente" '"relogioOpacidade":0\.[234]'; foto 93-transparente
toque 1570 656; gravado "opaco" '"relogioOpacidade":1[,}]'
toque 1547 709; gravado "sem sombra" '"relogioSombra":false'; foto 94-sem-sombra
toque 1547 709; gravado "com sombra" '"relogioSombra":true'
toque 1401 785; gravado "cor branca" '"corTexto":"#ffffff"'
toque 1465 785; gravado "cor azul" '"corTexto":"#3a6ea8"'; foto 95-azul
toque 1463 826; gravado "outra cor pela barra" '"corTexto":"#[0-9a-f]{6}"'
toque 1338 785; gravado "cor automática" '"corTexto":""'
toque 60 700 # fecha o painel
usar arrastar 960 420 500 220; gravado "arrastar muda de lugar" '"relogioX":0\.2'; foto 85-relogio-arrastado
usar direito 500 220; sleep 1 # o painel abre ao lado do relógio: 461 à esquerda e 189 acima
toque 811 772; gravado "centralizar" '"relogioX":0\.5,"relogioY":0\.37'
toque 1086 718; gravado "travar" '"relogioTravado":true'
toque 60 700
usar arrastar 960 420 500 220; gravado "travado não sai do lugar" '"relogioX":0\.5,'
usar direito 960 420; sleep 1
toque 1547 907; gravado "destravar" '"relogioTravado":false'
toque 60 700
usar arrastar 960 420 500 220
usar direito 500 220; sleep 1
toque 932 772; gravado "voltar ao padrão" '"relogioX":0\.5,"relogioY":0\.37'
toque 60 700
# O que foi escolhido continua depois de reabrir a interface e de reiniciar o computador.
usar direito 960 420; sleep 1
toque 1520 401; toque 1353 463; toque 1346 564; toque 1465 785
toque 60 700
usar arrastar 960 420 500 220
ESCOLHIDO='"relogioSegundos":true'
persistiu() { # quando
  local g
  g=$(ler gravado meta_l-ctrl-alt-a)
  for par in "$ESCOLHIDO" '"relogio12h":true' '"relogioEstilo":"fina"' '"corTexto":"#3a6ea8"' '"relogioX":0\.2'; do
    confere "relogio: $1 guarda $par" "$g" "$par"
  done
}
tecla meta_l-ctrl-alt-s 8; foto 96-depois-de-reabrir; persistiu "reabrir a interface"
prontos=$(grep -c '^CX-PRONTO' "$S" || true)
tecla meta_l-ctrl-alt-i 20
for _ in $(seq 150); do [ "$(grep -c '^CX-PRONTO' "$S" || true)" -gt "$prontos" ] && break; sleep 2; done
[ -n "$tablet" ] && monitor "mouse_set $tablet"
sleep 5; foto 97-depois-de-ligar-de-novo; persistiu "reiniciar o computador"
tecla meta_l-ctrl-alt-c 10
usar direito 960 420; sleep 1
toque 1502 961; gravado "ocultar" '"mostrarDiaHora":false'; foto 98-oculto
atalho "ocultar fecha o painel" 'camadas=[^=]*cxos-menu' nao
tecla meta_l-alt-d 3; gravado "Super+Alt+D traz de volta" '"mostrarDiaHora":true'

# --- Atalhos do Windows.
tecla meta_l-e 8;       atalho "Super+E abre os arquivos" 'janela=org\.gnome\.Nautilus'
tecla meta_l-6 8;       atalho "Super+6 abre a calculadora (6ª da barra)" 'janela=org\.gnome\.Calculator'
tecla meta_l-1 3;       atalho "Super+1 volta para os arquivos" 'janela=org\.gnome\.Nautilus'
tecla meta_l-shift-6 8; atalho "Super+Shift+6 abre outra calculadora" 'Calculator@1;.*Calculator@1;'
tecla meta_l-1 3
tecla alt-esc 3;        atalho "Alt+Esc passa à próxima janela" 'janela=org\.gnome\.Nautilus' nao
tecla meta_l-m 3;       atalho "Super+M minimiza tudo" '@1;' nao
tecla meta_l-shift-m 3; atalho "Super+Shift+M restaura" '@-' nao
tecla meta_l-1 3
tecla meta_l-home 3;    atalho "Super+Home minimiza as outras" '@-'
tecla meta_l-home 3;    atalho "Super+Home de novo restaura" '@-' nao
tecla meta_l-d 3;       atalho "Super+D mostra a área de trabalho" '@1;' nao
tecla meta_l-d 3;       atalho "Super+D de novo devolve" '@1;'
usar baixar meta_l baixar comma; foto 99-espiando; usar soltar comma soltar meta_l
atalho "Super+vírgula espia e devolve" '@-' nao
tecla meta_l-1 3
tecla meta_l-left 3;     atalho "Super+← metade esquerda" 'at=0,36 tam=960,996'
tecla meta_l-right 3;    atalho "Super+→ metade direita" 'at=960,36 tam=960,996'
tecla meta_l-alt-up 3;   atalho "Super+Alt+↑ metade de cima" 'at=0,36 tam=1920,480'
tecla meta_l-alt-down 3; atalho "Super+Alt+↓ metade de baixo" 'at=0,552 tam=1920,480'
tecla meta_l-up 3;       atalho "Super+↑ maximiza" 'cheia=1'
tecla meta_l-down 3;     atalho "Super+↓ restaura" 'cheia=0'
tecla meta_l-shift-up 3; atalho "Super+Shift+↑ estica na altura" 'tam=[0-9]+,996'
tecla meta_l-shift-down 3; atalho "Super+Shift+↓ volta ao normal" 'cheia=0'
tecla meta_l-down 3;     atalho "Super+↓ de novo minimiza" '@-'
tecla meta_l-shift-m 3
tecla meta_l-ctrl-d 3;     atalho "Super+Ctrl+D cria área de trabalho" 'area=2'
tecla meta_l-ctrl-left 3;  atalho "Super+Ctrl+← volta" 'area=1'
tecla meta_l-ctrl-right 3; atalho "Super+Ctrl+→ avança" 'area=2'
tecla meta_l-ctrl-left 3
tecla meta_l-1 3
tecla meta_l-ctrl-shift-right 3; atalho "Super+Ctrl+Shift+→ leva a janela" 'area=2 .*@2;'
tecla meta_l-ctrl-f4 3;    atalho "Super+Ctrl+F4 fecha a área" 'area=1 '
atalho "as janelas voltaram para a área 1" '@2;' nao
tecla meta_l-tab 3;        atalho "Super+Tab abre a visão geral" 'cxos-alternador'; tecla esc 2
tecla ctrl-alt-tab 3;      atalho "Ctrl+Alt+Tab abre a visão geral" 'cxos-alternador'; tecla esc 2
for par in "meta_l-x:Super+X" "ctrl-alt-delete:Ctrl+Alt+Del" "meta_l-a:Super+A" "meta_l-ctrl-v:Super+Ctrl+V" "meta_l-n:Super+N" "meta_l-s:Super+S" "meta_l-q:Super+Q" "meta_l-r:Super+R" "ctrl-esc:Ctrl+Esc"; do
  tecla "${par%%:*}" 3; atalho "${par#*:} abre o painel" 'camadas=[^=]*cxos-menu'; foto "100-${par%%:*}"; tecla esc 2
  atalho "${par#*:}: Esc fecha" 'camadas=[^=]*cxos-menu' nao
done
tecla meta_l-u 6;         atalho "Super+U abre acessibilidade" 'janela=org\.quickshell'; foto 101-super-u; tecla alt-f4 3
tecla meta_l-p 6;         atalho "Super+P abre tela" 'janela=org\.quickshell'; foto 101-super-p; tecla alt-f4 3
tecla meta_l-pause 6;     atalho "Super+Pause abre sobre" 'janela=org\.quickshell'; foto 101-super-pause; tecla alt-f4 3
tecla meta_l-i 6;         atalho "Super+I abre os Ajustes" 'janela=org\.quickshell'; tecla alt-f4 3
tecla meta_l-dot 10;      atalho "Super+ponto abre os emojis" 'janela=org\.gnome\.Characters'; foto 101-emojis; tecla alt-f4 3
tecla ctrl-shift-esc 10;  atalho "Ctrl+Shift+Esc abre o gerenciador de tarefas" 'janela=(org\.gnome\.SystemMonitor|gnome-system-monitor)'; foto 101-tarefas; tecla alt-f4 3
capturas() { ler estado meta_l-ctrl-alt-e | sed -n 's/.*capturas=\([0-9]*\).*/\1/p'; }
tecla meta_l-1 3
n=$(capturas); tecla print 3; atalho "PrtScn pede uma área" 'selection'; usar arrastar 200 200 600 500
atalho "PrtScn guarda a área" "capturas=$((n + 1))\$"
tecla meta_l-print 4; atalho "Super+PrtScn guarda a tela" "capturas=$((n + 2))\$"
tecla alt-print 4;    atalho "Alt+PrtScn guarda a janela" "capturas=$((n + 3))\$"
tecla volumedown 2; v1=$(ler estado meta_l-ctrl-alt-e | grep -o 'som=Volume: [0-9.]*')
tecla volumeup 2;   atalho "teclas de volume" "$v1( |\$)" nao
tecla audiomute 2;  atalho "tecla de mudo" 'som=Volume: [0-9.]* \[MUTED\]'; tecla audiomute 2
tecla meta_l-alt-k 2; atalho "Super+Alt+K silencia o microfone" 'mic=Volume: [0-9.]* \[MUTED\]'; tecla meta_l-alt-k 2
for _ in 1 2 3 4; do tecla alt-f4 3; done; tecla esc 2
tecla alt-f4 3; atalho "Alt+F4 sem janela oferece desligar" 'camadas=[^=]*cxos-menu'; foto 102-alt-f4; tecla esc 2

# --- Modelos visuais (Super+C): a tela de escolher, o menu "..." e o editor ao lado.
tecla meta_l-ctrl-alt-c 10
tecla meta_l-c 4;    atalho "Super+C abre os modelos" 'cxos-modelos'; foto 104-modelos
toque 670 477;       foto 104b-menu-do-escuro
toque 578 519;       gravado "modelos: clonar o Escuro" '"nome":"Escuro \(c[^"]*pia\)"'
toque 1182 394; toque 1090 580; toque 1090 580
gravado "modelos: excluir a cópia" '"modelos":\[\]'
toque 1088 530;      gravado "modelos: + cria o meu" '"modeloAtual":"m[0-9]+"'; foto 105-editor
atalho "\"+\" abre o editor" 'cxos-editor'
toque 1725 172; toque 1740 388; tecla down 1; tecla ret 3; gravado "editor: barra grande" '"barraAltura":"grande"'
toque 1518 172; toque 1834 283;  gravado "editor: notas ligadas" '"mostrarNotas":true'
toque 1834 338;                  gravado "editor: uso do computador ligado" '"mostrarUso":true'
toque 1810 172; toque 1740 656; tecla down 1; tecla ret 3; gravado "editor: botões à esquerda" '"botoesEsquerda":true'
toque 1725 172; toque 1740 282; tecla down 1; tecla ret 3; gravado "editor: barra em cima" '"barraTopo":true'; foto 106-editor-barra-em-cima
tecla esc 2;         atalho "Esc no editor volta aos modelos" 'cxos-modelos'
tecla esc 2;         atalho "Esc fecha os modelos" 'cxos-modelos' nao
toque 1712 230; tecla o 1; tecla i 1; sleep 2
gravado "notas: o que se digita fica guardado" '"notas":"oi"'; foto 106b-widgets
tecla meta_l-c 4
toque 832 447;       gravado "modelos: Claro aplica" '"tema":"claro"'
gravado "modelos: Claro volta a barra para baixo" '"barraTopo":false'; foto 107-claro
toque 1088 447;      gravado "modelos: o meu volta como estava" '"barraTopo":true'; foto 107b-modelos-com-o-meu
tecla esc 2
tecla meta_l-e 8;    foto 108-janela-do-modelo; tecla alt-f4 3
tecla meta_l-ctrl-alt-s 8
gravado "modelos: continua depois de reabrir" '"botoesEsquerda":true'; foto 109-modelo-depois-de-reabrir
tecla meta_l-c 4; toque 1182 394; foto 109b-menu-do-meu
toque 1090 580; toque 1090 580
gravado "modelos: apagar volta ao Escuro" '"modeloAtual":"escuro"'
gravado "modelos: apagado some da lista" '"modelos":\[\]'
toque 1088 530;      toque 1614 172
toque 1740 282; tecla down 1; tecla down 1; tecla ret 3; gravado "bloqueio: cor lisa" '"bloqueioFundo":"cor"'
toque 1740 335; tecla down 1; tecla ret 3;               gravado "bloqueio: hora grande" '"bloqueioRelogio":"grande"'
tecla esc 2; tecla esc 2
tecla meta_l-l 4; foto 103-bloqueio; digitar teste123; tecla ret 4
