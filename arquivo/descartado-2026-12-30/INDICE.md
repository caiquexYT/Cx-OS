# Descartado em 30/12/2026

Referência escolhida por você: a 1.1 (commit f90a7594). Comparada com o estado mais novo (commit 4ff8d220, o do ramo cx-os-teste-c mais um registro que não chegou a ser enviado).

Nada foi apagado. Este ramo é a 1.1 sem mudança nenhuma nela; em `arquivos/` está uma cópia de cada arquivo como ficou depois, no mesmo caminho de origem. O histórico inteiro continua nos ramos cx-os-teste, cx-os-teste-c e cx-os-teste-n12.

Motivo de tudo abaixo: veio depois da 1.1, para a 4ª lista mestra, que você mandou descartar. A última coluna marca os arquivos que também têm mudanças esperando sua decisão (ver `../aguardando-decisao-2026-12-30/`).

| Caminho original (cópia em arquivos/) | Situação | O que era | Também tem |
|---|---|---|---|
| `.github/workflows/cx-os.yml` | alterado | pausar programas minimizados (N-04); consumo em 7 dias (N-09) | correção 1, correção 7 |
| `.gitignore` | novo | só mudanças que esperam sua decisão | correção 6 |
| `CHANGELOG.md` | alterado | economia automática no nível escolhido (N-07); criptografia marcada e chave de recuperação (N-12); pausar programas minimizados (N-04); base somente leitura (N-11); conferir arquivos e disco (N-14); correções de segurança marcadas (N-16); fechar pelo monitor de memória (N-06); consumo em 7 dias (N-09); menos movimento nos programas (D-29); galeria de fotos (D-18) | correção 1, item 8, correção 2 |
| `DECISIONS.md` | alterado | economia automática no nível escolhido (N-07); criptografia marcada e chave de recuperação (N-12); atualização em baixa prioridade (N-01); pausar programas minimizados (N-04); base somente leitura (N-11); atualização em segundo plano (N-15); conferir arquivos e disco (N-14); correções de segurança marcadas (N-16); fechar pelo monitor de memória (N-06); consumo em 7 dias (N-09); galeria de fotos (D-18); situação da NPU (N-02); registro de que celular ficou fora | item 8 |
| `LICENCAS.md` | alterado | apps e código QR (D-17) | - |
| `PRIVACY.md` | alterado | correções de segurança marcadas (N-16) | item 8 |
| `ci/ajustes-teste.py` | novo | economia automática no nível escolhido (N-07); menos movimento nos programas (D-29) | correção 1 |
| `ci/captura.sh` | alterado | apps e código QR (D-17) | - |
| `ci/congelar-teste.py` | novo | pausar programas minimizados (N-04) | - |
| `ci/construir.sh` | alterado | atualização em baixa prioridade (N-01); apps e código QR (D-17) | - |
| `ci/consumo-teste.py` | novo | consumo em 7 dias (N-09) | - |
| `ci/extras.sh` | alterado | só mudanças que esperam sua decisão | correção 7 |
| `ci/gelo.sh` | novo | pausar programas minimizados (N-04); fechar pelo monitor de memória (N-06); testes da 4ª lista | - |
| `ci/instalar-vm.sh` | alterado | criptografia marcada e chave de recuperação (N-12); pausar programas minimizados (N-04); base somente leitura (N-11); atualização em segundo plano (N-15); conferir arquivos e disco (N-14); correções de segurança marcadas (N-16); testes da 4ª lista | correção 7, correção 2 |
| `ci/latencia.py` | novo | atualização em baixa prioridade (N-01) | - |
| `ci/leve.sh` | alterado | só mudanças que esperam sua decisão | correção 7 |
| `ci/log-shell.sh` | novo | só mudanças que esperam sua decisão | correção 7 |
| `ci/opcoes-dentro.sh` | novo | pausar programas minimizados (N-04); menos movimento nos programas (D-29); testes da 4ª lista | correção 7, item 8 |
| `ci/opcoes.sh` | novo | pausar programas minimizados (N-04); menos movimento nos programas (D-29); testes da 4ª lista | correção 7, item 8, correção 2 |
| `ci/p0.sh` | alterado | economia automática no nível escolhido (N-07); atualização em baixa prioridade (N-01); teste do item S-04; consumo em 7 dias (N-09); galeria de fotos (D-18); testes da 4ª lista | - |
| `ci/serial.py` | alterado | testes da 4ª lista | correção 2 |
| `ci/teste-desktop.sh` | alterado | economia automática no nível escolhido (N-07); atualização em baixa prioridade (N-01); teste do item S-04; apps e código QR (D-17); consumo em 7 dias (N-09); galeria de fotos (D-18); testes da 4ª lista | correção 7 |
| `distro/apps.txt` | alterado | apps e código QR (D-17); galeria de fotos (D-18) | - |
| `distro/instalador/branding/cxos/marcado.svg` | novo | só mudanças que esperam sua decisão | correção 3 |
| `distro/instalador/branding/cxos/stylesheet.qss` | alterado | só mudanças que esperam sua decisão | correção 3 |
| `distro/instalador/modules-cxos/cxosrecuperacao/main.py` | novo | criptografia marcada e chave de recuperação (N-12) | - |
| `distro/instalador/modules-cxos/cxosrecuperacao/module.desc` | novo | criptografia marcada e chave de recuperação (N-12) | - |
| `distro/instalador/modules/partition.conf` | alterado | criptografia marcada e chave de recuperação (N-12) | - |
| `distro/instalador/settings.conf` | alterado | criptografia marcada e chave de recuperação (N-12) | - |
| `distro/pkg/calamares-cxos/PKGBUILD` | alterado | criptografia marcada e chave de recuperação (N-12) | - |
| `distro/pkg/cxos-desktop/PKGBUILD` | alterado | apps e código QR (D-17); correções de segurança marcadas (N-16) | - |
| `distro/raiz/usr/bin/cxos-captura` | alterado | apps e código QR (D-17) | - |
| `distro/raiz/usr/lib/cxos/congelar` | novo | pausar programas minimizados (N-04) | - |
| `distro/raiz/usr/lib/cxos/consumo` | novo | consumo em 7 dias (N-09) | - |
| `distro/raiz/usr/lib/cxos/nvidia` | alterado | base somente leitura (N-11) | - |
| `distro/raiz/usr/lib/cxos/pacman` | novo | atualização em baixa prioridade (N-01); base somente leitura (N-11); correções de segurança marcadas (N-16) | - |
| `distro/raiz/usr/lib/cxos/procurar` | novo | correções de segurança marcadas (N-16) | - |
| `distro/raiz/usr/lib/cxos/verificar` | novo | conferir arquivos e disco (N-14) | - |
| `distro/raiz/usr/lib/systemd/system/cxos-usr.service` | novo | base somente leitura (N-11) | - |
| `distro/raiz/usr/lib/systemd/system/sysinit.target.wants/cxos-usr.service` | novo | base somente leitura (N-11) | - |
| `distro/raiz/usr/local/bin/pacman` | novo | base somente leitura (N-11) | - |
| `distro/raiz/usr/share/polkit-1/actions/org.cxos.pacman.policy` | novo | atualização em baixa prioridade (N-01); conferir arquivos e disco (N-14) | - |
| `docs/AUDITORIA-LISTA.md` | alterado | auditoria da 4ª lista; lista de custos (D-36); consumo em 7 dias (N-09); menos movimento nos programas (D-29); galeria de fotos (D-18); situação da NPU (N-02); registro de que celular ficou fora | - |
| `docs/CUSTOS.md` | novo | lista de custos (D-36); registro de que celular ficou fora | - |
| `docs/GUIA.md` | alterado | criptografia marcada e chave de recuperação (N-12); pausar programas minimizados (N-04) | - |
| `shell/cli/cxos` | alterado | base somente leitura (N-11); fechar pelo monitor de memória (N-06) | - |
| `shell/cx.qml` | alterado | criptografia marcada e chave de recuperação (N-12) | - |
| `shell/cx/Atalhos.qml` | alterado | criptografia marcada e chave de recuperação (N-12) | - |
| `shell/cx/Atualizador.qml` | alterado | atualização em baixa prioridade (N-01); correções de segurança marcadas (N-16) | item 8 |
| `shell/cx/Barra.qml` | alterado | só mudanças que esperam sua decisão | correção 5 |
| `shell/cx/BoasVindas.qml` | alterado | só mudanças que esperam sua decisão | correção 2 |
| `shell/cx/Compatibilidade.qml` | alterado | criptografia marcada e chave de recuperação (N-12) | - |
| `shell/cx/Janelas.qml` | alterado | pausar programas minimizados (N-04) | - |
| `shell/cx/Menu.qml` | alterado | pausar programas minimizados (N-04) | - |
| `shell/cx/MenuApp.qml` | alterado | pausar programas minimizados (N-04) | - |
| `shell/cx/Preferencias.qml` | alterado | economia automática no nível escolhido (N-07); pausar programas minimizados (N-04); consumo em 7 dias (N-09); menos movimento nos programas (D-29) | correção 1, item 8 |
| `shell/cx/Recuperacao.qml` | novo | criptografia marcada e chave de recuperação (N-12) | - |
| `shell/cx/ajustes/AjAcessibilidade.qml` | alterado | só mudanças que esperam sua decisão | correção 4 |
| `shell/cx/ajustes/AjArmazenamento.qml` | alterado | atualização em baixa prioridade (N-01); conferir arquivos e disco (N-14) | - |
| `shell/cx/ajustes/AjAtualizacoes.qml` | alterado | correções de segurança marcadas (N-16) | item 8 |
| `shell/cx/ajustes/AjDesempenho.qml` | alterado | pausar programas minimizados (N-04); fechar pelo monitor de memória (N-06); consumo em 7 dias (N-09); testes da 4ª lista | - |
| `shell/cx/ajustes/AjEnergia.qml` | alterado | economia automática no nível escolhido (N-07) | - |

Depois da 1.1 também saíram do repositório dois arquivos de cache do Python (`ci/__pycache__` e `design/__pycache__`). Na 1.1 eles continuam; tirar é a correção 6.
