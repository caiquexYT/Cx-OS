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

Não precisa saber Linux:

1. Em **Arquivos**, crie dentro de Documentos uma pasta chamada `meu-componente`.
2. Com o **Editor de texto**, salve nela os dois arquivos acima, com esses nomes.
3. Abra o menu Iniciar, procure **Foot** (o terminal), cole a linha abaixo e aperte Enter:

```sh
cd "$(xdg-user-dir DOCUMENTS)" && /usr/lib/cxos/componente empacotar meu-componente meu.cxcomponente
```

4. Em **Ajustes > Componentes**, escolha o arquivo e instale.

Sem assinatura, quem instalar precisa confirmar. Para assinar, acrescente no fim da linha o código da
sua chave GPG.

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
