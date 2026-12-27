#!/usr/bin/env bash
# Disco com um "Windows" (partição EFI com o gerenciador de boot da Microsoft e uma partição NTFS com
# documentos), para testar a instalação ao lado sem perder nada.  criar DISCO | conferir DISCO
# Com MBR=1: o disco de um computador antigo (BIOS), com a partição "Reservado pelo Sistema" e a do Windows.
set -euo pipefail
acao=${1:?criar|conferir}; disco=${2:?disco}
M=$(mktemp -d); L=
soltar() { [ -z "$L" ] || sudo losetup -d "$L"; L=; }
fim() { mountpoint -q "$M" && sudo umount "$M"; soltar; }
trap fim EXIT
# Partição N como um disco à parte, pelo ponto onde começa (os nomes loop0p1 nem sempre aparecem).
parte() { # número
  local ini tam
  soltar
  read -r ini tam < <(partx -b -g -n "$1" -o START,SECTORS "$disco")
  L=$(sudo losetup -f --show -o $((ini * 512)) --sizelimit $((tam * 512)) "$disco")
}

if [ "$acao" = criar ]; then
  truncate -s 40G "$disco"
  if [ -n "${MBR:-}" ]; then
    printf 'label: dos\nsize=500M, type=7, bootable\ntype=7\n' | sfdisk -q "$disco"
    boot=(1 bootmgr Boot/BCD); win=2
    parte 1; sudo mkfs.ntfs -Q -L "Reservado" "$L" >/dev/null
  else
    sgdisk -n1:0:+260M -t1:ef00 -n2:0:+16M -t2:0c01 -n3:0:0 -t3:0700 "$disco" >/dev/null
    boot=(1 EFI/Microsoft/Boot/bootmgfw.efi EFI/Microsoft/Boot/BCD); win=3
    parte 1; sudo mkfs.vfat -F32 -n SYSTEM "$L" >/dev/null
  fi
  parte "$win"; sudo mkfs.ntfs -Q -L Windows "$L" >/dev/null
  parte 1; sudo mount "$L" "$M"
  sudo mkdir -p "$M/$(dirname "${boot[1]}")" "$M/$(dirname "${boot[2]}")"
  if [ -z "${MBR:-}" ] && [ -f "${WINEFI:-}" ]; then sudo cp "$WINEFI" "$M/${boot[1]}" # D-03: este liga de verdade
  else head -c 65536 /dev/urandom | sudo tee "$M/${boot[1]}" >/dev/null; fi
  head -c 4096 /dev/urandom | sudo tee "$M/${boot[2]}" >/dev/null # o detector exige os dois
  sudo sh -c "cd '$M' && sha256sum ${boot[1]}" >/tmp/windows-efi.sha
  sudo umount "$M"
  parte "$win"; sudo mount -t ntfs-3g "$L" "$M"
  sudo mkdir -p "$M/Users/ana/Documents" "$M/Windows/System32"
  head -c 200M /dev/urandom | sudo tee "$M/Users/ana/Documents/fotos.zip" >/dev/null
  echo "documento importante" | sudo tee "$M/Users/ana/Documents/importante.txt" >/dev/null
  echo '<?xml version="1.0"?><WLANProfile xmlns="http://www.microsoft.com/networking/WLAN/profile/v1"><name>RedeDoWindows</name><SSIDConfig><SSID><name>RedeDoWindows</name></SSID></SSIDConfig><connectionType>ESS</connectionType><connectionMode>auto</connectionMode><MSM><security><authEncryption><authentication>WPA2PSK</authentication><encryption>AES</encryption><useOneX>false</useOneX></authEncryption><sharedKey><keyType>passPhrase</keyType><protected>false</protected><keyMaterial>senha-de-teste</keyMaterial></sharedKey></security></MSM></WLANProfile>' | sudo tee "$M/Users/ana/Documents/Wi-Fi-RedeDoWindows.xml" >/dev/null # D-06
  fav="$M/Users/ana/AppData/Local/Google/Chrome/User Data/Default" # D-07
  sudo mkdir -p "$fav"
  echo '{"roots":{"bookmark_bar":{"type":"folder","name":"Barra","children":[{"type":"url","name":"Exemplo","url":"https://cxos-exemplo.invalid/"}]}}}' | sudo tee "$fav/Bookmarks" >/dev/null
  sudo sh -c "cd '$M' && sha256sum Users/ana/Documents/*" >/tmp/windows-docs.sha
  sudo umount "$M"
  exit 0
fi

erros=0
ok() { if "${@:2}" >/dev/null 2>&1; then echo "OK   $1"; else echo "ERRO $1"; erros=$((erros + 1)); fi; }
sfdisk -l "$disco"
[ -n "${MBR:-}" ] && win=2 || win=3
parte "$win"; sudo mount -t ntfs-3g -o ro "$L" "$M"
ok "documentos do Windows iguais" sudo sh -c "cd '$M' && sha256sum -c /tmp/windows-docs.sha"
sudo umount "$M"
parte 1; sudo mount -o ro "$L" "$M"
ok "boot do Windows igual" sudo sh -c "cd '$M' && sha256sum -c /tmp/windows-efi.sha"
sudo umount "$M"
raiz=
for n in $(partx -g -o NR "$disco"); do
  parte "$n" 2>/dev/null || continue # a partição estendida (MBR) não tem sistema
  [ "$(sudo blkid -p -o value -s TYPE "$L")" = btrfs ] && raiz=$n && break
done
if [ -n "${REMOVIDO:-}" ]; then
  ok "partição do Cx OS apagada" test -z "$raiz"
  parte 1; sudo mount -o ro "$L" "$M"
  ok "arranque do Cx OS tirado da partição EFI" test ! -e "$M/EFI/cxos"
  ok "caminho reserva é o do Windows" sudo cmp -s "$M/EFI/BOOT/BOOTX64.EFI" "$M/EFI/Microsoft/Boot/bootmgfw.efi"
  sudo umount "$M"
  [ "$erros" = 0 ]; exit
fi
ok "partição do Cx OS criada" test -n "$raiz"
if [ -n "$raiz" ]; then
  parte "$raiz"; sudo mount -o ro,subvol=@ "$L" "$M"
  ok "Windows aparece no menu de boot" sudo grep -q "menuentry .Windows" "$M/boot/grub/grub.cfg"
  ok "detector de outros sistemas continua instalado" test -x "$M/usr/bin/os-prober"
  sudo umount "$M"
fi
[ "$erros" = 0 ]
