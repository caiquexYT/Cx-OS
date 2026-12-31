#!/bin/sh
# Só na imagem de teste (ci/notch.sh): cada toque em Super+Ctrl+Alt+Shift+Q roda o passo seguinte do
# teste do notch dentro da VM e escreve o que viu na porta serial.
exec >/dev/ttyS0 2>&1
guardado=$HOME/.cache/cx-notch
mkdir -p "$guardado"
n=$(($(cat "$guardado/passo" 2>/dev/null || echo 0) + 1))
echo $n >"$guardado/passo"
c=/etc/xdg/quickshell/cxos/cx.qml

painel() { qs -p $c ipc call "$@"; }
q() { painel aparencia mudar "$@" >/dev/null; sleep 2; }
estado() { painel notch estado; }
notch() { hyprctl layers | awk '/Layer level/{l=$3} /namespace: cxos-notch(,|$)/{for (i = 1; i <= NF; i++) if ($i == "xywh:") printf "nivel=%s xywh=%s,%s,%s,%s ", l, $(i+1), $(i+2), $(i+3), $(i+4)+0}'; }
camada() { hyprctl layers | grep -cE "namespace: $1(,|$)"; }
janela() { hyprctl activewindow | awk '/^\tat: /{a=$2} /^\tsize: /{s=$2} END{print a ":" s}'; }
reabrir() { pkill -x quickshell; pkill -x qs; sleep 3; hyprctl dispatch 'hl.dsp.exec_cmd("qs -p /etc/xdg/quickshell/cxos/cx.qml -n -d")' >/dev/null; sleep 15; }
tocador() { busctl --user list | grep -o '^org.mpris.MediaPlayer2.mpv[^ ]*' | head -1; }
situacao() { busctl --user get-property "$(tocador)" /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player PlaybackStatus | cut -d'"' -f2; }
titulo() { busctl --user --json=short get-property "$(tocador)" /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player Metadata | python3 -I -c 'import json,sys; d=json.load(sys.stdin)["data"]; print(d["xesam:title"]["data"].replace(" ","_"), "capa=" + d.get("mpris:artUrl",{}).get("data","")[:7])'; }
gravando() { /usr/lib/cxos/gravar estado | tr ' ' '_'; }
videos() { ls "$(xdg-user-dir VIDEOS)/Cx OS/Gravações de tela" 2>/dev/null | grep -c mp4; }
ajuste() { tr -d '\n ' <"$HOME/.config/cxos/usuario/ajustes.json" 2>/dev/null | grep -o "\"$1\":[^,}]*" || echo "\"$1\":padrao"; }
urgente() { setsid -f sh -c 'exec notify-send -a Mensagens -u critical -A ok=Responder "Reuniao em 5 minutos" "segredo-abc123" >/tmp/acao.txt'; sleep 3; }
ler() { grim "$@" /tmp/ler.png && ffmpeg -loglevel error -y -i /tmp/ler.png -vf scale=iw*2:-2 /tmp/ler2.png; }
pos() { tesseract /tmp/ler2.png - -l por tsv 2>/dev/null | awk -F'\t' -v w="$1" '$12==w{printf "%d %d", ($7+$9/2)/2, ($8+$10/2)/2; exit}'; }
foto() { grim "$@" /tmp/f.png; ffmpeg -loglevel error -y -i /tmp/f.png -vf scale=960:-2 -q:v 5 /tmp/f.jpg; echo "--- BASE64 $nome"; base64 -w 120 /tmp/f.jpg; echo "--- FIM-BASE64"; }

case $n in
1) q bloquearMin 0; q telaMin 0; pkill -x hypridle
  # P-01: toda conexão de rede da interface, olhada duas vezes por segundo até o fim do teste.
  setsid -f sh -c 'while :; do ss -Htunp | grep -E "\"(qs|quickshell)\"" >>"$HOME/.cache/cx-notch/rede"; sleep 0.5; done' >/dev/null 2>&1
  setsid -f gnome-text-editor >/dev/null 2>&1; sleep 6; echo "PRONTO1: sim" ;;
