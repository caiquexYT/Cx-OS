#!/bin/bash
# D-21: três programas do Windows pelo mesmo script que o Cx OS usa, com o Bottles do Flathub.
set -u
mkdir -p ~/Downloads && cd ~/Downloads
pegar() { gh api "repos/$1/releases/latest" --jq "[.assets[] | select(.name|test(\"$2\"))][0].browser_download_url"; }
for par in 'ip7z/7zip:^7z[0-9]+-x64.exe$' 'notepad-plus-plus/notepad-plus-plus:portable.x64.zip$' 'WinMerge/winmerge:x64-Setup.exe$'; do
  u=$(pegar "${par%%:*}" "${par#*:}"); echo "BAIXA $u"; curl -sSLO "$u"; done
unzip -qo npp.*.zip -d npp
Xvfb :9 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 3; export DISPLAY=:9
eval "$(dbus-launch --sh-syntax)"
foto() { import -window root "/tmp/$1.png" 2>/dev/null; }
fechar() { pkill -f wineserver; pkill -f '\.exe'; sleep 8; }
b() { timeout 600 flatpak run --command=bottles-cli com.usebottles.bottles "$@"; }
echo "=== o script, com o Notepad++"
timeout 900 sh "$GITHUB_WORKSPACE/distro/raiz/usr/lib/cxos/programa-windows" "$HOME/Downloads/npp/notepad++.exe"; echo "codigo=$?"
sleep 40; foto 1-notepad
pgrep -f 'notepad\+\+\.exe' >/dev/null && echo "PASSOU D-21: Notepad++ abriu pelo script"; fechar
C=~/.var/app/com.usebottles.bottles/data/bottles/bottles/cx/drive_c
for p in "7z*.exe:/S:Program Files/7-Zip/7zFM.exe:2-7zip" "WinMerge*.exe:/VERYSILENT /SUPPRESSMSGBOXES /NORESTART:Program Files/WinMerge/WinMergeU.exe:3-winmerge"; do
  IFS=: read -r arq op exe nome <<<"$p"; f=$(echo $HOME/Downloads/$arq)
  echo "=== instalar $arq"
  timeout 300 flatpak run --filesystem="$HOME/Downloads":ro --command=bottles-cli com.usebottles.bottles run -b cx -e "$f" -- $op >/tmp/inst.log 2>&1 &
  for i in $(seq 30); do [ -f "$C/$exe" ] && break; sleep 5; done; sleep 15; fechar
  ls -l "$C/$exe" || { echo "FALHOU D-21: $nome não instalou"; tail -20 /tmp/inst.log; find "$C" -maxdepth 3 -iname '*merge*' -o -maxdepth 3 -iname '*7z*' | head; continue; }
  b run -b cx -e "$C/$exe" >/dev/null 2>&1 &
  sleep 40; foto "$nome"
  pgrep -f "$(basename "$exe")" >/dev/null && echo "PASSOU D-21: $nome instalado e aberto"; fechar
done
for p in /tmp/*.png; do convert "$p" -resize 640x400 -quality 55 "${p%.png}.jpg"; echo "--- BASE64 $(basename "${p%.png}")"; base64 -w 120 "${p%.png}.jpg"; echo "--- FIM-BASE64"; done
