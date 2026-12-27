# Modo "extras" da ISO, no sistema instalado (incluído por instalar-vm.sh):
# D-09: digital com o leitor virtual do libfprint. D-21: três programas do Windows pelo botão "Abrir".
entrar() { python3 -I "$AQUI/serial.py" "$SERIAL" "$SENHA" "$@"; }
ipc='XDG_RUNTIME_DIR=/run/user/$(id -u) WAYLAND_DISPLAY=wayland-1 qs -p /etc/xdg/quickshell/cxos/cx.qml ipc call'
confere() { if entrar "$2" >/dev/null; then echo "PASSOU $1"; else instalou=nao; echo "FALHOU $1"; fi; }
dedo() { entrar "python3 -I /usr/local/bin/cx-dedo 'SCAN $1'"; sleep 4; }

tecla esc 2 # o menu Iniciar ficou aberto
entrar 's mkdir -p /etc/systemd/system/fprintd.service.d' \
  'printf "[Service]\nEnvironment=FP_VIRTUAL_DEVICE_STORAGE=/run/cxfp/s\nRuntimeDirectory=cxfp\nUMask=0000\nExecStart=\nExecStart=/usr/lib/fprintd -t\n" >/tmp/fp.conf; s cp /tmp/fp.conf /etc/systemd/system/fprintd.service.d/teste.conf' \
  's systemctl daemon-reload; s systemctl restart fprintd; sleep 2; fprintd-list cx'
confere "D-09: o relatório do computador mostra o leitor" 'cxos-compatibilidade | grep "^ok|Digital|"'
# Cadastra um dedo para cx e liga o sudo (o que o botão "Cadastrar" faz, sem a janela de senha).
entrar '(s timeout 60 stdbuf -oL fprintd-enroll cx >/tmp/cadastro.log 2>&1 &); sleep 5; for i in 1 2 3 4 5; do python3 -I /usr/local/bin/cx-dedo "SCAN d1"; done; sleep 3; cat /tmp/cadastro.log'
confere "D-09: digital cadastrada" 'grep enroll-completed /tmp/cadastro.log && fprintd-list cx | grep -- "- #"'
# A senha vazia no sudo só passa se o dedo valer.
confere "D-09: o dedo vale no lugar da senha no sudo" '(sleep 6; python3 -I /usr/local/bin/cx-dedo "SCAN d1") >/dev/null 2>&1 & sleep 0; s true; s /usr/lib/cxos/digital ligar; sudo -k; echo | timeout 60 sudo -S -p "" true'
entrar "$ipc ajustes abrir contas"; sleep 6; foto 36-contas-digital
tecla alt-f4 3
entrar "$ipc lock lock"; sleep 5; foto 37-bloqueio-digital
confere "D-09: tela travada" "$ipc lock travado | grep true"
dedo outro; foto 38-dedo-errado
confere "D-09: o dedo errado não destrava" "$ipc lock travado | grep true"
dedo d1; foto 39-destravado
confere "D-09: o dedo certo destrava a tela" "$ipc lock travado | grep false"

u=https://github.com
entrar "cd ~/Downloads && curl -sSLfO $u/ip7z/7zip/releases/download/26.06/7z2606-x64.exe -O $u/notepad-plus-plus/notepad-plus-plus/releases/download/v8.9.9.1/npp.8.9.9.1.portable.x64.zip -O $u/WinMerge/winmerge/releases/download/v2.16.60.2/WinMerge-2.16.60.2-x64-Setup.exe && python3 -m zipfile -e npp.8.9.9.1.portable.x64.zip npp && ls -l . npp/notepad++.exe"
confere "D-21: .exe abre a janela do Cx OS" 'xdg-mime query default "$(xdg-mime query filetype ~/Downloads/npp/notepad++.exe)" | grep cxos-windows'
n=3
for p in "npp/notepad++.exe|notepad[+][+][.]exe" "7z2606-x64.exe|7z2606-x64[.]exe" "WinMerge-2.16.60.2-x64-Setup.exe|WinMerge"; do
  arq=${p%|*}; proc=${p#*|}; n=$((n + 1))
  entrar "$ipc windows abrir /home/cx/Downloads/$arq"; sleep 5; foto "3$n-a-janela"
  tecla tab 1; tecla spc 5
  achou=
  # Na primeira vez baixa o Bottles e o ambiente; cada consulta cabe no prazo da porta serial.
  for i in $(seq 60); do
    if entrar "ps -eo args | grep -v 'bottles-cli\|grep' | grep -i '$proc'" >/dev/null 2>&1; then achou=sim; break; fi
    sleep 15
  done
  sleep 30; foto "3$n-b-programa"
  if [ -n "$achou" ]; then echo "PASSOU D-21: ${arq##*/} abriu pelo botão Abrir"; else instalou=nao; echo "FALHOU D-21: ${arq##*/}"; fi
  entrar 'flatpak kill com.usebottles.bottles; pkill -f wineserver; true'; sleep 8
done
