# Captura e gravação de tela

Como o Windows (Ferramenta de Captura e Barra de Jogo), feito para Wayland. Nada sai do computador.

## Como usar

| Teclas | O que faz |
|---|---|
| Super + Shift + S ou PrtScn | Escolher o que capturar: retângulo (R), forma livre (L), janela (J) ou tela inteira (T). Enter confirma, Esc cancela. |
| Super + PrtScn | Salvar a tela inteira (todas as telas) |
| Alt + PrtScn | Capturar a janela em uso |
| Super + Alt + PrtScn | Escolher uma janela com o mouse |
| Super + Shift + R | Gravar uma área; de novo para parar |
| Super + Alt + R | Começar ou encerrar a gravação do monitor |
| Super + Alt + M | Ligar ou desligar o microfone |
| Super + G | Painel: gravar, sons, volumes, últimos momentos, histórico |
| Super + Alt + G | Salvar os últimos momentos (segundo plano ligado) |
| Super + Shift + T | Copiar o texto de uma área da tela |

- Todas as teclas podem ser trocadas em Ajustes > Atalhos, que avisa quando há conflito e restaura o padrão.
- Depois de capturar, o aviso abre o editor, copia de novo ou mostra a pasta. Depois de gravar, abre a prévia.
- As capturas vão para `Imagens/Cx OS/Capturas de tela` e os vídeos para `Vídeos/Cx OS/Gravações de tela`. Nenhum arquivo é sobrescrito.
- Ajustes > Captura e gravação: modo, formato, atraso, pastas, quadros por segundo, resolução, qualidade, codec, sons, segundo plano, idioma do texto e limpeza dos temporários.

## Como é feito

A tela é lida pelo protocolo do próprio compositor, que só programas da sessão alcançam (sem burlar o Wayland).

- `/usr/bin/cxos-captura` (fotos e texto): `grim`, `ffmpeg`, `tesseract`, `wl-copy`.
- `/usr/lib/cxos/gravar` (vídeo): `wf-recorder`; som do computador e microfone entram num destino virtual do PipeWire. Pausar encerra um trecho e continuar começa outro; parar junta sem recodificar. Usa a placa de vídeo quando dá, senão o processador.
- `shell/cx/captura/`: controlador, tela de escolha, gravador, indicador, painel, editor, prévia e texto.

Os dois programas rodam sem a interface; a interface só chama. Nada pesado roda na linha da tela.

## Arquivos

Criados: `distro/raiz/usr/lib/cxos/gravar`, `shell/cx/captura/` (Captura, Selecao, Gravador, Gravando, Painel, Editor, Previa, Texto), `shell/cx/ajustes/AjCaptura.qml`, `ci/captura.sh`, este documento.

Alterados: `distro/raiz/usr/bin/cxos-captura` (reescrito), `shell/cx.qml`, `Ajustes.qml`, `Atalhos.qml`, `AjAtalhos.qml`, `Preferencias.qml`, `Aviso.qml`, `Botao.qml`, `Fundos.qml`, `distro/hypr/hyprland.lua`, `distro/pkg/cxos-desktop/PKGBUILD`, `docs/ATALHOS.md`, `DECISIONS.md` (D45).

Dependências novas: `grim`, `wf-recorder`, `ffmpeg`, `libpulse`, `qt6-multimedia`, `libnotify`, `tesseract` com os idiomas português e inglês, e o dicionário pt-BR do LibreOffice.

## O que foi testado

Em máquina virtual, usando teclado e mouse (`ci/captura.sh`), na rodada de 26/12 todas as conferências de captura e gravação passaram (167 de 168 no teste completo do sistema; a que falhou foi a impressora):

- escolher área, forma livre, janela e cancelar com Esc (Super+Shift+S);
- tela cheia salva (Super+PrtSc), janela ativa (Alt+PrtSc) e escolha de janela;
- gravação de área em MP4 com som, pausa fora do arquivo, gravação rápida (Super+Alt+R);
- painel Super+G e salvar os últimos momentos (Super+Alt+G);
- editor salvando uma cópia, leitura de texto em português;
- captura com escala de 150% (mantém os pontos reais da tela) e em duas telas virtuais.

## Limites

- Não há prova em computador real: placa de vídeo (gravação acelerada), microfone, caixas de som e monitores de verdade.
- Gravar uma janela grava a área que ela ocupa: se ela se mover, o vídeo não acompanha.
- O retângulo fica dentro de um monitor ("Todas as telas" captura tudo).
- O microfone é solto antes de pausar ou parar, para um aparelho sem sinal não travar a gravação.
- Ler o texto da imagem pode perder um acento numa palavra ou outra.
- O segundo plano grava o tempo todo quando ligado: gasta bateria e processador. Vem desligado.
