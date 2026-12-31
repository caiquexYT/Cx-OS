# Trecho do leve.sh (TOUR=1): o passeio gravado em vídeo. Usa o Cx OS como uma pessoa e confere cada
# passo pela porta serial; a legenda mostra o que passou e o que não passou.
# shellcheck disable=SC2154
. "$AQUI/atalhos-funcoes.sh"
. "$AQUI/video.sh"
certos=0; errados=0
resultado() { # linha do confere, texto da legenda
  echo "$1"
  case "$1" in
    PASSOU*) certos=$((certos + 1)); legenda "✓ $2" ;;
    *) errados=$((errados + 1)); legenda "✗ NÃO passou: $2" ;;
  esac
  sleep 2
}
ok() { resultado "$(atalho "$1" "$2" "${3:-}")" "$1"; }
salvo() { resultado "$(gravado "$1" "$2" "${3:-}")" "$1"; }

# O histórico do Super+V precisa estar ligado antes de gravar.
tecla meta_l-ctrl-alt-t 12
G=/tmp/cx-video-uso; gravar_comecar "$V"

legenda "Cx OS numa máquina virtual sem placa de vídeo: as ondas ficam paradas"; usar mover 300 300; sleep 6
legenda "Tecla Windows: menu iniciar"; tecla meta_l 4; digitar calc; sleep 3
legenda "Enter abre a calculadora"; tecla ret 8; digitar 12; tecla shift-8 1; digitar 3; tecla ret 3
tecla alt-f4 4
legenda "Atalhos iguais aos do Windows"; sleep 2
legenda "Win+E: arquivos"; tecla meta_l-e 8; ok "Win+E abre os arquivos" 'janela=org\.gnome\.Nautilus'
legenda "Win+seta: encaixar a janela"; tecla meta_l-left 3; ok "Win+← metade esquerda" 'at=0,36 tam=960,996'
tecla meta_l-right 3; ok "Win+→ metade direita" 'at=960,36 tam=960,996'
tecla meta_l-up 3; ok "Win+↑ maximiza" 'cheia=1'
tecla meta_l-down 3; ok "Win+↓ restaura" 'cheia=0'
legenda "Win+D: mostrar a área de trabalho"; tecla meta_l-d 3; ok "Win+D mostra a área de trabalho" '@1;' nao
tecla meta_l-d 3; ok "Win+D de novo devolve" '@1;'
legenda "Alt+Tab: trocar de janela"; tecla meta_l-6 8; usar baixar alt tocar tab; sleep 2; usar soltar alt; sleep 1
legenda "Win+Tab: visão geral"; tecla meta_l-tab 3; ok "Win+Tab abre a visão geral" 'cxos-alternador'; tecla esc 2
legenda "Win+Ctrl+D: nova área de trabalho"; tecla meta_l-ctrl-d 3; ok "Win+Ctrl+D cria área de trabalho" 'area=2'
tecla meta_l-ctrl-left 3; ok "Win+Ctrl+← volta para a primeira" 'area=1'
tecla alt-f4 3; tecla alt-f4 3
legenda "Win+N: notificações e calendário"; tecla meta_l-ctrl-alt-z 3; tecla meta_l-n 4; ok "Win+N abre as notificações" 'cxos-menu'; tecla esc 2
legenda "Win+A: configurações rápidas"; tecla meta_l-a 4; ok "Win+A abre as rápidas" 'cxos-menu'; tecla esc 2
legenda "Win+V: o que foi copiado"; tecla meta_l-v 4; ok "Win+V abre o histórico" 'cxos-menu'; tecla esc 2
legenda "Win+X: menu rápido"; tecla meta_l-x 4; ok "Win+X abre o menu rápido" 'cxos-menu'; tecla esc 2
legenda "Win+Shift+S: capturar um pedaço da tela"; tecla meta_l-shift-s 3; usar arrastar 300 200 900 600; sleep 3
legenda "Teclas de volume"; v1=$(ler estado meta_l-ctrl-alt-e | grep -o 'som=Volume: [0-9.]*'); tecla volumeup 2
ok "Tecla de aumentar o volume" "$v1( |\$)" nao

