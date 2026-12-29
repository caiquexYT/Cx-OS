# Trecho do leve.sh: a 1.1 (sons, ícones, widgets e telas). Cada toque roda o passo seguinte do cx-v11.
passo1() { tecla meta_l-ctrl-alt-shift-p 2; }

passo1; esperar_linha SONS: 90
confere "1.1 sons: desligados nada toca; ligados, o aviso, a captura e o volume tocam" "$(linha SONS)" 'sem=[0-9]{1,2} aviso=[1-9][0-9]{2,} captura=[1-9][0-9]{2,} volume=[1-9][0-9]{2,} desligado=[0-9]{1,2}$'
passo1; esperar_linha ENTRADA-SOM: 90
confere "1.1 sons: o som de entrar toca uma vez, e não ao reabrir a barra" "$(linha ENTRADA-SOM)" 'entrada=[1-9][0-9]{2,} de-novo=[0-9]{1,2}$'
passo1; esperar_linha GRAVANDO: 30
tecla meta_l-l 4; digitar errada; tecla ret 5; foto 200-senha-errada-com-som; digitar teste123; tecla ret 5
passo1; esperar_linha ERRO-SOM: 60
confere "1.1 sons: a senha errada toca" "$(linha ERRO-SOM)" 'pico=[1-9][0-9]{2,}$'

passo1; esperar_linha SIMBOLOS: 30
confere "1.1 ícones: os três desenhos de símbolo estão instalados" "$(linha SIMBOLOS)" 'Outlined Rounded Sharp'
tecla meta_l-a 4; foto 201-simbolos-arredondados; tecla esc 2
passo1; esperar_linha ICONES: 90
confere "1.1 ícones: os desenhos dos programas trocam e continuam depois de reabrir" "$(linha ICONES)" "trocou=Adwaita reaberto=Adwaita sistema='Adwaita' arquivo=1"
tecla meta_l 4; foto 202-icones-adwaita; tecla esc 2
passo1; sleep 3; foto 203-painel-icones
passo1; sleep 3; foto 204-painel-sons; tecla esc 2; tecla esc 2

passo1; esperar_linha WIDGETS: 90
confere "1.1 widgets: o que toca aparece para o sistema" "$(linha WIDGETS)" 'mpris=[1-9].*interface=Papirus'
sleep 4; foto 205-widgets
usar clicar 159 493; passo1; esperar_linha TOCANDO: 30
confere "1.1 widgets: o botão do Tocando agora pausa a música" "$(linha TOCANDO)" 'Paused'
usar clicar 159 739; sleep 2; foto 206-porta-retrato-proxima
passo1; esperar_linha REABRIU: 60
confere "1.1 widgets: escolhas guardadas depois de reabrir" "$(linha REABRIU)" 'guardados=5$'
foto 207-widgets-depois-de-reabrir

passo1; esperar_linha TELA: 60
tecla meta_l-l 4; foto 208-bloqueio-com-mensagem; digitar teste123; tecla ret 5
passo1; esperar_linha POS: 60; foto 209-painel-bloqueio
read -r _ px py <<<"$(linha POS)"
if [ -n "${py:-}" ]; then usar clicar "$px" "$py"; foto 210-pede-senha; digitar teste123; tecla ret 8; fi
passo1; esperar_linha ENTRADA: 30
confere "1.1 telas: o botão manda as escolhas para a tela de entrada, com a senha" "$(linha ENTRADA)" 'fundo=foto .*mensagem=Achou este computador\? Ligue para a escola\. foto=[1-9]'
foto 211-tela-de-entrada-gravada; tecla esc 2; tecla esc 2
passo1; esperar_linha FIM11: 30; tecla esc 2
# Da 1.0: os recentes do menu nunca apareciam (matchAll não existe no JavaScript do Qt).
passo1; esperar_linha XBEL: 30; tecla meta_l 5; foto 212-menu-recentes
passo1; esperar_linha RECENTES: 30
confere "menu Iniciar: o arquivo aberto há pouco aparece em Recentes" "$(linha RECENTES)" 'RECENTES: [1-9]'
tecla esc 2
