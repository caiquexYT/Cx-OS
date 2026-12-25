#!/usr/bin/env bash
# Disco com um "Windows" (partição EFI com o gerenciador de boot da Microsoft e uma partição NTFS com
# documentos), para testar a instalação ao lado sem perder nada.  criar DISCO | conferir DISCO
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
  ini=$(sgdisk -i "$1" "$disco" | awk '/^First sector:/ { print $3 }')
  tam=$(sgdisk -i "$1" "$disco" | awk '/^Partition size:/ { print $3 }')
  L=$(sudo losetup -f --show -o $((ini * 512)) --sizelimit $((tam * 512)) "$disco")
}

if [ "$acao" = criar ]; then
  truncate -s 40G "$disco"
  sgdisk -n1:0:+260M -t1:ef00 -n2:0:+16M -t2:0c01 -n3:0:0 -t3:0700 "$disco" >/dev/null
  parte 1; sudo mkfs.vfat -F32 -n SYSTEM "$L" >/dev/null
  parte 3; sudo mkfs.ntfs -Q -L Windows "$L" >/dev/null
  parte 1; sudo mount "$L" "$M"
  sudo mkdir -p "$M/EFI/Microsoft/Boot"
  head -c 65536 /dev/urandom | sudo tee "$M/EFI/Microsoft/Boot/bootmgfw.efi" >/dev/null
  head -c 4096 /dev/urandom | sudo tee "$M/EFI/Microsoft/Boot/BCD" >/dev/null # o detector exige os dois
  sudo sh -c "cd '$M' && sha256sum EFI/Microsoft/Boot/bootmgfw.efi" >/tmp/windows-efi.sha
  sudo umount "$M"
  parte 3; sudo mount -t ntfs-3g "$L" "$M"
  sudo mkdir -p "$M/Users/ana/Documents" "$M/Windows/System32"
  head -c 200M /dev/urandom | sudo tee "$M/Users/ana/Documents/fotos.zip" >/dev/null
  echo "documento importante" | sudo tee "$M/Users/ana/Documents/importante.txt" >/dev/null
  sudo sh -c "cd '$M' && sha256sum Users/ana/Documents/*" >/tmp/windows-docs.sha
  sudo umount "$M"
  exit 0
fi

erros=0
ok() { if "${@:2}" >/dev/null 2>&1; then echo "OK   $1"; else echo "ERRO $1"; erros=$((erros + 1)); fi; }
sgdisk -p "$disco"
parte 3; sudo mount -t ntfs-3g -o ro "$L" "$M"
ok "documentos do Windows iguais" sudo sh -c "cd '$M' && sha256sum -c /tmp/windows-docs.sha"
sudo umount "$M"
parte 1; sudo mount -o ro "$L" "$M"
ok "boot do Windows igual" sudo sh -c "cd '$M' && sha256sum -c /tmp/windows-efi.sha"
sudo umount "$M"
raiz=
for n in $(sgdisk -p "$disco" | awk '$1 ~ /^[0-9]+$/ { print $1 }'); do
  parte "$n"; [ "$(sudo blkid -p -o value -s TYPE "$L")" = ext4 ] && raiz=$n && break
done
ok "partição do Cx OS criada" test -n "$raiz"
if [ -n "$raiz" ]; then
  parte "$raiz"; sudo mount -o ro "$L" "$M"
  ok "Windows aparece no menu de boot" sudo grep -q "Windows Boot Manager" "$M/boot/grub/grub.cfg"
  ok "detector de outros sistemas continua instalado" test -x "$M/usr/bin/os-prober"
  sudo umount "$M"
fi
[ "$erros" = 0 ]