2) echo "REPOUSO: $(estado) janela=$(janela) $(notch)faixa=$(camada cxos-notch-faixa)" ;;
3) sleep 1; echo "MOUSE: $(estado) $(notch)" ;;
4) sleep 1; echo "FORA: $(estado)"; pkill -f gnome-text-editor ;;
5) mkdir -p /tmp/m
  ffmpeg -loglevel error -y -f lavfi -i gradients=s=400x400:c0=0x1d3557:c1=0xe9c46a -frames:v 1 /tmp/m/cover.jpg
  i=0; for t in "Faixa um" "Faixa dois"; do i=$((i + 1)); ffmpeg -loglevel error -y -f lavfi -i sine=frequency=$((220 * i)):duration=600 -metadata "title=$t" -metadata "artist=Teste do Cx OS" /tmp/m/$i.mp3; done
  setsid -f mpv --really-quiet --no-video --audio-display=no /tmp/m/1.mp3 /tmp/m/2.mp3 >/dev/null 2>&1
  sleep 1; echo "MUSICA: $(estado) $(titulo)" ;;
6) sleep 6; echo "MUSICA-DEPOIS: $(estado)" ;;
7) sleep 1; echo "PAUSOU: $(situacao) $(estado)" ;;
8) sleep 1; echo "PROXIMA: $(titulo) $(situacao)" ;;
9) busctl --user set-property org.a11y.Bus /org/a11y/bus org.a11y.Status IsEnabled b true 2>/dev/null; sleep 3; a=$(timeout 40 python3 -I - <<'PY'
import gi
gi.require_version("Atspi", "2.0")
from gi.repository import Atspi
alvo, achados = {"Música anterior", "Tocar ou pausar", "Próxima música"}, set()
def andar(no, fundo=0):
    try:
        if no.get_name() in alvo:
            achados.add(no.get_name())
        for i in range(min(no.get_child_count(), 200)):
            if fundo < 40:
                andar(no.get_child_at_index(i), fundo + 1)
    except Exception:
        pass
mesa = Atspi.get_desktop(0)
andar(mesa)
print(len(achados), *[mesa.get_child_at_index(i).get_name() for i in range(mesa.get_child_count())])
PY
); echo "TECLADO: $(estado) leitor=$a" ;;
10) sleep 1; echo "TECLADO-ACAO: $(situacao)" ;;
11) sleep 1; echo "ESC: $(estado)"; pkill -x mpv ;;
12) sudo /usr/local/bin/cx-bateria-falsa >/dev/null; reabrir; echo "BATERIA-REPOUSO: $(estado)" ;;
13) sudo /usr/local/bin/cx-bateria-falsa tomada >/dev/null; sleep 1; echo "TOMADA: $(estado)" ;;
14) sleep 6; echo "TOMADA-DEPOIS: $(estado)" ;;
15) sudo /usr/local/bin/cx-bateria-falsa solta >/dev/null; sleep 1; echo "SOLTA: $(estado)" ;;
16) sleep 6; r=$(estado); sudo /usr/local/bin/cx-bateria-real; reabrir; echo "SOLTA-DEPOIS: $r" ;;
17) v=$(videos); echo "$v" >/tmp/videos; painel captura rapida; sleep 4; echo "GRAVA: $(estado) gravar=$(gravando) pilula=$(camada cxos-gravando)" ;;
18) sleep 1; echo "GRAVA-MOUSE: $(estado)" ;;
19) q notchGravacao false; q notch false; echo "P03: $(estado) gravar=$(gravando) $(notch)pilula=$(camada cxos-gravando)"; q notch true; q notchGravacao true ;;
20) sleep 4; echo "PAROU: gravar=$(gravando) videos=$(($(videos) - $(cat /tmp/videos))) $(estado)" ;;
21) q notch false; painel captura rapida; sleep 4; r="pilula=$(camada cxos-gravando) notch=$(camada cxos-notch)"; painel captura rapida; q notch true; sleep 4; echo "PILULA: $r" ;;
22) setsid -f parecord /tmp/mic.wav >/dev/null 2>&1; sleep 3; echo "MIC: $(estado)" ;;
23) sleep 1; echo "MIC-MOUSE: $(estado)" ;;
24) sleep 3; echo "MIC-CORTADO: parecord=$(pgrep -c -x parecord) $(estado)"; pkill -x parecord ;;
25) echo "FECHOU: $(estado)" ;;
26) # outro programa compartilhando a tela pelo portal, com um seletor que escolhe a tela sozinho
  printf '#!/bin/sh\necho "[SELECTION]/screen:%s"\n' "$(hyprctl monitors | awk 'NR==1{print $2}')" >"$HOME/.cache/cx-notch/seletor"
  chmod +x "$HOME/.cache/cx-notch/seletor"
  printf 'screencopy {\n    custom_picker_binary = %s\n}\n' "$HOME/.cache/cx-notch/seletor" >"$HOME/.config/hypr/xdph.conf"
  pkill -f /usr/lib/xdg-desktop-portal-hyprland; sleep 2
  # Algo se mexendo na tela: parada, o Hyprland não conta como gravação.
  setsid -f mpv --really-quiet --load-scripts=no --geometry=320x240 av://lavfi:testsrc2=rate=30 >/dev/null 2>&1
  setsid -f sh -c 'exec python3 -I /usr/local/share/cx-teste/portal-tela.py >/tmp/portal.txt 2>&1' >/dev/null 2>&1
  sleep 12; echo "PORTAL: $(tr '\n' ' ' </tmp/portal.txt) $(estado)" ;;
