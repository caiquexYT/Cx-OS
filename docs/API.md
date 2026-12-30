# API 1.0: componentes e scripts

São públicos: a ficha do componente, as mensagens entre ele e o sistema, o comando
`/usr/lib/cxos/componente` e, para scripts, `cxos api`. O resto (incluindo `qs ipc`) é interno e pode
mudar.

Uma versão menor (1.1) só acrescenta: componentes da 1.0 continuam. Uma versão maior pode quebrar, vem
com guia, e a anterior segue funcionando por mais uma versão.

## Scripts: `cxos api`

| Comando | Faz |
|---|---|
| `cxos api versao` | mostra a versão da API (`1.0`) |
| `cxos api listar` | todos os ajustes, com nome e valor (JSON) |
| `cxos api ler CHAVE` | o valor em uso (JSON) |
| `cxos api mudar CHAVE VALOR` | muda, com a mesma conferência da tela; recusado, sai com erro e diz o motivo |
| `cxos api restaurar CHAVE` | volta ao padrão |
| `cxos api desfazer` | desfaz a última mudança |

Exemplo que roda: troca os ícones da barra entre o centro e a esquerda.

```sh
#!/bin/sh
if [ "$(cxos api ler barraCentro)" = true ]; then
  cxos api mudar barraCentro false
else
  cxos api mudar barraCentro true
fi
```

## Ficha (`componente.json`)

| Campo | Regra |
|---|---|
| `id` | 2 a 41 letras minúsculas, números e hífen |
| `nome`, `autor`, `licenca` | texto de uma linha |
| `versao` | números, como `1.0` |
| `api` | `1.0` |
| `onde` | `barra` |
| `intervalo_s` | 1 a 86400 (padrão 60) |
| `programa` | arquivo do pacote; `.py` roda com o Python do sistema |
| `permissoes` | lista: `rede`, `notificacoes`, `{"pasta": ..., "modo": "ler"\|"escrever"}` |

## O que o componente recebe (uma linha JSON por vez)

- `{"evento": "tick"}`: ao abrir e a cada `intervalo_s`.
- `{"evento": "clique", "id": "..."}`: um botão da vista foi clicado.

## O que ele responde

- `{"vista": [...]}`: até 8 peças. `{"tipo": "texto", "valor": "..."}`, `{"tipo": "simbolo", "nome": "public"}`
  (Material Symbols), `{"tipo": "barra", "valor": 0.5}`, `{"tipo": "botao", "id": "a", "texto": "..."}`,
  `{"tipo": "lista", "itens": ["..."]}`. Tudo é mostrado como texto puro; o que não se entende é ignorado.
- `{"notificar": "..."}`: só com a permissão `notificacoes`.

## Pacote (`.cxcomponente`)

Zip com a ficha, o programa e, se assinado, `assinatura.asc` e `autor.asc` (assinatura GPG da lista de
arquivos). Até 100 arquivos e 5 MB. A assinatura diz quem assinou e que nada mudou depois; não diz que
o componente é seguro.
