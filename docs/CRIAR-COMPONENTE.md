# Criar um componente

Um componente é um programa pequeno, sem tela, que mostra algo na barra. Ele diz o que mostrar e o Cx
OS desenha. O exemplo está em `/usr/share/cxos/exemplos/relogio-mundial/`.

## Os dois arquivos

`componente.json`:

```json
{
  "id": "relogio-mundial", "nome": "Relógio mundial", "versao": "1.0", "autor": "Seu nome",
  "licenca": "GPL-3.0", "api": "1.0", "onde": "barra", "intervalo_s": 30,
  "programa": "principal.py", "permissoes": []
}
```

`principal.py`:

```python
import json, sys, time

for linha in sys.stdin:          # um evento por linha
    print(json.dumps({"vista": [{"tipo": "texto", "valor": time.strftime("%H:%M")}]}), flush=True)
```

## Empacotar e instalar

```sh
/usr/lib/cxos/componente empacotar minha-pasta meu.cxcomponente SUA_CHAVE_GPG
```

Sem a chave o pacote sai sem assinatura, e quem instalar precisa confirmar. Copie o arquivo para
Documentos e instale em **Ajustes > Componentes**.

## A caixa fechada

O componente vê a própria pasta (só leitura) e os programas do sistema. Não vê os arquivos da pessoa,
a internet, a tela, o som nem os outros programas. O que precisar, declare em `permissoes`:

- `{"pasta": "Documentos/meus-dados", "modo": "ler"}` ou `"escrever"`. Só pastas visíveis dentro da
  pasta pessoal; nada que comece com ponto.
- `"rede"`: qualquer site.
- `"notificacoes"`: permite responder `{"notificar": "texto"}`.

## Limites

100 MB de memória, 10% de um núcleo e no máximo uma atualização por segundo. O componente é pausado, com
aviso, se a média passar de 2% de um núcleo em 60 s ou se acordar o computador mais de 10 vezes por
segundo durante 30 s. Não faça laços de espera: leia a entrada e responda.

O que ele escrever no erro, e o que tentar fora da permissão, fica em
`~/.local/state/cxos/componentes/ID.log`.
