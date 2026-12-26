# Temporário: o microfone ligado no meio trava o gravador na hora de parar?
# shellcheck disable=SC2154
sleep 20; tecla meta_l-e 8
tecla meta_l-ctrl-alt-dot 5; esperar "^CX-PROVAS" 400 || true
grep -a -E "^PROVA" "$S"
