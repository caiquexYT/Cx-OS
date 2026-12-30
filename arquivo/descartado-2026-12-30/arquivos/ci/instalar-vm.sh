#!/usr/bin/env bash
# No runner (com KVM): liga a ISO em UEFI com um disco vazio, instala pelo instalador gráfico (mouse
# e teclado, como uma pessoa), reinicia pelo disco, entra e captura cada passo.
# Com "lado" no segundo argumento, o disco já tem um Windows (falso) e a instalação é ao lado dele.
# Com "bios", a máquina não tem UEFI (computador antigo); "lado-bios" junta os dois.
# Com "manual", as partições são criadas à mão no instalador (EFI e raiz em ext4).
set -euo pipefail
# As telas e o registro do instalador vão para o log mesmo quando o teste para no meio.
telas() {
  local png
  for png in "${R:-/nada}"/[0-5]*.png; do
    [ -e "$png" ] || continue
    convert "$png" -resize 960x540 -quality 60 "${png%.png}.jpg"
    echo "--- BASE64 $(basename "${png%.png}")"; base64 -w 120 "${png%.png}.jpg"; echo "--- FIM-BASE64"
  done
  echo "--- registro do instalador (fim)"
  grep -aE "ERROR|WARNING|Job|failed|Failed" "${R:-/nada}/instalacao.log" 2>/dev/null | tail -80 || true
}
trap telas EXIT
D=$(realpath "${1:?pasta com a ISO}"); MODO=${2:-vazio}
R="$D/resultado"; AQUI=$(dirname "$(realpath "$0")")
ISO=$(ls "$D"/*.iso)
M=/tmp/cx-mon-inst; Q=/tmp/cx-qmp-inst; V=/tmp/cx-qmp-video-inst; SERIAL=/tmp/cx-serial
# GRAVAR=1: a instalação em disco vazio vira um vídeo (ci/video.sh).
legenda() { :; }; fator() { :; }
[ -n "${GRAVAR:-}" ] && [ "$MODO" = vazio ] && . "$AQUI/video.sh" || GRAVAR=
if [[ $MODO == lado* ]]; then
  R="$R/$MODO"; mkdir -p "$R"; DISCO=/tmp/disco.raw; FORMATO=raw
  [ "$MODO" = lado-bios ] && export MBR=1
  export WINEFI="$D/resultado/windows-de-teste.efi"
  bash "$AQUI/windows-falso.sh" criar "$DISCO"
elif [ "$MODO" = manual ]; then
  R="$R/manual"; mkdir -p "$R"; DISCO=/tmp/disco.raw; FORMATO=raw
  truncate -s 30G "$DISCO"; sgdisk -og "$DISCO" >/dev/null # tabela GPT vazia, como um disco já usado
else
  [ "$MODO" = bios ] && { R="$R/bios"; mkdir -p "$R"; }
  DISCO=/tmp/disco.qcow2; FORMATO=qcow2
  qemu-img create -q -f qcow2 "$DISCO" 30G
fi
cp /usr/share/OVMF/OVMF_VARS_4M.fd /tmp/ovmf-inst.fd
FIRMWARE=(-drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd -drive if=pflash,format=raw,file=/tmp/ovmf-inst.fd)
VIDEO=(-vga none -device virtio-gpu-pci,xres=1920,yres=1080)
# Sem UEFI (o QEMU usa o SeaBIOS) a placa tem de ser VGA, como em todo PC: sem nenhuma, o GRUB em modo
# gráfico fica parado e o instalado parecia não ligar (reproduzido em 26/12 com um GRUB mínimo).
if [[ $MODO == *bios ]]; then FIRMWARE=(); VIDEO=(-device virtio-vga,xres=1920,yres=1080); fi

ligar() { # nome do registro, com ou sem pendrive
  local cd=()
  [ "${2:-}" = iso ] && cd=(-drive "id=cd,file=$ISO,if=none,media=cdrom,readonly=on" -device "ide-cd,drive=cd,bootindex=1")
  local extra=()
  [ -z "${DISCO2:-}" ] || extra=(-drive "id=hd2,file=$DISCO2,format=raw,if=none" -device "virtio-blk-pci,drive=hd2")
  qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 -machine q35 \
    "${FIRMWARE[@]}" \
    -drive "id=hd,file=$DISCO,format=$FORMATO,if=none" -device "virtio-blk-pci,drive=hd,bootindex=2" "${extra[@]}" "${cd[@]}" \
    "${VIDEO[@]}" \
    -netdev user,id=net0 -device virtio-net-pci,netdev=net0 -object "filter-dump,id=f0,netdev=net0,file=$R/$1.pcap" \
    -device virtio-tablet-pci -display none \
    -chardev "socket,id=ser,path=$SERIAL,server=on,wait=off,logfile=$R/$1.log" -serial chardev:ser \
    -qmp "unix:$Q,server,nowait" -qmp "unix:$V,server,nowait" -monitor "unix:$M,server,nowait" -daemonize -pidfile "$M.pid"
  sleep 5
  local tablet
  tablet=$(echo "info mice" | socat - "UNIX-CONNECT:$M" | tr -d '\r' | sed -n 's/.*Mouse #\([0-9]*\):.*Tablet.*/\1/p' | head -1)
  [ -n "$tablet" ] && monitor "mouse_set $tablet" || true
}
monitor() { echo "$1" | socat - "UNIX-CONNECT:$M" >/dev/null; }
tecla() { monitor "sendkey $1 60"; sleep "${2:-2}"; }
digitar() { local i; for ((i = 0; i < ${#1}; i++)); do tecla "${1:i:1}" 0.3; done; }
usar() { python3 -I "$AQUI/entrada.py" "$Q" "$@"; sleep 2; }
foto() { monitor "screendump $R/$1.png -f png"; sleep 1; }
desligar() { kill "$(cat "$M.pid")" 2>/dev/null || true; sleep 3; }
# onde está uma palavra na tela (centro), lendo a captura como está e em negativo (letra clara em fundo escuro),
# e depois ampliada (letra pequena)
achar() { # captura, padrão
  local f z
  for z in 1 2; do
    for f in "-colorspace Gray" "-colorspace Gray -negate"; do
      # shellcheck disable=SC2086
      convert "$R/$1.png" $f -resize "${z}00%" /tmp/achar.png
      tesseract /tmp/achar.png - tsv 2>/dev/null | awk -F'\t' -v p="$2" -v z=$z '$12 ~ p {print int(($7 + $9 / 2) / z), int(($8 + $10 / 2) / z); exit}' | grep . && return 0
    done
  done
  return 0
}
clicar_em() { # captura, padrão, nome do que se procura
  local p
  foto "$1"; p=$(achar "$1" "$2")
  if [ -z "$p" ]; then instalou=nao; echo "ERRO não achei na tela: $3 (a tela diz: $(tesseract "$R/$1.png" - 2>/dev/null | tr '\n' ' ' | head -c 600))"; return 0; fi
  echo "clique em $p: $3"
  # shellcheck disable=SC2086
  usar clicar $p; sleep 2
}

# O instalador recusa senha de dicionário (libpwquality); só minúsculas e números, que o sendkey entende.
SENHA=kx7qv2mn9p
FRASE=frase9cx7 # da instalação com o disco criptografado (só letras e números: o GRUB usa o teclado americano)
# A-18/A-19: na instalação manual, um segundo disco com um Windows hibernado (o que a Inicialização
# Rápida deixa) e um volume com a assinatura do BitLocker. O instalador tem de esperar a confirmação.
if [ "$MODO" = manual ]; then
  DISCO2=/tmp/avisos.raw; truncate -s 800M "$DISCO2"
  sgdisk -n1:0:+600M -t1:0700 -n2:0:0 -t2:0700 "$DISCO2" >/dev/null
  { read -r i1 t1; read -r i2 _; } < <(partx -b -g -o START,SECTORS "$DISCO2")
  L=$(sudo losetup -f --show -o $((i1 * 512)) --sizelimit $((t1 * 512)) "$DISCO2")
  sudo mkfs.ntfs -Q -L Windows "$L" >/dev/null; mkdir -p /tmp/w; sudo mount -t ntfs-3g "$L" /tmp/w
  { printf HIBR; head -c 4092 /dev/zero; } | sudo tee /tmp/w/hiberfil.sys >/dev/null
  sudo umount /tmp/w; sudo losetup -d "$L"
  python3 -I -c 'import struct,sys; b=bytearray(2<<20); b[:11]=b"\xeb\x58\x90-FVE-FS-"; b[510:512]=b"\x55\xaa"
for o in (176,184,192): b[o:o+8]=struct.pack("<Q",1<<20)
b[1<<20:(1<<20)+12]=b"-FVE-FS-"+struct.pack("<HH",64,2); sys.stdout.buffer.write(b)' |
    dd of="$DISCO2" bs=512 seek="$i2" conv=notrunc status=none
  echo "--- disco de avisos: $(sudo blkid -p -o value -s TYPE -O $((i2 * 512)) "$DISCO2")"
fi
ligar instalacao iso
[ -n "$GRAVAR" ] && { G=/tmp/cx-video-inst; gravar_comecar "$V"; }
fator 5; legenda "Ligando o computador pela ISO do Cx OS (acelerado)"
sleep 100;                          foto 01-ao-vivo
fator 1; legenda "Cx OS ao vivo: nada no computador foi alterado"; sleep 4
# A janela do instalador abre maximizada: "Próximo" (e "Instalar") ficam no canto de baixo, à direita.
# A faixa da sessão ao vivo ocupa o topo, então as opções de disco começam mais abaixo.
proximo() { usar clicar 1777 1006; sleep "${1:-5}"; }
legenda "Instalar: primeiro, o relatório do computador"
usar clicar 1868 24; sleep 8;       foto 02-compatibilidade # "Instalar", na faixa do topo
if [ "$MODO" = manual ]; then
  tecla ret 20;                     foto 02-sem-confirmar
  if grep -aiq calamares "$R/instalacao.log"; then instalou=nao; echo "ERRO o instalador abriu sem a confirmação dos avisos do Windows"
  else echo "PASSOU avisos do Windows: o instalador esperou a confirmação"; fi
  tecla tab 1; tecla spc 3;         foto 02-confirmado
fi
tecla ret 40;                       foto 02-instalador
legenda "Instalador: boas-vindas, local e teclado"
proximo;                            foto 03-local
proximo;                            foto 04-teclado
proximo 15;                         foto 05-particao
legenda "Disco: apagar tudo (é o disco vazio de uma máquina virtual)"
# Uma partição nova no espaço livre: clicar na barra, "Criar" (Alt+A) e preencher pelo teclado.
# Ordem do Tab medida: tamanho, sistema de arquivos, criptografar, ponto de montagem.
# Na janela do instalador, ext4 tem a caixa "Criptografar" entre o sistema de arquivos e o ponto de montagem
# (dois Tab) e o FAT32 não (um Tab). Depois do ponto de montagem vem a lista de marcadores.
# O ponto de montagem é escolhido na lista (/, /boot, /boot/efi, ...): digitado, às vezes saía errado.
particao() { # tamanho em MiB (vazio = o resto), sistema de arquivos, posição do ponto de montagem na lista, Tabs, marcador
  local k
  usar clicar 1000 150; tecla alt-a 4
  if [ -n "$1" ]; then tecla ctrl-a 0.5; digitar "$1"; fi
  tecla tab 1; for k in $2; do tecla "$k" 0.05; done; sleep 1
  for k in $(seq "$4"); do tecla tab 0.5; done; for k in $(seq "$3"); do tecla down 0.5; done; sleep 1
  if [ -n "${5:-}" ]; then tecla tab 0.5; for k in $5; do tecla "$k" 0.05; done; sleep 1; tecla spc 0.5; fi
  foto "06-manual-$1$((RANDOM % 90 + 10))"; tecla ret 4
}
if [ "$MODO" = manual ]; then
  usar clicar 208 210; sleep 3 # "Particionamento manual"
  proximo 8;                          foto 06-manual
  particao 512 'f a t 3 2' 3 1 'b o o t'
  particao '' 'e x t 4' 1 2
  foto 06-manual-pronto
elif [[ $MODO == lado* ]]; then
  # Com um Windows no disco, "Instalar lado a lado" é a primeira opção; depois, a barra "Atual".
  usar clicar 208 156; sleep 8;      foto 06-lado
  usar clicar 1074 852; sleep 8;     foto 06-lado-particao
  clicar_em 06-cripto 'riptogra|^sistema$' "a caixa de criptografia"; foto 06-desmarcado
else
  usar clicar 208 156; sleep 3;      foto 06-apagar
  # N-12: a criptografia vem marcada. Só o modo "cifrado" a mantém; os outros desmarcam, como quem não quer.
  if [ "$MODO" = bios ]; then # uma vez o instalador fechou depois de um clique no desenho do disco: conferir
    usar clicar 316 874; sleep 5; foto 06-desenho
    if [ -n "$(achar 06-desenho 'Formatar|Particionamento')" ]; then echo "PASSOU $MODO: o instalador continua aberto depois de um clique no desenho do disco"
    else instalou=nao; echo "FALHOU $MODO: o instalador fechou depois de um clique no desenho do disco"; fi
  fi
  if [[ $MODO == *bios ]]; then caixa_y=784; else caixa_y=820; fi # a caixa: a tela de BIOS tem uma linha a mais embaixo
  if [ "$MODO" = cifrado ]; then # a frase, duas vezes
    # desmarcar e marcar de novo deixa o foco na caixa: o Tab seguinte vai para a senha
    usar clicar 208 $caixa_y; sleep 2; usar clicar 208 $caixa_y; sleep 2
    tecla tab 1; digitar "$FRASE"; tecla tab 1; digitar "$FRASE"; sleep 2; foto 06b-cifrado
  else
    usar clicar 208 $caixa_y; sleep 2; foto 06-desmarcado
    [ -z "$(achar 06-desmarcado '^Frase')" ] || { instalou=nao; echo "ERRO a caixa de criptografia continuou marcada"; }
  fi
fi
proximo 8;                          foto 07-usuarios
legenda "Nome e senha de quem vai usar"
digitar cx; tecla tab 1; tecla tab 1; tecla tab 1; digitar "$SENHA"; tecla tab 1; digitar "$SENHA"
sleep 3;                            foto 08-usuarios-preenchido
proximo 8;                          foto 09-resumo
legenda "Para apagar, é preciso digitar o nome do disco"
proximo 4;                          foto 10-confirmar
digitar vda; tecla ret 20;          foto 11-instalando
fator 12; legenda "Instalando (acelerado)"
CHAVE=
if [ "$MODO" = cifrado ]; then
  # No fim o instalador mostra a chave de recuperação e espera o "Anotei".
  for _ in $(seq 60); do sleep 12; foto 12-chave; [ -z "$(achar 12-chave 'Anotei')" ] || break; done
  CHAVE=$(convert "$R/12-chave.png" -colorspace Gray -resize 200% /tmp/chave.png && { tesseract /tmp/chave.png - -c tessedit_char_whitelist=abcdefghjkmnpqrstuvwxyz23456789- 2>/dev/null
    convert /tmp/chave.png -negate /tmp/chave2.png; tesseract /tmp/chave2.png - -c tessedit_char_whitelist=abcdefghjkmnpqrstuvwxyz23456789- 2>/dev/null; } | grep -oE '([a-z2-9]{4}-){5}[a-z2-9]{4}' | head -1 || true)
  [ -n "$CHAVE" ] && echo "PASSOU N-12: a chave de recuperação aparece antes de terminar" || { instalou=nao; echo "ERRO N-12: a chave de recuperação não apareceu"; }
  clicar_em 12-anotei 'Anotei' "a caixa Anotei"; clicar_em 12-continuar '^Continuar$' "o botão Continuar"
  sleep 40
else
  sleep 420
fi
foto 12-fim
desligar
DISCO2=
# Sem isto o job passa mesmo quando a instalação para no meio do assistente.
usado=$(du -k "$DISCO" | cut -f1)
[ "$usado" -gt 2000000 ] || { instalou=nao; echo "ERRO a instalação não gravou o sistema no disco ($usado KiB)"; }
if [ "$MODO" = manual ]; then
  tipos=$(partx -b -g -o START,SECTORS "$DISCO" | while read -r ini tam; do sudo blkid -p -o value -s TYPE -O $((ini * 512)) -S $((tam * 512)) "$DISCO"; done | tr '\n' ' ')
  if [ "$tipos" = "vfat ext4 " ]; then echo "OK   instalação manual: EFI e raiz em ext4"; else echo "ERRO partições da instalação manual: $tipos"; instalou=nao; fi
fi
if grep -aq "Installation failed" "$R/instalacao.log"; then instalou=nao; echo "ERRO o instalador parou com erro"; fi
# N-12: desmarcada, nada fica criptografado; no modo cifrado, a chave anotada abre o disco como a senha.
if [ "${instalou:-sim}" = sim ] && [ "$MODO" != manual ]; then
  sudo modprobe nbd max_part=8; sudo qemu-nbd -f "$FORMATO" -c /dev/nbd0 "$DISCO"; sleep 2
  r=$(sudo blkid -t TYPE=crypto_LUKS -o device /dev/nbd0p* | head -1 || true)
  if [ "$MODO" != cifrado ]; then
    if [ -z "$r" ]; then echo "PASSOU N-12: desmarcada, a instalação fica sem criptografia"; else instalou=nao; echo "ERRO N-12: instalou criptografado mesmo desmarcado"; fi
  elif [ -n "$r" ] && printf %s "$CHAVE" | sudo cryptsetup open --test-passphrase --key-file=- "$r"; then
    echo "PASSOU N-12: a chave de recuperação abre o disco"
  else instalou=nao; echo "ERRO N-12: a chave de recuperação não abre o disco (lida: ${CHAVE:-nada})"; fi
  sudo qemu-nbd -d /dev/nbd0 >/dev/null; sleep 2
fi
if [[ $MODO == lado* ]]; then bash "$AQUI/windows-falso.sh" conferir "$DISCO" || instalou=nao; fi

# A raiz do Cx OS instalado montada em /mnt (btrfs com subvolume @, ou ext4 na instalação manual).
montar_cx() {
  sudo modprobe nbd max_part=8; sudo qemu-nbd -f "$FORMATO" -c /dev/nbd0 "$DISCO"; sleep 2
  local r
  r=$(sudo blkid -t TYPE=crypto_LUKS -o device /dev/nbd0p* | head -1 || true)
  if [ -n "$r" ]; then printf %s "$FRASE" | sudo cryptsetup open --key-file=- "$r" cxcifrado; sudo mount -o subvol=@ /dev/mapper/cxcifrado /mnt; return; fi
  r=$(sudo blkid -t TYPE=btrfs -o device /dev/nbd0p* | head -1 || true)
  if [ -n "$r" ]; then sudo mount -o subvol=@ "$r" /mnt
  else sudo mount "$(sudo blkid -t TYPE=ext4 -o device /dev/nbd0p* | head -1)" /mnt; fi
}
soltar_cx() { sudo umount /mnt; [ ! -e /dev/mapper/cxcifrado ] || sudo cryptsetup close cxcifrado; sudo qemu-nbd -d /dev/nbd0; sleep 2; }
# Só neste disco de teste: um login na porta serial, para provar que o sistema instalado liga.
com_serial() {
  if [ "$MODO" = extras ]; then # o "dedo" do leitor virtual (protocolo dos testes do libfprint)
    printf '%s\n' 'import socket, sys, time' 'for _ in range(100):' \
      '    s = socket.socket(socket.AF_UNIX)' '    try: s.connect("/run/cxfp/s"); break' '    except OSError: time.sleep(0.2)' \
      's.sendall(sys.argv[1].encode()); s.close(); time.sleep(0.6)' | sudo tee /mnt/usr/local/bin/cx-dedo >/dev/null
    sudo mkdir -p /mnt/etc/systemd/system/fprintd.service.d
    printf '%s\n' '[Service]' 'Environment=FP_VIRTUAL_DEVICE_STORAGE=/run/cxfp/s' 'RuntimeDirectory=cxfp' 'UMask=0000' \
      'ExecStart=' 'ExecStart=/usr/lib/fprintd -t' | sudo tee /mnt/etc/systemd/system/fprintd.service.d/teste.conf >/dev/null
    # A porta serial não é uma sessão local para o polkit: só neste disco ela pode usar o leitor. A sessão
    # gráfica, onde a tela de bloqueio e os Ajustes rodam, segue a regra de fábrica.
    printf '%s\n' 'polkit.addRule(function (a, s) {' \
      '  if (a.id.indexOf("net.reactivated.fprint.") == 0 && s.user == "cx" && s.local == false) return polkit.Result.YES;' '});' |
      sudo tee /mnt/etc/polkit-1/rules.d/49-cx-teste-digital.rules >/dev/null
    # Seção 12: o relatório de um computador com 2 GB (o resto é desta VM) e um instalador de mentira.
    printf '%s\n' '#!/bin/sh' '[ -e /tmp/cx-nivel4 ] || exec /usr/bin/cxos-compatibilidade' \
      'd=$(mktemp -d); mkdir "$d/proc"; ln -s /sys "$d/sys"; ln -s /usr "$d/usr"; ln -s /proc/asound /proc/cpuinfo "$d/proc/"' \
      'echo "MemTotal: 2000000 kB" >"$d/proc/meminfo"; CXOS_RAIZ=$d exec /usr/bin/cxos-compatibilidade' |
      sudo tee /mnt/usr/local/bin/cxos-compatibilidade >/dev/null
    printf '%s\n' '#!/bin/sh' 'echo "$*" >/tmp/cxos-instalar.chamado' | sudo tee /mnt/usr/local/bin/cxos-instalar >/dev/null
    sudo chmod 755 /mnt/usr/local/bin/cxos-compatibilidade /mnt/usr/local/bin/cxos-instalar
  fi
  if [ "$MODO" = extras ] || [ "$MODO" = opcoes ] || [ "$MODO" = gelo ]; then sudo install -m755 "$AQUI/log-shell.sh" /mnt/usr/local/bin/cx-log-shell; fi
  if [ "$MODO" = opcoes ] || [ "$MODO" = gelo ]; then sudo install -m755 "$AQUI/opcoes-dentro.sh" /mnt/usr/local/bin/cx-opcoes; fi
  sudo mkdir -p /mnt/etc/systemd/system/getty.target.wants
  sudo ln -sf /usr/lib/systemd/system/serial-getty@.service /mnt/etc/systemd/system/getty.target.wants/serial-getty@ttyS0.service
}
# Não ligou: o que há no disco, e o arranque de novo com o GRUB e o núcleo falando na porta serial.
por_que_nao_ligou() {
  set +e
  desligar
  sudo dd if="$DISCO" bs=512 count=2048 status=none 2>/dev/null | strings | grep -m3 -i grub || echo "(sem GRUB nos primeiros setores)"
  montar_cx
  sudo fdisk -l /dev/nbd0
  grep -v '^#' /mnt/etc/fstab
  sudo grep -E '^\s*(linux|initrd|search|insmod)' /mnt/boot/grub/grub.cfg | head -12
  sudo ls -l /mnt/boot /mnt/boot/grub/i386-pc 2>/dev/null | head -20
  sudo ls /mnt/var/log/journal 2>/dev/null | head -3
  sudo journalctl -D /mnt/var/log/journal -b 0 --no-pager 2>/dev/null | tail -25
  sudo sed -i '1i serial --unit=0 --speed=115200\nterminal_input serial\nterminal_output serial' /mnt/boot/grub/grub.cfg
  sudo sed -i -E '/^\s*linux\s/ s/$/ console=tty0 console=ttyS0,115200/' /mnt/boot/grub/grub.cfg
  soltar_cx
  ligar diagnostico; sleep 90; foto 29-diagnostico; desligar
  echo "--- porta serial do arranque que falhou"
  sed -e 's/\x1b\[[0-9;?]*[a-zA-Z]//g' "$R/diagnostico.log" | tr -d '\r' | grep -v '^$' | tail -80
  set -e
}

# A-17/D-04: quebrar o arranque de propósito (como depois de uma atualização do Windows) e reparar pela
# sessão ao vivo. Passa se o sistema instalado voltar a ligar e o Windows continuar no disco e no menu.
if [[ $MODO == lado* ]] && [ "${instalou:-sim}" = sim ]; then
  montar_cx; com_serial
  sudo rm -f /mnt/boot/grub/grub.cfg
  if [ "$MODO" = lado ]; then
    sudo mount /dev/nbd0p1 /mnt/boot/efi; sudo rm -rf /mnt/boot/efi/EFI/cxos /mnt/boot/efi/EFI/BOOT; sudo umount /mnt/boot/efi
    soltar_cx
    cp /usr/share/OVMF/OVMF_VARS_4M.fd /tmp/ovmf-inst.fd # e a entrada do Cx OS some da placa-mãe
  else
    soltar_cx
    sudo dd if=/dev/zero of="$DISCO" bs=446 count=1 conv=notrunc status=none # o código de arranque do disco
  fi
  ligar quebrado; sleep 40; foto 30-arranque-quebrado; desligar
  ligar reparo iso; sleep 100
  usar clicar 1740 24; sleep 10;       foto 31-reparar
  tecla tab 1; tecla spc 90;           foto 32-reparado
  desligar
  ligar reparado; sleep 75;            foto 33-ligou-depois
  if python3 -I "$AQUI/serial.py" "$SERIAL" "$SENHA" 'findmnt -no FSTYPE / | grep -x btrfs'; then
    echo "REPARO: passou (o sistema voltou a ligar)"; else instalou=nao; echo "ERRO no reparo de inicialização"; fi
  desligar
  bash "$AQUI/windows-falso.sh" conferir "$DISCO" || instalou=nao
fi

# D-03: "Reiniciar no Windows" vai direto ao gerenciador de boot do Windows (aqui, um falso que se anuncia).
if [ "$MODO" = lado ] && [ "${instalou:-sim}" = sim ] && [ -f "$WINEFI" ]; then
  s_() { python3 -I "$AQUI/serial.py" "$SERIAL" "$SENHA" "$@"; }
  ligar windows; sleep 75
  # A placa-mãe da VM não tem a entrada do Windows: cria, sem mudar a ordem (o Cx OS continua o primeiro).
  s_ "s efibootmgr -q -C -d /dev/vda -p 1 -L 'Windows Boot Manager' -l '\\EFI\\Microsoft\\Boot\\bootmgfw.efi'" \
    '/usr/lib/cxos/windows' 'timedatectl show -p LocalRTC | grep -x LocalRTC=yes && echo "PASSOU M-21: relógio em hora local ao lado do Windows" || echo "ERRO M-21: relógio não está em hora local"' \
    's /usr/lib/cxos/importar-windows' 'grep -x "documento importante" ~/Windows/ana/Documents/importante.txt && echo "PASSOU D-06: arquivos do Windows copiados" || echo "ERRO D-06"' \
    'nmcli -g NAME connection show | grep -x RedeDoWindows && echo "PASSOU D-06: rede Wi-Fi exportada no Windows chegou" || echo "ERRO D-06 Wi-Fi"' \
    'grep -q cxos-exemplo.invalid ~/Windows/ana/favoritos-do-navegador.html && echo "PASSOU D-07: favoritos do Windows convertidos" || echo "ERRO D-07"' \
    's systemctl reboot' || true
  sleep 75; digitar "$SENHA"; tecla ret 30
  tecla meta_l-x 5;                   foto 34-menu-com-windows
  tecla esc 2
  s_ 's /usr/lib/cxos/windows reiniciar # reboot' || true
  sleep 60;                           foto 35-reiniciou-no-windows
  if grep -aq WINDOWS-DE-TESTE "$R/windows.log"; then echo "PASSOU D-03: reiniciou direto no Windows"
  else instalou=nao; echo "ERRO D-03: não chegou ao Windows"; fi
  desligar
fi

[[ $MODO == lado* ]] || { montar_cx; com_serial; soltar_cx; }
[ "$MODO" != vazio ] || DISCO2="$D/resultado/proxima.img" # a próxima versão e a atualização quebrada
ligar instalado
fator 5; legenda "Ligando pelo disco, já instalado (acelerado)"
# Com o disco criptografado a frase é pedida pelo menu de inicialização e de novo pelo sistema.
if [ "$MODO" = cifrado ]; then sleep 15; foto 12a-frase-no-menu; digitar "$FRASE"; tecla ret 40; foto 12b-frase-no-sistema; digitar "$FRASE"; tecla ret 5; fi
sleep 75;                           foto 13-entrada
fator 1; legenda "Tela de entrada: senha"
digitar "$SENHA"; tecla ret 30;     foto 14-area
legenda "Sistema instalado"; sleep 4
usar clicar 673 1054; sleep 2;       foto 15-menu
sleep 3
# O sistema instalado tem de ligar de verdade: antes, os modos sem UEFI passavam só pelo disco gravado.
if [ "${instalou:-sim}" = sim ]; then
  if python3 -I "$AQUI/serial.py" "$SERIAL" "$SENHA" 'for i in $(seq 90); do pgrep -f "[e]ntrada.qml|[c]x.qml" >/dev/null && break; sleep 2; done; pgrep -f "[e]ntrada.qml|[c]x.qml" >/dev/null'; then
    echo "LIGOU: o sistema instalado ligou e mostrou a interface"
  else instalou=nao; echo "ERRO o sistema instalado não ligou"; por_que_nao_ligou; fi
fi
if [ "$MODO" = cifrado ]; then
  if python3 -I "$AQUI/serial.py" "$SERIAL" "$SENHA" 'findmnt -no SOURCE / | grep /dev/mapper/'; then
    echo "PASSOU instalação criptografada: pediu a frase, ligou e entrou"
  else instalou=nao; echo "ERRO na instalação criptografada"; fi
fi
# Modos que conversam com o sistema instalado pela porta serial.
entrar() { python3 -I "$AQUI/serial.py" "$SERIAL" "$SENHA" "$@"; }
rodar() { entrar "$@" || true; }
o() { rodar "cx-opcoes $*"; }
passou() { echo "PASSOU $MODO: $1"; }
falhou() { instalou=nao; echo "FALHOU $MODO: $1"; }
# nome, texto, padrão (grep -E); com "nao" no fim, o padrão não pode aparecer
tem() {
  if grep -qE -- "$3" <<<"$2"; then [ "${4:-}" != nao ] && passou "$1" || falhou "$1"
  else [ "${4:-}" = nao ] && passou "$1" || falhou "$1"; fi
}
recorte() { convert "$R/$1.png" -crop "$2" +repage "$3"; }
# pontos diferentes entre duas capturas numa região (LxA+X+Y)
pontos() {
  recorte "$1" "$3" /tmp/a.png; recorte "$2" "$3" /tmp/b.png
  compare -metric AE -fuzz "${4:-8%}" /tmp/a.png /tmp/b.png null: 2>&1 | awk '{printf "%d", $1}' || true
}
# nome, captura, captura, região[, mínimo de pontos, tolerância de cor]
mudou() { local n; n=$(pontos "$2" "$3" "$4" "${6:-}"); if [ "$n" -gt "${5:-150}" ]; then passou "$1 ($n pontos)"; else falhou "$1: só $n pontos mudaram"; fi; }
igual() { local n; n=$(pontos "$2" "$3" "$4" "${5:-}"); if [ "$n" -le 150 ]; then passou "$1 ($n pontos)"; else falhou "$1: $n pontos mudaram"; fi; }
# o relógio da barra (hora e data pequenas) só é lido bem ampliado; o segundo argumento é a altura na tela
ler_relogio() { recorte "$1" "200x60+1720+${2:-1020}" /tmp/c.png; convert /tmp/c.png -colorspace Gray -resize 500% /tmp/ocr.png; tesseract --psm 6 /tmp/ocr.png - 2>/dev/null || true; }
ler_tela() { recorte "$1" "$2" /tmp/c.png; convert /tmp/c.png -colorspace Gray -resize 200% /tmp/ocr.png; tesseract /tmp/ocr.png - 2>/dev/null || true; }
if [ "$MODO" = extras ] && [ "${instalou:-sim}" = sim ]; then . "$AQUI/extras.sh"; fi
if [ "$MODO" = opcoes ] && [ "${instalou:-sim}" = sim ]; then . "$AQUI/opcoes.sh"; fi
if [ "$MODO" = gelo ] && [ "${instalou:-sim}" = sim ]; then . "$AQUI/gelo.sh"; fi
# M-01: linha de base do tempo para ligar, no sistema instalado.
[ "$MODO" != vazio ] || [ "${instalou:-sim}" != sim ] || python3 -I "$AQUI/serial.py" "$SERIAL" "$SENHA" \
  's sleep 30' 'systemd-analyze' 'systemd-analyze blame --no-pager | head -20' 'systemd-analyze critical-chain --no-pager' \
  'ls -l /boot | grep -E "vmlinuz|initramfs"' 'systemctl list-unit-files --state=enabled --no-pager --plain | cut -d" " -f1' || true

# A-22: uma atualização quebrada de propósito (o snap-pac copia o sistema antes dela), o arranque normal
# falha, liga-se pela cópia pelo menu de inicialização, volta-se para ela e tudo tem de funcionar.
serial() { python3 -I "$AQUI/serial.py" "$SERIAL" "$SENHA" "$@"; }
parar_no_menu() { local i; for i in $(seq 25); do monitor "sendkey down"; sleep 1; done; }
# Só digitar a senha com a tela de entrada no ar: depois de uma atualização o arranque pode demorar mais
# que uma espera fixa (numa rodada a senha foi digitada antes dela e a conferência falhou).
esperar_entrada() { sleep 30; serial 'until pgrep -f "[e]ntrada.qml" >/dev/null; do sleep 2; done' || true; sleep 10; }
if [ "$MODO" = vazio ] && [ "${instalou:-sim}" = sim ]; then
  legenda "Teste da volta: uma atualização que quebra o sistema (há uma cópia de antes)"; fator 4
  if serial 'findmnt -no OPTIONS /usr | grep -qw ro' '! s touch /usr/cx-escrita' '! s sh -c "echo x >>/usr/bin/ls"'; then
    echo "PASSOU N-11: escrever em /usr é recusado, até para o administrador"; else instalou=nao; echo "ERRO N-11: /usr aceitou escrita"; fi
  # N-14: um arquivo do sistema corrompido sem mudar tamanho nem data é achado; o sistema inteiro, antes, não.
  l=/usr/share/licenses/cxos-desktop/LICENSE
  if serial 's /usr/lib/cxos/verificar' 's mount -o remount,bind,rw /usr' "s sh -c 'cp -p $l /root/licenca && printf X | dd of=$l bs=1 conv=notrunc status=none && touch -r /root/licenca $l'" \
    's /usr/lib/cxos/verificar >/tmp/v; test $? = 1 && cat /tmp/v && grep -q cxos-desktop /tmp/v' "s cp -p /root/licenca $l" 's mount -o remount,bind,ro /usr'; then
    echo "PASSOU N-14: arquivo corrompido é achado e o sistema inteiro não acusa nada"; else instalou=nao; echo "ERRO N-14"; fi
  serial 'findmnt -no FSTYPE,SOURCE /' 'snapper -c root list' 's mount -o ro /dev/vdb /mnt' \
    's pacman -U --noconfirm /mnt/cx-quebra-*.pkg.tar.zst' 's stat -c %s /boot/initramfs-linux.img' \
    'snapper -c root list' 'sleep 40; s grep -c "@snapshots" /boot/grub/grub-btrfs.cfg' \
    '! s grep -q "EFI BootNext" /boot/grub/grub.cfg && echo "PASSOU X-14: menu de inicialização sem as entradas da placa-mãe" || echo "ERRO X-14"' \
    's grep -m2 "submenu " /boot/grub/grub.cfg' 's systemctl reboot' || instalou=nao
  sleep 45;                           foto 15-arranque-quebrado
  monitor system_reset
  fator 2; legenda "Menu de inicialização: ligar pela cópia de antes"
  parar_no_menu;                      foto 16-menu-de-inicio
  tecla end 2; tecla ret 4;           foto 17-copias
  tecla down 1; tecla down 1; tecla ret 3; foto 18-copia # a mais antiga: de antes de remover
  tecla down 1; tecla ret 80;         foto 19-ligado-pela-copia
  fator 4; legenda "Ligado pela cópia: voltar o sistema para ela"
  # shellcheck disable=SC2016 # o $(...) roda dentro da VM
  serial 'findmnt -no FSTYPE / | grep -x overlay' '! pacman -Q cx-quebra' 'cat /proc/cmdline' \
    's /usr/lib/cxos/restaurar $(grep -o "@snapshots/[0-9]*" /proc/cmdline | cut -d/ -f2)' \
    's systemctl reboot' || instalou=nao
  esperar_entrada;                    foto 20-entrada-depois-de-voltar
  digitar "$SENHA"; tecla ret 30;     foto 21-area-depois-de-voltar
  serial 'findmnt -no FSTYPE / | grep -x btrfs' '! pacman -Q cx-quebra' 's test -s /boot/initramfs-linux.img' \
    'pgrep -f "[c]x.qml" >/dev/null' 's btrfs subvolume list /' || instalou=nao
  [ "${instalou:-sim}" = sim ] && echo "VOLTA DO SISTEMA: passou" || echo "ERRO na volta do sistema"
  fator 1; if [ "${instalou:-sim}" = sim ]; then legenda "✓ O sistema voltou a funcionar"; else legenda "✗ NÃO passou: a volta do sistema"; fi; sleep 6
  [ -n "$GRAVAR" ] && { gravar_parar "$R/cx-os-instalacao.mp4"; GRAVAR=; }
  # Serviços que sobem sozinhos, portas abertas e a auditoria de segurança (Lynis, instalado só neste teste).
  serial 's systemctl --failed --no-pager' 'systemctl list-units --type=service --state=running --no-pager --plain | cut -d" " -f1' \
    's ss -tulnp | cut -c1-90' 's pacman -Sy --noconfirm --needed lynis >/dev/null' \
    's lynis audit system --quick --no-colors | grep -E "Hardening index|Warning|^  - " | head -60' \
    's grep -E "^(warning|suggestion)" /var/log/lynis-report.dat | cut -c1-200' || true
  # Atualizar como o botão dos Ajustes (o Cx OS vem do repositório publicado, o resto da base), regravar o
  # kernel e ligar de novo: o GRUB precisa ler o arquivo que a atualização grava e a barra de título carregar.
  # O pacote publicado pode ser mais antigo e não ter o porteiro do /usr: aí o teste abre o /usr à mão.
  # N-16: um openssl "velho" no banco de pacotes: a correção é marcada como de segurança e registrada.
  # shellcheck disable=SC2016 # o $(...) roda dentro da VM
  serial "s sh -c 'cd /var/lib/pacman/local && d=openssl-\$(pacman -Q openssl | cut -d\" \" -f2) && sed -i \"/%VERSION%/{n;s/.*/1.0-1/}\" \$d/desc && mv \$d openssl-1.0-1'" \
    '/usr/lib/cxos/procurar | grep -x "SEGURANCA openssl"' || { instalou=nao; echo "ERRO N-16: não marcou a correção de segurança"; }
  serial 'pacman -Q cxos-desktop' 's pacman -Syu --noconfirm' 'pacman -Q cxos-desktop | grep "\.r[0-9]"' \
    'grep " openssl " /var/log/cxos-seguranca.log && echo "PASSOU N-16: correção de segurança marcada, aplicada e registrada"' \
    'findmnt -no OPTIONS /usr | grep -qw ro && echo "PASSOU N-11: atualizou e /usr voltou a somente leitura"' \
    'test -x /usr/local/bin/pacman || s mount -o remount,bind,rw /usr' \
    's pacman -S --noconfirm linux cups' 's systemctl reboot' || { instalou=nao; echo "ERRO a atualização falhou"; }
  esperar_entrada; digitar "$SENHA"; tecla ret 30; foto 22-area-depois-de-atualizar
  # shellcheck disable=SC2016 # o $(id -u) roda dentro da VM
  # N-15: depois de atualizar, a partida é uma partida comum (nada é aplicado durante ela).
  if serial 'uname -r' 'findmnt -no FSTYPE / | grep -x btrfs' 'systemd-analyze' \
    'XDG_RUNTIME_DIR=/run/user/$(id -u) hyprctl -i 0 plugin list | grep -i hyprbars'; then
    echo "ATUALIZADO: ligou com a barra de título"; else instalou=nao; echo "ERRO depois de atualizar"; fi
  # A-14: a impressão continua ligada depois de atualizar o CUPS e reiniciar.
  if serial 'systemctl is-enabled cups.socket && LC_ALL=C lpstat -r | grep -q "is running"'; then
    echo "PASSOU A-14: impressão ligada depois de atualizar e reiniciar"; else instalou=nao; echo "ERRO A-14 depois de atualizar"; fi
  # A-23: troca o kernel pela versão anterior do arquivo do Arch; o menu tem de ligar o que estava antes.
  # shellcheck disable=SC2016 # expandido dentro da VM
  serial 'uname -r >~/kernel-antes' \
    'v=$(curl -s https://archive.archlinux.org/packages/l/linux/ | grep -o "linux-[0-9][^\"<>]*-x86_64\.pkg\.tar\.zst" | sort -uV | grep -B1 -x "linux-$(pacman -Q linux | cut -d" " -f2)-x86_64.pkg.tar.zst" | head -1); echo "A-23 kernel mais antigo: $v"; s pacman -U --noconfirm https://archive.archlinux.org/packages/l/linux/$v' \
    'pacman -Q linux; s ls /boot/cxos-anterior; s grep -c cxos-anterior /boot/grub/grub.cfg' 's systemctl reboot' || instalou=nao
  sleep 20; monitor system_reset; parar_no_menu; foto 22a-menu-com-kernel-anterior; tecla k 1
  esperar_entrada; digitar "$SENHA"; tecla ret 30; foto 22b-kernel-anterior
  # shellcheck disable=SC2016 # expandido dentro da VM
  if serial 'uname -r; pacman -Q linux' 'grep -q cxos-anterior /proc/cmdline' 'test "$(uname -r)" = "$(cat ~/kernel-antes)"' \
    '! pacman -Q linux | grep -q " $(uname -r | sed s/-arch/.arch/)\$"'; then
    echo "PASSOU A-23: ligou pelo kernel anterior"; else instalou=nao; echo "ERRO A-23: kernel anterior"; fi
  # A-20: a próxima versão do Cx OS por cima de uma linha da pessoa no hyprland.lua.
  # shellcheck disable=SC2088 # o ~ é da VM
  serial 'echo "-- minha-linha-de-teste" >> ~/.config/hypr/hyprland.lua' 's mount -o ro /dev/vdb /mnt' \
    's pacman -U --noconfirm /mnt/cxos-desktop-*.pkg.tar.zst' 's systemctl reboot' || instalou=nao
  esperar_entrada; digitar "$SENHA"; tecla ret 30; foto 23-area-na-proxima-versao
  # shellcheck disable=SC2016,SC2088 # expandidos dentro da VM
  if serial 'sleep 10; grep -x -- "-- minha-linha-de-teste" ~/.config/hypr/hyprland.lua' 'cat ~/.local/state/cxos/migracao.txt' \
    'grep -q "sem erros" ~/.local/state/cxos/migracao.txt' \
    'XDG_RUNTIME_DIR=/run/user/$(id -u) hyprctl -i 0 plugin list | grep -i hyprbars'; then
    echo "PASSOU A-20: próxima versão sem perder a configuração, com relatório"
  else instalou=nao; echo "ERRO A-20 na próxima versão"; fi
  # M-26: restaurar de fábrica volta o sistema e deixa os arquivos da pessoa.
  # shellcheck disable=SC2016 # expandidos dentro da VM
  serial 'echo meu > ~/arquivo-da-pessoa' \
    's /usr/lib/cxos/restaurar $(snapper --csvout -c root list --columns number,description | awk -F, "/de f/ {print \$1; exit}")' \
    'd=$(findmnt -no SOURCE /.snapshots | cut -d"[" -f1); s mount -o subvol=@ $d /mnt && s mkdir -p /mnt/etc/systemd/system/getty.target.wants && s ln -sf /usr/lib/systemd/system/serial-getty@.service /mnt/etc/systemd/system/getty.target.wants/serial-getty@ttyS0.service && s umount /mnt' \
    's systemctl reboot' || instalou=nao # o estado de fábrica é de antes do login serial deste teste: religa só ele
  esperar_entrada; digitar "$SENHA"; tecla ret 30; foto 24-area-de-fabrica
  # shellcheck disable=SC2088 # o ~ é da VM
  if serial 'grep -x meu ~/arquivo-da-pessoa' 'pacman -Q cxos-desktop | grep -- "-1$"'; then
    echo "PASSOU M-26: restaurar de fábrica"; else instalou=nao; echo "ERRO M-26 ao restaurar de fábrica"; fi
  # M-22: a busca de arquivos do menu (o mesmo find) numa pasta com 100 mil arquivos, sem e com cache.
  # E a conferência de conexão que o NetworkManager faz (vai para o documento de privacidade).
  # shellcheck disable=SC2016 # expandidos dentro da VM
  serial 'f=$(cxos-relatorio); head -40 "$f"; grep -c "$(id -un)@\|$HOME" "$f" | grep -qx 0 && echo "PASSOU M-17: relatório sem nome nem pasta da pessoa" || echo "ERRO M-17"' \
    'NetworkManager --print-config 2>/dev/null | grep -A3 "^\[connectivity" || echo "sem conferência de conexão"' \
    'mkdir -p ~/m22 && cd ~/m22 && for d in $(seq 1000); do mkdir -p p$((d % 10))/d$d && (cd p$((d % 10))/d$d && touch $(seq -f "arquivo%g.txt" 100)); done; cd; find m22 -type f | wc -l' \
    'sync; s sh -c "echo 3 >/proc/sys/vm/drop_caches"; TIMEFORMAT="M-22 sem cache: %Rs"; time find ~ -mindepth 1 -maxdepth 4 -name ".*" -prune -o -iname "*relatorio*" -print | wc -l' \
    'TIMEFORMAT="M-22 com cache: %Rs"; time find ~ -mindepth 1 -maxdepth 4 -name ".*" -prune -o -iname "*relatorio*" -print | wc -l' 'rm -rf ~/m22' || true
  # M-04: ligar a hibernação (a VM não tem bateria: CXOS_BATERIA), hibernar e voltar com a mesma sessão.
  serial 's env CXOS_BATERIA=1 /usr/lib/cxos/hibernar ligar' 'CXOS_BATERIA=1 /usr/lib/cxos/hibernar estado' 'swapon --show' 'grep -E "^(CriticalPowerAction|PercentageAction)" /etc/UPower/UPower.conf' 's systemctl reboot' || { instalou=nao; echo "ERRO M-04 ao ligar"; }
  esperar_entrada; digitar "$SENHA"; tecla ret 30
  # shellcheck disable=SC2016 # expandidos dentro da VM
  serial 'grep -o "resume[^ ]*" /proc/cmdline' 'cat /proc/sys/kernel/random/boot_id >~/antes; (setsid sleep 4321 >/dev/null 2>&1 &)' 's systemctl hibernate # reboot' || instalou=nao
  for _ in $(seq 90); do kill -0 "$(cat "$M.pid")" 2>/dev/null || break; sleep 2; done
  if kill -0 "$(cat "$M.pid")" 2>/dev/null; then echo "ERRO M-04: não desligou ao hibernar"; instalou=nao; desligar; fi
  ligar hibernado; sleep 60; foto 25-voltou-da-hibernacao
  # shellcheck disable=SC2016 # expandidos dentro da VM
  if serial 'test "$(cat /proc/sys/kernel/random/boot_id)" = "$(cat ~/antes)"' 'pgrep -f "sleep 432[1]"'; then
    echo "PASSOU M-04: voltou da hibernação com a mesma sessão"; else instalou=nao; echo "ERRO M-04: não voltou a sessão"; fi
fi
# D-08 (por último: apaga o Cx OS do disco). Só em UEFI, ao lado do Windows falso que anuncia o próprio arranque.
if [ "$MODO" = lado ] && [ "${instalou:-sim}" = sim ] && [ -f "$WINEFI" ]; then
  desligar
  # D-08: tirar o Cx OS pela sessão ao vivo; o computador tem de ligar direto no Windows.
  ligar remover iso; sleep 100
  usar clicar 1740 24; sleep 10;     foto 36-remover
  tecla tab 1; tecla tab 1; digitar vda; tecla tab 1; tecla spc 30; foto 37-removido
  desligar
  REMOVIDO=1 bash "$AQUI/windows-falso.sh" conferir "$DISCO" || instalou=nao
  ligar so-windows; sleep 60;        foto 38-so-windows
  if grep -aq WINDOWS-DE-TESTE "$R/so-windows.log"; then echo "PASSOU D-08: Cx OS removido, o Windows liga"
  else instalou=nao; echo "ERRO D-08: o Windows não ligou depois de remover"; fi
  desligar
fi
# Se a instalação falhou antes do teste da volta, o vídeo sai mesmo assim, mostrando a falha.
if [ -n "${GRAVAR:-}" ]; then legenda "✗ NÃO passou: a instalação"; sleep 6; gravar_parar "$R/cx-os-instalacao.mp4"; fi
desligar
[ "$MODO" = vazio ] && python3 -I "$AQUI/rede.py" "$R"/instalacao.pcap "$R"/instalado.pcap

if [[ $MODO == lado* ]]; then # por que a opção lado a lado apareceu ou não
  grep -aiE "resiz|insufficient|available|sectorsUsed|osprober|os-prober|ntfs|mounted|replace action" "$R/instalacao.log" | head -150 || true
fi
[ "${instalou:-sim}" = sim ]