legenda "Dia e hora: clique com o botão direito"; usar direito 960 420; sleep 3
toque 1520 384; salvo "Mostrar os segundos" '"relogioSegundos":true'
toque 1346 554; salvo "Letras finas" '"relogioEstilo":"fina"'
toque 1465 777; salvo "Cor azul" '"corTexto":"#3a6ea8"'
legenda "Voltar ao padrão"; toque 1393 961; salvo "Voltar ao padrão" '"corTexto":"#' nao
toque 60 700; legenda "Arrastar o dia e a hora"; usar arrastar 960 420 500 220; salvo "Arrastar muda de lugar" '"relogioX":0\.2'
usar direito 500 220; sleep 2; legenda "Centralizar"; toque 857 812; salvo "Centralizar" '"relogioX":0\.5,'
toque 60 700

legenda "Win+C: modelos visuais"; tecla meta_l-c 4; ok "Win+C abre os modelos" 'cxos-modelos'
legenda "Os três pontos do modelo Escuro"; toque 670 477; sleep 2
legenda "Clonar"; toque 578 519; salvo "Clonar o Escuro" '"nome":"Escuro\(c[^"]*pia\)"'
legenda "Excluir a cópia (pede confirmação)"; toque 1182 394; toque 1090 580; sleep 1; toque 1090 580; salvo "Excluir o modelo" '"modelos":\[\]'
legenda "+ cria o seu modelo e abre o editor"; toque 1088 530; sleep 2; ok "O editor abre" 'cxos-editor'
legenda "Cor de destaque azul"; toque 1688 332; salvo "Cor de destaque" '"destaque":"#3a6ea8"'
legenda "Widgets: notas e uso do computador"; toque 1518 172; toque 1834 283; salvo "Ligar as notas" '"mostrarNotas":true'
toque 1834 338; salvo "Ligar o uso do computador" '"mostrarUso":true'
legenda "Botões das janelas à esquerda"; toque 1810 172; toque 1740 656; tecla down 1; tecla ret 3; salvo "Botões à esquerda" '"botoesEsquerda":true'
legenda "Barra maior e em cima"; toque 1725 172; toque 1740 388; tecla down 1; tecla ret 3; salvo "Barra grande" '"barraAltura":"grande"'
toque 1740 282; tecla down 1; tecla ret 3; salvo "Barra em cima" '"barraTopo":true'
tecla esc 2; tecla esc 2
legenda "Escrever nas notas"; toque 1712 230; digitar testandoocxos; sleep 2; salvo "As notas ficam guardadas" '"notas":"testandoocxos"'
legenda "Janela com os botões à esquerda"; tecla meta_l-e 8; sleep 3; tecla alt-f4 3
legenda "Voltar para o Claro"; tecla meta_l-c 4; toque 832 447; sleep 3; salvo "Claro aplica" '"tema":"claro"'
legenda "E de volta para o meu modelo"; toque 1088 447; sleep 3; salvo "O meu volta como estava" '"barraTopo":true'
legenda "Excluir o meu modelo"; toque 1182 394; toque 1090 580; toque 1090 580; salvo "Volta ao Escuro" '"modeloAtual":"escuro"'
tecla esc 2

legenda "Win+L: tela de bloqueio"; tecla meta_l-l 6
legenda "Senha errada não entra"; digitar errada; tecla ret 5
legenda "Senha certa"; digitar teste123; tecla ret 5

legenda "Ajustes: todas as telas"; fator 2
for _ in $(seq 25); do tecla meta_l-ctrl-alt-u 4; done
tecla alt-f4 4

legenda "Boas-vindas do primeiro uso"; tecla meta_l-ctrl-alt-w 6
# "Próximo" fica no canto de baixo, à direita (a janela abre maximizada).
for _ in 1 2 3 4 5; do usar clicar 1866 1004; sleep 2; done
tecla alt-f4 4

legenda "Os aplicativos que vêm instalados"; fator 2
for app in firefox writer nautilus text loupe papers calculator mpv fileroller; do
  legenda "Aplicativo: $app"; tecla meta_l 3; digitar "$app"; sleep 1; tecla ret 18; tecla alt-f4 5
  [ "$app" = writer ] && tecla alt-f4 5
  tecla esc 1
done
fator 1
for _ in 1 2 3; do tecla alt-f4 3; done; tecla esc 2
legenda "Alt+F4 sem janela aberta: desligar"; tecla alt-f4 4; ok "Alt+F4 oferece desligar" 'camadas=[^=]*cxos-menu'; tecla esc 2
legenda "Fim do teste: $certos conferências passaram, $errados não passaram"; sleep 6
grep -a "^gravado:\|^estado:" "$S" | cut -c1-2000 || true
gravar_parar "$R/cx-os-uso.mp4"
echo "TOUR: $certos passaram, $errados não passaram"
