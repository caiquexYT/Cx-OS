# Trecho do leve.sh: o que uma pessoa faz num computador de verdade e dá para simular na VM. Os comandos
# de dentro (cx-pendrive, cx-impressora, cx-wifi, cx-suspender) vêm do teste-desktop.sh.
# shellcheck disable=SC2154
# Ajustes > Rede: IP manual e importar VPN, com os comandos dos botões (antes do Wi-Fi: só a rede da VM).
tecla meta_l-ctrl-alt-shift-u 2; esperar '^REDE-VPN:' 90 || true
confere "rede: IP manual mantém os nomes e volta ao automático" "$(grep -a '^REDE-IP:' "$S" | tail -1 | tr -d '\r')" 'manual=10\.0\.2\.50/24 nomes=ok volta=ok'
confere "rede: importa um perfil de VPN" "$(grep -a '^REDE-VPN:' "$S" | tail -1 | tr -d '\r')" 'importadas=1'
confere "sessão ativa: suspender sem senha" "$(grep '^POLKIT: org.freedesktop.login1.suspend' "$S" | tail -1 | tr -d '\r')" ' sim$'
confere "sessão ativa: entrar numa rede sem senha de administrador" "$(grep '^POLKIT: org.freedesktop.NetworkManager.network-control' "$S" | tail -1 | tr -d '\r')" ' sim$'
confere "a tela bloqueia sozinha (hypridle rodando)" "$(grep '^HYPRIDLE:' "$S" | tail -1 | tr -d '\r')" 'HYPRIDLE: 1'

# A barra só pelo teclado.
tecla meta_l-t 2; tecla ret 3; atalho "Super+T e Enter abrem o menu pela barra" 'camadas=[^=]*cxos-menu'; foto 129-barra-teclado; tecla esc 2
tecla meta_l-b 2; tecla ret 3; atalho "Super+B e Enter abrem pela bandeja" 'camadas=[^=]*cxos-menu'; tecla esc 2

# Pendrive ligado com o computador em uso.
monitor "drive_add 0 if=none,id=pen,format=raw,file=/tmp/cx-pen.img"; monitor "device_add usb-storage,bus=xhci.0,drive=pen,id=pendrive"
tecla meta_l-ctrl-alt-d 2; esperar '^PENDRIVE:' 40 || true
confere "pendrive: abrir e gravar sem senha" "$(grep '^PENDRIVE:' "$S" | tail -1 | tr -d '\r')" 'gravado em /run/media/cx/PENDRIVE ok'
monitor "device_del pendrive"; sleep 2

# Impressora de rede sem driver (IPP Everywhere): aparece sozinha e recebe a página.
tecla meta_l-ctrl-alt-q 2; esperar '^IMPRESSORA:' 150 || true
confere "impressora de rede aparece sozinha e imprime" "$(grep '^IMPRESSORA' "$S" | tr -d '\r' | tr '\n' ' ')" 'IMPRESSORA: recebeu'

# Wi-Fi simulado: a rede "CasaCx" deve aparecer nos Ajustes > Rede.
tecla meta_l-ctrl-alt-n 8; foto 130-wifi; esperar '^WIFI:' 30 || true
sleep 10 # a lista da página chega alguns segundos depois da do nmcli; sem isto o clique às vezes caía no vazio
confere "Wi-Fi: a rede aparece" "$(grep '^WIFI:' "$S" | tail -1 | tr -d '\r')" 'CasaCx'
# Conectar como a pessoa: botão "Conectar" da rede, a senha no campo e Enter.
usar clicar 1382 386; for k in s e n h a minus d a minus c a s a; do tecla "$k" 0.2; done; tecla ret 20; foto 130b-wifi-conectado
tecla meta_l-ctrl-alt-7 3; esperar '^REDE:' 20 || true
confere "Wi-Fi: conecta pela tela com a senha" "$(grep '^REDE:' "$S" | tail -1 | tr -d '\r')" 'wlan0:connected:CasaCx'
tecla alt-f4 3

# Dois cliques num arquivo abrem o programa certo.
tecla meta_l-ctrl-alt-l 10; esperar '^CX-ARQUIVOS' 150 || true; foto 133-arquivos
for par in 'txt TextEditor' 'jpg Loupe' 'pdf Papers' 'mp4 mpv' 'mp3 mpv' 'zip FileRoller' 'docx writer' 'xlsx calc' 'pptx impress'; do
  confere "dois cliques abrem .${par% *}" "$(grep "^ARQUIVO: ${par% *} " "$S" | tail -1 | tr -d '\r')" "abriu=.*${par#* }"
done
