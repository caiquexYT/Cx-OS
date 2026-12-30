# Personalizar o Cx OS

Quase tudo dá para mudar e voltar atrás. Alguns pontos ficam fixos de propósito (no fim desta página).

## Três camadas

| Camada | O que é | Como se muda | Proteção |
|---|---|---|---|
| 1. Ajustes | as opções da tela de Ajustes e do Super+C | clicando, sem terminal | cada valor é conferido; tudo vai para o histórico |
| 2. Arquivos | suas cores, cantos, tempos, regras de janela e atalhos | editando um arquivo de texto | conferido antes de valer; um erro não muda nada |
| 3. Código | componentes de outras pessoas e a própria interface | API de componentes; modo desenvolvedor | componentes rodam fechados e com limites |

## Onde ficam as suas coisas

O que vem com o sistema fica em `/etc/xdg/quickshell/cxos` e `/etc/xdg/cxos`, e é trocado nas
atualizações. O que é seu fica em `~/.config/cxos/usuario/`, e nenhuma atualização sobrescreve:

- `ajustes.json`: só o que você mudou. Exemplo: `{"formato": 2, "mudancas": {"destaque": "#3a6ea8"}}`.
  Uma linha que não está aqui usa o padrão, então um padrão novo chega a quem não mexeu nele.
- `tema.json`: cores, raios, tempos e espaços que você trocou.
- `hypr.lua`: suas regras de janela e atalhos. Vale por cima do padrão.
- `modelos.json` e `notas.txt`: seus dados. "Restaurar tudo" não mexe neles.

Exemplo de `tema.json`:

```json
{ "cores": { "escuro": { "cartao": "#12261f" } }, "raio": { "janela": 20 } }
```

Exemplo de `hypr.lua`:

```lua
hl.config({ general = { border_size = 3 } })
```

## Voltar atrás

Em **Ajustes > Histórico e restauração**: desfazer a última mudança, voltar a um ponto, restaurar um
item, uma parte ou tudo. **Super+Ctrl+Z** desfaz mesmo com a interface fechada. O histórico guarda
`ajustes.json`, `tema.json` e `hypr.lua`; modelos e notas ficam fora dele.

## Modo seguro

Se a interface não abrir 3 vezes seguidas, ela abre com o padrão, sem os seus arquivos e sem
componentes. Nada é apagado: uma cópia fica em `~/.local/state/cxos/modo-seguro/`. Você escolhe
voltar à última que funcionou, ficar no padrão ou tentar a sua de novo.

## Conferência

Tipo, faixa e contraste são conferidos em qualquer caminho (tela, arquivo, tema, comando). Se um campo
falhar, nada é aplicado e a mensagem diz qual foi. Um contraste baixo só entra por "Aplicar mesmo
assim".

## O que fica fixo

- Partições, criptografia e atualizações de segurança.
- Inicialização, kernel e drivers: a volta deles é pelas cópias do sistema no menu de inicialização.

## Limites que vale conhecer

- Sobre uma foto de fundo não há como garantir contraste.
- Outros programas seguem o tema só em parte.
- "Restaurar tudo" volta a personalização; redes, contas e arquivos não mudam.