27) sleep 6; r="portal=$(pgrep -fc /usr/lib/xdg-desktop-portal-hyprland) cliente=$(pgrep -fc portal-tela.py) $(tr '\n' ' ' </tmp/portal.txt | tail -c 200) $(estado)"; pkill -f portal-tela.py; pkill -x mpv; rm -f "$HOME/.config/hypr/xdph.conf"; echo "PORTAL-PAROU: $r" ;;
28) notify-send -a Teste -u normal "Aviso comum" "nada de mais"; sleep 2; r="$(estado) avisos=$(camada cxos-avisos)"; sleep 8; echo "COMUM: $r" ;;
29) urgente; echo "URGENTE: $(estado) avisos=$(camada cxos-avisos) $(notch)" ;;
30) sleep 3; echo "ACAO: $(cat /tmp/acao.txt) $(estado)" ;;
31) urgente; setsid -f sh -c 'sleep 9; grim /tmp/b.png && ffmpeg -loglevel error -y -i /tmp/b.png -vf scale=iw*2:-2 /tmp/b2.png && tesseract /tmp/b2.png /tmp/bloqueio -l por' >/dev/null 2>&1; echo "BLOQUEIO: pronto" ;;
32) t=$(tr '\n' ' ' </tmp/bloqueio.txt); r="nome=$(echo "$t" | grep -c 'urgente de Mensagens') texto=$(echo "$t" | grep -cE 'segredo|abc123|Reuniao')"; reabrir; echo "BLOQUEIO-LIDO: $r" ;;
33) setsid -f foot >/dev/null 2>&1; sleep 4; hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "fullscreen", action = "set" })' >/dev/null; sleep 2; echo "CHEIA: $(notch)$(estado)" ;;
34) urgente; echo "CHEIA-URGENTE: $(notch)$(estado)" ;;
35) pkill -x foot; pkill -x notify-send; reabrir; echo "CHEIA-FIM: $(estado)" ;;
36) hyprctl output create headless CX-B >/dev/null; sleep 4; echo "DUAS: $(estado) notches=$(camada cxos-notch)" ;;
37) q notchMonitor '"CX-B"'; sleep 2; echo "OUTRA: $(estado) notches=$(camada cxos-notch)" ;;
38) q notchMonitor '""'; q notchOutros ' ["CX-B"]'; sleep 2; r="$(estado) notches=$(camada cxos-notch)"; q notchOutros ' []'; hyprctl output remove CX-B >/dev/null; sleep 3; echo "AMBAS: $r" ;; # o espaço: "[...]" o qs ipc lê como lista própria
39) hyprctl output create headless eDP-1 >/dev/null; q notchLayout '"recorte"'; sleep 4; echo "RECORTE: $(estado) $(notch)"
  nome=n20-recorte-repouso foto -o eDP-1; painel notch alternar >/dev/null; sleep 2; echo "RECORTE-ABERTO: $(estado) $(notch)"; nome=n21-recorte-aberto foto -o eDP-1
  painel notch alternar >/dev/null; q notchLayout '"barra"'; hyprctl output remove eDP-1 >/dev/null; sleep 3; echo "RECORTE-FIM: sim" ;;
