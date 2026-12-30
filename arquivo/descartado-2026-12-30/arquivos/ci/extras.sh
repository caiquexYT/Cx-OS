# Modo "extras" da ISO, no sistema instalado (incluído por instalar-vm.sh):
# D-09: digital com o leitor virtual do libfprint. D-21: três programas do Windows pelo botão "Abrir".
entrar() { python3 -I "$AQUI/serial.py" "$SERIAL" "$SENHA" "$@"; }
ipc='XDG_RUNTIME_DIR=/run/user/$(id -u) WAYLAND_DISPLAY=wayland-1 qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call'
rodar() { entrar "$@" || true; } # um passo que falha aparece na conferência seguinte, sem parar o resto
confere() { if entrar "$2" >/dev/null; then echo "PASSOU $1"; else instalou=nao; echo "FALHOU $1"; fi; }
dedo() { rodar "python3 -I /usr/local/bin/cx-dedo 'SCAN $1'"; sleep 4; }

tecla esc 2 # o menu Iniciar ficou aberto
tecla alt-f4 3 # as boas-vindas do primeiro login
rodar 'pkill -x hypridle; true' # sem isto a tela apaga e trava enquanto o Bottles baixa
# O leitor virtual e a permissão para a porta serial já foram gravados no disco (com_serial).
rodar 'fprintd-list cx'
confere "D-09: o relatório do computador mostra o leitor" 'cxos-compatibilidade | grep "^ok|Digital|"'
# Cadastra um dedo para cx e liga o sudo (o que o botão "Cadastrar" faz, sem a janela de senha).
# O leitor virtual pede seis leituras; manda até o cadastro terminar.
rodar '(s timeout 90 stdbuf -oL fprintd-enroll cx >/tmp/cadastro.log 2>&1 &); sleep 5; for i in $(seq 10); do grep -q enroll-completed /tmp/cadastro.log && break; python3 -I /usr/local/bin/cx-dedo "SCAN d1"; sleep 1; done; cat /tmp/cadastro.log'
confere "D-09: digital cadastrada" 'grep enroll-completed /tmp/cadastro.log && fprintd-list cx | grep -- "- #"'
# A senha vazia no sudo só passa se o dedo valer.
# Uma leitura só: uma que sobrasse ficaria esperando o leitor e destravaria a tela logo adiante.
confere "D-09: o dedo vale no lugar da senha no sudo" '(sleep 6; python3 -I /usr/local/bin/cx-dedo "SCAN d1") >/dev/null 2>&1 & s true; s /usr/lib/cxos/digital ligar; sudo -k; echo | timeout 60 sudo -S -p "" true'
rodar "$ipc ajustes abrir contas"; sleep 6; foto 36-contas-digital
tecla alt-f4 3
rodar "pkill -f '[c]x-dedo'; true"
rodar "$ipc lock lock"; sleep 5; foto 37-bloqueio-digital
confere "D-09: tela travada" "$ipc lock travado | grep true"
dedo outro; foto 38-dedo-errado
confere "D-09: o dedo errado não destrava" "$ipc lock travado | grep true"
dedo d1; foto 39-destravado
confere "D-09: o dedo certo destrava a tela" "$ipc lock travado | grep false"

# Seção 12: num computador de nível 4 o instalador só segue depois de a pessoa marcar a caixa.
rodar 'touch /tmp/cx-nivel4'
confere "Seção 12: o relatório diz nível 4" 'cxos-compatibilidade | grep "^nivel|4|"'
rodar "$ipc compatibilidade abrir"; sleep 6; foto 40-nivel-4
tecla ret 3
confere "Seção 12: sem marcar a caixa o instalador não abre" 'test ! -e /tmp/cxos-instalar.chamado'
tecla tab 1; tecla spc 2; foto 40-nivel-4-marcado
tecla ret 3
confere "Seção 12: com a caixa marcada o instalador abre" 'grep -qx -- --agora /tmp/cxos-instalar.chamado'
rodar 'rm -f /tmp/cx-nivel4 /tmp/cxos-instalar.chamado'
rodar "$ipc compatibilidade abrir"; sleep 6; foto 41-nivel-2
confere "Seção 12: esta máquina virtual é nível 2" 'cxos-compatibilidade | grep "^nivel|2|"'
tecla esc 2

# M-01: o arquivo de medição traz o tempo para ligar.
confere "M-01: a medição gravada traz o tempo para ligar" 'cxos medir gravar 0 && grep -h "^# ligar: Startup finished" "$(xdg-user-dir DOCUMENTS)"/cxos-desempenho-*.csv'

