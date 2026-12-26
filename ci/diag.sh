# Temporário: a gravação de área feita pela tela, com o que o wf-recorder está esperando.
# shellcheck disable=SC2154
v() { tecla meta_l-ctrl-alt-dot 3; }
sleep 20; tecla meta_l-e 8
tecla meta_l-shift-r 4; usar arrastar 200 200 1000 700; tecla ret 6; v; sleep 6; v
tecla meta_l-shift-r 25; v
grep -a -E "^PROVA" "$S"