40) passos() { a=$(estado | sed 's/.*passos=//'); painel notch alternar >/dev/null; sleep 1; echo $(($(estado | sed 's/.*passos=//') - a)); }
  com=$(passos); painel notch alternar >/dev/null; sleep 1; q movimento '"nenhum"'; sem=$(passos); painel notch alternar >/dev/null; q movimento '"normal"'; echo "MOVIMENTO: com=$com sem=$sem" ;;
41) q textoEscala 2; painel notch alternar >/dev/null; sleep 2; echo "GRANDE: $(estado) $(notch)" ;;
42) painel notch alternar >/dev/null; q textoEscala 1; q tema '"claro"'; painel notch alternar >/dev/null; sleep 2; echo "CLARO: $(estado)" ;;
43) painel notch alternar >/dev/null; q tema '"escuro"'; painel ajustes abrir notch >/dev/null; sleep 4; ler; echo "POS: $(pos Mostrar) | $(pos Desfazer)" ;;
44) sleep 2; echo "LIGA: $(ajuste notch)" ;;
45) sleep 1; ler; echo "POS2: $(pos Desfazer)" ;;
46) sleep 3; echo "DESFEZ: $(ajuste notch) $(estado)" ;;
47) # N-06: cada opção vale na hora, sem reiniciar a interface
  so() { estado | sed 's/.*Virtual-1:\([a-z]*\[[a-z+]*\]\).*/\1/'; }
  d() { grep -ah "notch hover" /run/user/*/quickshell/by-id/*/log.log | tail -n 1 | sed "s/.*notch hover/HOVER:/" | cut -c1-90; echo "DIAG$1: $(estado | sed 's/.*Virtual-1:\([^ ]*\).*\(aberto=[^ ]*\).*/\1 \2/')"; } # onde o estado muda
  d 0
  pixel() { grim -g "960,4 1x1" /tmp/px.png; ffmpeg -loglevel error -i /tmp/px.png -f rawvideo -pix_fmt rgb24 - | od -An -tx1 | tr -d ' \n'; }
  q notchCor '"grafite"'; cor=$(pixel); q notchCor '"preto"'
  q notchTamanho '"grande"'; tam=$(notch | sed 's/.*xywh=[0-9]*,[0-9]*,\([0-9]*,[0-9]*\).*/\1/'); q notchTamanho '"normal"'
  q notchMidia false; setsid -f mpv --really-quiet --no-video --loop=inf /tmp/m/1.mp3 >/dev/null 2>&1; sleep 3
  painel notch alternar >/dev/null; sleep 1; d 1; sem=$(so); q notchMidia true; com=$(so); painel notch alternar >/dev/null; sleep 1; d 2; pkill -x mpv; sleep 2
  q notchMidiaSegundos 10; setsid -f mpv --really-quiet --no-video --loop=inf /tmp/m/2.mp3 >/dev/null 2>&1; sleep 6; dez=$(so); d 3; pkill -x mpv; sleep 8; d 4
  q notchMidiaSegundos 2; setsid -f mpv --really-quiet --no-video --loop=inf /tmp/m/1.mp3 >/dev/null 2>&1; sleep 6; dois=$(so); d 5; pkill -x mpv; q notchMidiaSegundos 4
  q notchGravacao false; setsid -f parecord /tmp/mic.wav >/dev/null 2>&1; sleep 3; mic="$(so),$(estado | grep -o 'microfones=[0-9]*')"; pkill -x parecord; q notchGravacao true
  q notchUrgente false; urgente; semurg="$(so),avisos=$(camada cxos-avisos)"; pkill -x notify-send; q notchUrgente true; sleep 4
  q notchUrgenteSegundos 5; urgente; a=$(so); sleep 5; urg="$a,$(so)"; q notchUrgenteSegundos 0; reabrir
  setsid -f foot >/dev/null 2>&1; sleep 4; hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "fullscreen", action = "set" })' >/dev/null; q notchTelaCheia true; cheia=$(notch); q notchTelaCheia false; pkill -x foot
  echo "AOVIVO: cor=$cor tam=$tam semmidia=$sem commidia=$com dez=$dez dois=$dois mic=$mic semurg=$semurg urg=$urg cheia=$cheia" ;;
