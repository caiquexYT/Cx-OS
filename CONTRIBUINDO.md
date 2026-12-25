# Como contribuir

- `shell/cx/`: a interface (Quickshell/QML). `shell/cx.qml` junta tudo; `shell/entrada.qml` é a tela de entrada.
- `design/tokens.json`: cores, raios, tempos e fontes. Depois de mudar, `python3 design/gerar.py` (gera `shell/cx/Tokens.qml` e reprova contraste abaixo de AA).
- Componente novo: use `Tema` e `Tokens`, nunca cor fixa; textos em `qsTr()`; dê `Accessible.name` ao que não tem texto.
- `distro/`: pacotes (`pkg/`), instalador (`instalador/`), imagem ao vivo (`iso/`), arquivos do sistema (`raiz/`), atalhos e janelas (`hypr/`).
- Testes: todo push em `cx-os` monta a ISO e roda no GitHub Actions: `ci/teste-desktop.sh` (capturas de cada tela numa VM) e `ci/instalar-vm.sh` (instala em VM, ao lado de um Windows falso e em BIOS, e testa voltar o sistema). Nada é "pronto" sem a captura ou o registro.
- Decisões em `DECISIONS.md`. Licença GPL-3.0; arquivos derivados do Caelestia marcados em `shell/MODIFICACOES.md`.
