# Trecho do leve.sh: foco, monitor que sai e volta, e tela cheia com diálogo (lista mestre A-01, A-03, A-05).
# Cada toque na tecla roda o passo seguinte do cx-janelas (ci/teste-desktop.sh).
passo() { tecla meta_l-ctrl-alt-shift-j "$1"; }
linha() { grep "^$1:" "$S" | tail -1 | tr -d '\r' || true; }
passo 20; confere "foco: 20 avisos e um monitor novo não tiram da janela" "$(linha FOCO)" 'antes=org.gnome.TextEditor depois=org.gnome.TextEditor '
passo 15
confere "monitor que sai: a janela vai para o que ficou" "$(linha SAIU)" 'org.gnome.TextEditor monitor=0 '
confere "monitor que volta: a janela volta para ele" "$(linha VOLTOU)" 'org.gnome.TextEditor monitor=[1-9]'
passo 5; tecla ctrl-o 8; foto 152-dialogo-tela-cheia; passo 3
confere "tela cheia continua ao abrir um diálogo" "$(linha CHEIA)" 'editor=monitor=[0-9]+ cheia=2 dialogo=1'
tecla esc 3; passo 3
