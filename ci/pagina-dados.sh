#!/usr/bin/env bash
# Só no ramo de fotos: arquivos de exemplo e as cenas que as fotos da página usam. Nada vai para a ISO.
set -euo pipefail
R=${1:?raiz}
H="$R/home/cx"
pacman -S --noconfirm --needed imagemagick libwebp >/dev/null
mkdir -p "$H/Documentos" "$H/Imagens" "$H/Downloads" "$H/.config/cxos/usuario"

printf '%s\n' 'Plano da semana' '' 'Segunda: revisar as anotações de História' 'Terça: terminar o trabalho e pedir para alguém ler' \
  'Quarta: separar as fotos da viagem' 'Quinta: prova às 10h' 'Sexta: cópia dos arquivos no pendrive' >"$H/Documentos/Plano da semana.txt"
printf 'Enviar o trabalho de História\nEstudar para quinta\nComprar um pendrive\n' >"$H/.config/cxos/usuario/notas.txt"

cat >/tmp/Revolucao-Industrial.html <<'HTML'
<!DOCTYPE html><html lang="pt-BR"><head><meta charset="utf-8"><title>Revolução Industrial</title></head><body>
<h1>A Revolução Industrial</h1>
<p>A Revolução Industrial começou na Grã-Bretanha na segunda metade do século XVIII e mudou a forma de produzir, de trabalhar e de morar.</p>
<h2>O que mudou</h2>
<p>A produção saiu das oficinas e das casas e foi para as fábricas. Máquinas movidas a vapor passaram a fazer em horas o que antes levava dias.</p>
<ul><li>Fiação e tecelagem mecânicas</li><li>Ferro e carvão em grande escala</li><li>Ferrovias ligando cidades e portos</li></ul>
<h2>Quem sentiu primeiro</h2>
<p>As cidades cresceram depressa. Jornadas longas, salários baixos e trabalho infantil eram comuns, e foi daí que surgiram as primeiras organizações de trabalhadores.</p>
<table border="1" width="100%"><tr><th>Invenção</th><th>Época</th></tr><tr><td>Máquina de fiar Jenny</td><td>década de 1760</td></tr><tr><td>Máquina a vapor de Watt</td><td>patente de 1769</td></tr><tr><td>Locomotiva de Stephenson</td><td>década de 1820</td></tr></table>
</body></html>
HTML
cp /tmp/Revolucao-Industrial.html "$R/root/" # o arch-chroot monta um /tmp próprio
arch-chroot "$R" env HOME=/tmp soffice --headless "--infilter=HTML (StarWriter)" --convert-to odt:writer8 --outdir /home/cx/Documentos /root/Revolucao-Industrial.html
test -s "$H/Documentos/Revolucao-Industrial.odt"
mv "$H/Documentos/Revolucao-Industrial.odt" "$H/Documentos/Trabalho de História.odt"

# Só arte do próprio Cx OS (os papéis de parede), para as miniaturas.
for n in amanhecer dunas horizonte orbita pontos; do
  magick "/repo/shell/assets/$n.webp" -resize 1600x "$H/Imagens/${n^}.jpg"
done
printf 'MZ\x90\x00' >"$H/Downloads/Instalador.exe"; head -c 2000000 /dev/zero >>"$H/Downloads/Instalador.exe"

echo cxos >"$R/etc/hostname"
cat >"$R/usr/local/bin/cx-cena" <<'SH'
#!/bin/sh
exec >/dev/ttyS0 2>&1
echo "CENA $1"
s=/etc/xdg/quickshell/cxos
ipc() { /usr/lib/cxos/ipc "$@"; }
mudar() { cxos api mudar "$1" "$2" || echo "CENA-RECUSOU $1"; }
abrir() { setsid -f "$@" >/dev/null 2>&1; }
case $1 in
  arquivos) abrir nautilus /home/cx ;;
  texto) abrir gnome-text-editor "/home/cx/Documentos/Plano da semana.txt" ;;
  writer) abrir libreoffice "/home/cx/Documentos/Trabalho de História.odt" ;;
  fechar) pkill -f soffice; pkill -f nautilus; pkill -f gnome-text-editor; pkill -f gnome-calculator ;;
  avisos) notify-send -a 'Lembrete' 'Prova de História' 'Quinta, às 10h.' ;;
  editor) ipc modelos editar cores ;;
  claro) mudar tema claro; mudar papel $s/assets/amanhecer.webp; mudar mostrarNotas true; mudar mostrarUso true; mudar mostrarCalendario true ;;
  orbita) mudar tema escuro; mudar papel $s/assets/orbita.webp; mudar mostrarNotas false; mudar mostrarUso false; mudar mostrarCalendario false; mudar destaque '#27793f' ;;
  visual) n=$(($(cat /tmp/cx-visual 2>/dev/null || echo 0) + 1)); echo $n >/tmp/cx-visual
    case $n in
      1) mudar tema claro; mudar papel $s/assets/horizonte.webp; mudar barraTopo true; mudar destaque '#3a6ea8' ;;
      2) mudar tema escuro; mudar papel $s/assets/dunas.webp; mudar barraTopo false; mudar barraCentro false; mudar cantos arredondado; mudar destaque '#7455b5' ;;
      3) mudar tema escuro; mudar papel $s/assets/pontos.webp; mudar barraCentro true; mudar cantos quadrado; mudar barraAltura grande; mudar destaque '#a8531f' ;;
    esac ;;
  padrao) for k in tema papel destaque mostrarNotas mostrarUso mostrarCalendario; do cxos api restaurar $k; done ;;
  sistema|aparencia|historico|atalhos|atualizacoes) ipc ajustes abrir "$1" ;;
  editar-captura) f=$(ls -t "$(xdg-user-dir PICTURES)/Cx OS/Capturas de tela"/* | head -1); ipc captura editar "$f" ;;
  compat) ipc compatibilidade abrir ;;
  exe) ipc windows abrir /home/cx/Downloads/Instalador.exe ;;
  bloqueio) mudar bloqueioMensagem 'Achou este computador? Fale com a secretaria da escola.'; sleep 1; ipc lock lock ;;
esac
SH
chmod 755 "$R/usr/local/bin/cx-cena"

{
  echo '-- Só no ramo de fotos: uma tecla por cena.'
  k=0; letras=(A B C D E F G H I Q R S T U V W X Y O)
  for c in arquivos texto writer fechar avisos editor claro orbita padrao sistema aparencia historico atalhos editar-captura compat exe bloqueio atualizacoes visual; do
    echo "hl.bind(\"SUPER + CTRL + ALT + SHIFT + ${letras[$k]}\", hl.dsp.exec_cmd(\"/usr/local/bin/cx-cena $c\"))"
    k=$((k + 1))
  done
} >>"$H/.config/hypr/hyprland.lua"
arch-chroot "$R" chown -R cx:cx /home/cx