48) sudo /usr/local/bin/cx-bateria-falsa >/dev/null; reabrir; so() { estado | sed 's/.*Virtual-1:\([a-z]*\[[a-z+]*\]\).*/\1/'; }
  q notchBateria false; sudo /usr/local/bin/cx-bateria-falsa tomada >/dev/null; sleep 2; sem=$(so)
  q notchBateria true; sudo /usr/local/bin/cx-bateria-falsa solta >/dev/null; sleep 2; com=$(so)
  sudo /usr/local/bin/cx-bateria-real; reabrir; echo "BATERIA-OPCAO: sem=$sem com=$com" ;;
49) # N-05: cada opção muda, volta com Desfazer e volta ao de fábrica, sem reiniciar a interface
  ok=0; total=0; ruins=""; pid=$(pgrep -x 'qs|quickshell' | head -1)
  while read -r chave valor <&3; do
    total=$((total + 1))
    antes=$(painel aparencia valor "$chave")
    q "$chave" " $valor"; mudou=$(painel aparencia valor "$chave")
    painel aparencia desfazer >/dev/null; sleep 3; voltou=$(painel aparencia valor "$chave")
    q "$chave" " $valor"; painel aparencia restaurar notch >/dev/null; sleep 2; fabrica=$(painel aparencia valor "$chave")
    if [ "$mudou" != "$antes" ] && [ "$voltou" = "$antes" ] && [ "$fabrica" = "$antes" ]; then ok=$((ok + 1)); else ruins="$ruins $chave($antes/$mudou/$voltou/$fabrica)"; fi
  done 3<<'OPCOES'
notch false
notchMonitor "CX-B"
notchOutros ["CX-B"]
notchLayout "recorte"
notchRecorteLargura 280
notchRecorteAltura 40
notchTamanho "grande"
notchCor "grafite"
notchMidia false
notchBateria false
notchGravacao false
notchUrgente false
notchMidiaSegundos 10
notchBateriaSegundos 2
notchUrgenteSegundos 30
notchTelaCheia true
notchBloqueio "nada"
OPCOES
  echo "OPCOES: ok=$ok de=$total mesma_interface=$([ "$pid" = "$(pgrep -x 'qs|quickshell' | head -1)" ] && echo sim || echo nao)$ruins" ;;
50) q notchBloqueio '"nada"'; urgente; rm -f /tmp/bloqueio.txt; setsid -f sh -c 'sleep 9; grim /tmp/b.png && ffmpeg -loglevel error -y -i /tmp/b.png -vf scale=iw*2:-2 /tmp/b2.png && tesseract /tmp/b2.png /tmp/bloqueio -l por' >/dev/null 2>&1; echo "BLOQUEIO2: pronto" ;;
51) t=$(tr '\n' ' ' </tmp/bloqueio.txt); r="nome=$(echo "$t" | grep -c 'urgente de') texto=$(echo "$t" | grep -cE 'segredo|abc123|Reuniao')"; q notchBloqueio '"app"'; reabrir; echo "BLOQUEIO2-LIDO: $r" ;;
52) q notchCor '"grafite"'; q notchTamanho '"grande"'; q notchMidiaSegundos 6; echo "GRAVADO: $(ajuste notchCor) $(ajuste notchTamanho) $(ajuste notchMidiaSegundos) rede=$(wc -l <"$guardado/rede")"; qs -p $c kill >/dev/null 2>&1; sleep 3; /usr/local/bin/cx-log-shell; systemctl reboot ;;
53) sleep 2; echo "DEPOIS: $(ajuste notchCor) $(ajuste notchTamanho) $(ajuste notchMidiaSegundos) $(estado) $(notch)"; /usr/local/bin/cx-log-shell; q notchCor '"preto"'; q notchTamanho '"normal"' ;;
esac
