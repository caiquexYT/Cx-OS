# Trechos comuns da gravação: legenda, velocidade, começar, parar e sair pelo registro do CI.
# shellcheck disable=SC2154
# No force_style do ffmpeg o alinhamento é o do SSA antigo: 6 = em cima, no meio.
legenda() { printf '%s' "$1" > "$G/legenda"; }
fator() { printf '%s' "$1" > "$G/fator"; }
gravar_comecar() { # soquete QMP só da gravação
  mkdir -p "$G"; rm -f "$G"/parar "$G"/legenda "$G"/fator
  python3 "$AQUI/gravar.py" "$1" "$G" & GRAVADOR=$!
}
gravar_parar() { # arquivo de saída
  touch "$G/parar"; wait "$GRAVADOR"
  local estilo="FontName=DejaVu Sans,FontSize=11,Alignment=6,BorderStyle=3,Outline=3,Shadow=0,MarginV=6"
  local tamanho=1280:720 crf
  for crf in 30 34 38; do
    ffmpeg -loglevel error -y -f concat -safe 0 -i "$G/lista.txt" \
      -vf "fps=10,scale=$tamanho,subtitles=$G/legendas.srt:force_style='$estilo',scale=in_range=full:out_range=tv,format=yuv420p" \
      -c:v libx264 -preset slow -crf "$crf" -movflags +faststart "$1"
    [ "$(stat -c %s "$1")" -le 13000000 ] && break
    tamanho=960:540
  done
  ls -l "$1"
  ffprobe -v error -show_entries format=duration -of csv=p=0 "$1"
  echo "--- VIDEO-BASE64 $(basename "$1")"; base64 -w 4096 "$1"; echo "--- FIM-VIDEO"
}
