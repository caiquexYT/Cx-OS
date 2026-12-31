# Criar um tema

Um tema é um arquivo `.cxtema`. Ele só leva aparência: nada nele é executado, e ele não mexe em
acessibilidade, privacidade, energia, apps, notas ou na mensagem do bloqueio.

## O jeito fácil

1. Deixe o Cx OS com o visual que você quer (Ajustes > Aparência, Super+C).
2. Em **Ajustes > Aparência > Tema num arquivo**, escreva nome, autor e licença e clique **Exportar**.
3. O arquivo fica em Documentos. O papel de parede vai junto.

Para usar em outro computador, copie o arquivo para Documentos, abra a mesma tela, clique **Ver** e
depois **Aplicar**. Um **Desfazer** volta tudo.

## À mão

O `.cxtema` é um zip com um `tema.json` e, se quiser, uma imagem `fundo.png`, `fundo.jpg` ou
`fundo.webp` (até 8 MB).

```json
{
  "cxtema": 1,
  "nome": "Verde-mar",
  "autor": "Seu nome",
  "versao": "1.0",
  "licenca": "CC0-1.0",
  "aparencia": { "tema": "escuro", "destaque": "#27793f", "cantos": "arredondado", "barraTopo": true },
  "cores": { "escuro": { "cartao": "#12261f" } },
  "raio": { "janela": 20 }
}
```

```sh
zip verde-mar.cxtema tema.json fundo.jpg
```

- `aparencia` aceita os ajustes de visual (cores, barra, janelas, letras, ícones, relógio).
- `cores` aceita `claro` e `escuro`, com: fundo, lateral, cartao, fundoAlto, linha, linhaForte, texto,
  textoFraco, textoInativo, sucesso, aviso, perigo.
- `raio`: controle, janela, dialogo. `movimento`: rapido, padrao, enfase, saida, maximo (ms).
  `densidade`: compacta, normal, confortavel.
- As fontes precisam estar instaladas (Open Sans, Inter, Noto Sans, Noto Serif, Noto Sans Mono); outra é ignorada
  com aviso.

Se um campo estiver errado ou um texto ficar difícil de ler, o tema inteiro é recusado e a mensagem diz
o que corrigir. Contraste mínimo: 4,5 para texto e 3 para texto grande e linhas fortes.

A licença é sua escolha. Só distribua imagens que você tem o direito de distribuir.