u=https://github.com
rodar "cd ~/Downloads && curl -sSLfO $u/ip7z/7zip/releases/download/26.06/7z2606-x64.exe -O $u/notepad-plus-plus/notepad-plus-plus/releases/download/v8.9.9.1/npp.8.9.9.1.portable.x64.zip -O $u/WinMerge/winmerge/releases/download/v2.16.60.2/WinMerge-2.16.60.2-x64-Setup.exe && python3 -m zipfile -e npp.8.9.9.1.portable.x64.zip npp && ls -l . npp/notepad++.exe"
confere "D-21: .exe abre a janela do Cx OS" 'xdg-mime query default "$(xdg-mime query filetype ~/Downloads/npp/notepad++.exe)" | grep cxos-windows'
n=3
for p in "npp/notepad++.exe|notepad[+][+][.]exe" "7z2606-x64.exe|7z2606-x64[.]exe" "WinMerge-2.16.60.2-x64-Setup.exe|WinMerge"; do
  arq=${p%|*}; proc=${p#*|}; n=$((n + 1))
  rodar "$ipc windows abrir /home/cx/Downloads/$arq"; sleep 5; foto "3$n-a-janela"
  tecla tab 1; tecla spc 5; foto "3$n-aa-depois-do-abrir"
  achou=
  # Na primeira vez baixa o Bottles e o ambiente; cada consulta cabe no prazo da porta serial.
  for i in $(seq $((n == 4 ? 100 : 30))); do
    if entrar "ps -eo args | grep -v 'bottles-cli\|programa-windows\|grep' | grep -i '$proc'" >/dev/null 2>&1; then achou=sim; break; fi
    if [ $((i % 8)) = 0 ]; then rodar "flatpak list --user --app --columns=application; ps -eo args | grep -E 'programa-windows|flatpak|bottles' | grep -v grep | cut -c1-150 | head -8"; fi
    sleep 15
  done
  sleep 60; foto "3$n-b-programa"
  if [ -n "$achou" ]; then echo "PASSOU D-21: ${arq##*/} abriu pelo botão Abrir"; else instalou=nao; echo "FALHOU D-21: ${arq##*/}"; fi
  rodar 'flatpak kill com.usebottles.bottles; pkill -f wineserver; true'; sleep 8
done

# 1.1: a mensagem no bloqueio e a tela de entrada, que só muda com o administrador.
m='Achou este computador? Ligue para a escola.'
rodar "$ipc aparencia mudar bloqueioMensagem '\"$m\"'"
rodar "$ipc lock lock"; sleep 5; foto 40-bloqueio-com-mensagem
digitar "$SENHA"; tecla ret 5
rodar "s /usr/lib/cxos/digital desligar; s /usr/lib/cxos/entrada data=1 h12=0 relogio=grande fundo=ondas cor=#0b0c0f 'mensagem=$m'"
confere "1.1 telas: a tela de entrada guarda a escolha" "grep -x 'mensagem=$m' /var/lib/cxos/entrada"
rodar '(sleep 3; s systemctl restart greetd) >/dev/null 2>&1 & true' # o serial acrescenta "; echo" depois: sem o "true", erro de sintaxe
sleep 30; rodar 'until pgrep -f "[e]ntrada.qml" >/dev/null; do sleep 2; done'; sleep 10; foto 41-tela-de-entrada-personalizada
# Olhar para a tela, e não só para o arquivo: a primeira versão gravava certo e a tela não lia.
# letra clara e pequena: sem separar do fundo, o OCR não lê nada
convert "$R/41-tela-de-entrada-personalizada.png" -colorspace Gray -resize 200% -level 50%,100% -negate /tmp/entrada-ocr.png
if tesseract /tmp/entrada-ocr.png stdout 2>/dev/null | grep -q escola; then echo "PASSOU 1.1 telas: a mensagem aparece na tela de entrada"
else instalou=nao; echo "FALHOU 1.1 telas: a mensagem não apareceu na tela de entrada"; fi
digitar "$SENHA"; tecla ret 30; foto 42-depois-de-entrar
confere "1.1 telas: depois da tela de entrada nova, a área de trabalho abre" 'pgrep -f "[c]x.qml"'
l=$(entrar 's /usr/local/bin/cx-log-shell' || true); echo "$l"
if grep -qE 'LOG-SHELL: instancias=[1-9][0-9]* linhas=[1-9][0-9]* erros=0' <<<"$l"; then echo "PASSOU interface: nenhum erro de QML/JS no sistema instalado"
else instalou=nao; echo "FALHOU interface: erros de QML/JS no registro (ou registro não lido)"; fi
