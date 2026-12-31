#!/bin/sh
# Níveis de suporte (lista mestre, seção 12): o relatório do computador, com um computador de mentira em cada caso.
set -eu
aqui=$(cd "$(dirname "$0")" && pwd); d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
mkdir -p "$d/bin"
printf '#!/bin/sh\ncat "%s/lspci"\n' "$d" >"$d/bin/lspci"
printf '#!/bin/sh\nexit 0\n' >"$d/bin/fprintd-list"
chmod 755 "$d/bin/lspci" "$d/bin/fprintd-list"
pc() { # computador comum: Intel, 8 GB, som, Wi-Fi Intel
  r=$d/r; rm -rf "$r"; : >"$d/lspci"
  mkdir -p "$r/proc/asound" "$r/sys/class/drm/card0/device" "$r/sys/class/net/wlan0/wireless" "$r/sys/class/net/wlan0/device" \
    "$r/sys/block/sda/queue" "$r/sys/class/dmi/id" "$r/usr/share/cxos" "$r/sys/drivers/iwlwifi" "$r/sys/drivers/mt7921e" "$r/sys/drivers/mt7925e"
  printf 'model name\t: Teste\nflags\t\t: fpu lm\n' >"$r/proc/cpuinfo"
  echo 'MemTotal: 8000000 kB' >"$r/proc/meminfo"
  echo ' 0 [PCH ]: HDA-Intel' >"$r/proc/asound/cards"
  echo 0x8086 >"$r/sys/class/drm/card0/device/vendor"
  wifi iwlwifi
  echo 500000000 >"$r/sys/block/sda/size"; echo 0 >"$r/sys/block/sda/removable"; echo 0 >"$r/sys/block/sda/queue/rotational"
  echo Fabricante >"$r/sys/class/dmi/id/sys_vendor"; echo 'Modelo 1' >"$r/sys/class/dmi/id/product_name"
  cp "$aqui/../distro/raiz/usr/share/cxos/maquinas-nivel1" "$r/usr/share/cxos/"
}
wifi() { rm -f "$r/sys/class/net/wlan0/device/driver"; ln -s "$r/sys/drivers/$1" "$r/sys/class/net/wlan0/device/driver"; }
placa2() { mkdir -p "$r/sys/class/drm/card1/device"; echo "$1" >"$r/sys/class/drm/card1/device/vendor"; }
confere() { # nível esperado, caso
  s=$(PATH="$d/bin:$PATH" CXOS_RAIZ=$r CXOS_PARTICOES='' sh "$aqui/../distro/raiz/usr/bin/cxos-compatibilidade")
  n=$(printf '%s\n' "$s" | sed -n 's/^nivel|\([1-4]\)|.*/\1/p')
  if [ "$n" = "$1" ]; then echo "PASSOU nível $1: $2"; else echo "FALHOU nível $1: $2 deu '$n'"; printf '%s\n' "$s"; exit 1; fi
}
pc;                                                        confere 2 "computador comum"
pc; echo 0x10de >"$r/sys/class/drm/card0/device/vendor";   confere 3 "NVIDIA"
pc; echo 0x1002 >"$r/sys/class/drm/card0/device/vendor";   confere 3 "AMD sem firmware"
pc; placa2 0x1002;                                         confere 3 "duas placas de vídeo"
pc; wifi mt7921e;                                          confere 3 "Wi-Fi MT7921/MT7922"
pc; wifi mt7925e;                                          confere 3 "Wi-Fi MT7925"
pc; echo 'MemTotal: 2000000 kB' >"$r/proc/meminfo";        confere 4 "2 GB de memória"
pc; rm -r "$r/sys/class/drm/card0";                        confere 4 "sem placa de vídeo"
pc; echo 'flags : fpu' >"$r/proc/cpuinfo";                 confere 4 "processador de 32 bits"
pc; rm -r "$r/sys/class/net/wlan0"; echo '00:14.3 Network controller: X' >"$d/lspci"; confere 4 "Wi-Fi sem driver"
pc; : >"$r/proc/asound/cards";                             confere 2 "sem placa de som"
pc; : >"$r/proc/asound/cards"; echo '00:1f.3 Audio device: X' >"$d/lspci"; confere 4 "placa de som sem driver"
pc; echo 'Fabricante|Modelo 1' >>"$r/usr/share/cxos/maquinas-nivel1"; confere 1 "modelo testado"
pc; echo 'Fabricante|Modelo 1' >>"$r/usr/share/cxos/maquinas-nivel1"; echo 'MemTotal: 2000000 kB' >"$r/proc/meminfo"; confere 4 "modelo testado com 2 GB"
