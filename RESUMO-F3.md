# Cx OS: resumo da F3 (desktop)

Data: 25/12/2026. Tudo abaixo foi visto em máquina virtual sem GPU; nada em computador real.

## O que funciona (com evidência nas execuções do GitHub Actions e em `capturas/f3/`)

- Barra embaixo com menu de apps e busca, apps fixados, janelas abertas, bandeja, rede, som, relógio e "mostrar a área de trabalho".
- Janelas como no Windows: arrastar, redimensionar, minimizar, maximizar, fechar, metades e quartos arrastando ou pelo teclado, Alt+Tab com prévia, visão geral por área de trabalho.
- Bloqueio de tela, notificações, escala de 150% e segundo monitor (virtual).
- Ajustes com 11 seções, tema claro e escuro, pedido de senha para tarefas de administrador, boas-vindas.
- Dez apps comuns abrem e fecham (tabela na D25 do DECISIONS.md), em português.
- A ISO liga em BIOS e UEFI e chega à área de trabalho.

Memória usada pelo sistema: 838 a 891 MiB (KDE Plasma medido: 999; shell herdado: 1325).

## Riscos abertos

- Sem GPU na VM: desempenho e vídeo em hardware real são desconhecidos.
- Wi-Fi, Bluetooth, suspensão, impressão e NVIDIA não testados.
- Quickshell do Arch foi compilado com Qt 6.12.0 e o repositório já tem o 6.12.1 (aviso no registro); pode travar após uma atualização.
- Teste dos apps só abriu e fechou cada um.

## Decisões suas, quando chegar a hora

- Publicar a ISO (hoje ela não é publicada em lugar nenhum): pede revisão de advogado antes.
- Onde hospedar o repositório de atualizações do Cx.
- Cópia do sistema antes de atualizar (Btrfs).
- Testar num computador de verdade pelo pendrive.

## Próximos passos

F4 (visual em todas as telas) e F5 (instalação completa na VM: a instalar, reiniciar e entrar).
