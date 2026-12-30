# Modo "gelo" da ISO, no sistema instalado (incluído por instalar-vm.sh): programas minimizados são pausados
# (N-04), continuam assim por 30 minutos e voltam como estavam, ao restaurar a janela ou ao abrir de novo.
tecla esc 2; tecla alt-f4 3 # o menu Iniciar e as boas-vindas do primeiro login
rodar 'pkill -x hypridle; true' # 30 minutos sem ninguém: sem bloquear nem suspender
janela() { o janelas | awk -v c="$1" '$1 == "janela" && $2 == c {print $3; exit}'; }
grupo() { grep -a "^grupo .*$2" <<<"$1" | head -1; }
rss() { grupo "$1" "$2" | grep -o 'rss=[0-9]*' | cut -d= -f2; }
menu() { tecla meta_l 2; digitar "$1"; sleep 2; tecla ret 2; } # pelo menu, como a pessoa abre
o "ipc ajustes abrir desempenho"; sleep 5; foto 50-opcao-desempenho; tecla alt-f4 3 # a opção como vem: "Nunca"
o "gravar congelarMin=1"; rodar 'pkill -x hypridle; true' # a interface religa o hypridle ao abrir
menu editor; sleep 12; ed=$(janela org.gnome.TextEditor); digitar textoguardado; sleep 2
menu firefox; sleep 45; ff=$(janela firefox); foto 50-abertos
antes=$(o pausados); echo "$antes"
if [ -z "$ed" ] || [ -z "$ff" ]; then falhou "os dois programas não abriram"; return 0; fi
o "mover $ed special:minimized"; o "mover $ff special:minimized"
sleep 240 # a pausa espera 1 minuto parado; o Firefox novo ainda baixa listas no começo
s=$(o pausados); echo "$s"
tem "o editor minimizado foi pausado" "$(grupo "$s" gnome-text)" 'frozen 1'
tem "o Firefox minimizado foi pausado" "$(grupo "$s" firefox)" 'frozen 1'
a=$(rss "$antes" firefox); d=$(rss "$s" firefox)
if [ "${a:-0}" -gt 0 ] && [ "${d:-0}" -lt $((a * 7 / 10)) ]; then passou "o Firefox pausado libera memória (${a} kB antes, ${d} kB pausado)"
else falhou "o Firefox pausado não liberou memória: ${a:-?} kB antes, ${d:-?} kB pausado"; fi
echo "MEMORIA-EDITOR: antes=$(rss "$antes" gnome-text) pausado=$(rss "$s" gnome-text)"
sleep 1860
s=$(o pausados); echo "$s"; foto 50-depois-de-30-minutos
tem "depois de 30 minutos, o editor continua pausado" "$(grupo "$s" gnome-text)" 'frozen 1'
tem "depois de 30 minutos, o Firefox continua pausado" "$(grupo "$s" firefox)" 'frozen 1'
w=$(o janelas); echo "$w"
tem "depois de 30 minutos, as janelas continuam lá, sem aviso de programa travado" "$w" "$ff special:minimized"
# Abrir de novo (chamada pelo D-Bus ao programa pausado) tem de acordar só ele.
o "abrir gnome-text-editor --new-window"; sleep 10
w=$(o janelas); s=$(o pausados); echo "$w"; echo "$s"; foto 50-editor-de-novo
tem "abrir de novo um programa pausado funciona" "$(grep -c 'janela org.gnome.TextEditor' <<<"$w")" '^[2-9]'
tem "abrir de novo acorda só o programa chamado" "$(grupo "$s" firefox)" 'frozen 1'
# Restaurar a janela (como a barra faz) devolve o programa, e ele responde.
o "mover $ff 1"; o "focar $ff"; sleep 3
s=$(o pausados); echo "$s"
tem "restaurar a janela devolve o programa" "$(grupo "$s" firefox)" 'frozen 1' nao
tecla ctrl-shift-p 8; foto 50-firefox-respondendo # janela privativa nova: o programa atende
tem "o Firefox restaurado responde" "$(o janelas | grep -c 'janela firefox')" '^[2-9]'
o "mover $ed 1"; o "focar $ed"; sleep 2; tecla ctrl-a 1; tecla ctrl-c 2; foto 50-editor-restaurado
tem "o texto não salvo continua no editor" "$(rodar 'wl-paste -n')" 'textoguardado'
# N-06: o monitor de memória fecha um programa só depois de confirmar.
o "ipc ajustes abrir desempenho"; sleep 12; foto 50-memoria
antes=$(o janelas | grep -c 'janela firefox' || true)
f=$(achar 50-memoria '^Fechar'); if [ -n "$f" ]; then usar clicar $f; sleep 2; else falhou "não achei o botão Fechar"; fi
foto 50-memoria-pergunta
tem "fechar pede confirmação antes" "$(o janelas | grep -c 'janela firefox' || true)" "^$antes\$"
# o "Sim" (botão claro, que a leitura da tela não acha) abre 50 pontos à esquerda de onde estava o "Fechar"
if [ -n "${f:-}" ]; then usar clicar $((${f% *} - 50)) "${f#* }"; sleep 8; fi
foto 50-memoria-fechado
w=$(o janelas); echo "$w"
tem "confirmado, o programa fecha" "$(grep -cE 'janela (firefox|org.gnome.TextEditor)' <<<"$w")" "^[0-2]\$"
l=$(rodar 's /usr/local/bin/cx-log-shell'); echo "$l"
tem "interface: nenhum erro de QML/JS" "$l" 'LOG-SHELL: instancias=[1-9][0-9]* linhas=[1-9][0-9]* erros=0'
