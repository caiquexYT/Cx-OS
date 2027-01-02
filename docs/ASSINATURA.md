# A chave de assinatura do Cx OS

Cada atualização leva uma assinatura feita com uma chave que só você tem. O computador de quem usa o Cx OS
confere a assinatura antes de instalar. Assim, quem invadir a conta do GitHub não consegue empurrar uma
atualização falsa para quem já conhece a chave (a exceção é a passagem descrita em
[PUBLICACAO.md](PUBLICACAO.md#a-primeira-publicação-a-versão-ponte)).

Tudo aqui é feito por telas, no Windows. **VERIFICAR:** os nomes dos botões vêm dos manuais do Gpg4win e do
Kleopatra; não foram conferidos num Windows de verdade e podem mudar um pouco de uma versão para outra.

## Regra que não tem exceção

A **chave privada** (ou secreta) nunca vai para o GitHub, para esta conversa, por e-mail nem para a nuvem.
A **chave pública** pode ser mostrada a qualquer pessoa.

## Criar as chaves (uma vez)

São duas: a **principal**, que assina as versões, e a **reserva**, guardada fora do computador para o dia em
que a principal for perdida ou roubada.

1. Baixe e instale o Gpg4win em [gpg4win.org](https://www.gpg4win.org). Ele traz o programa Kleopatra.
2. No Kleopatra: **Novo par de chaves** (ou Arquivo > Novo certificado) > OpenPGP.
3. Nome: `Cx OS`. O e-mail fica público: use um do projeto, não o pessoal.
4. Em **Configurações avançadas**, escolha **RSA, 4096 bits**. Crie uma frase-senha longa e anote em papel.
5. Repita com o nome `Cx OS reserva` e outra frase-senha.
6. Faça a cópia de segurança das duas chaves privadas (**Backup das chaves secretas**) em um pen drive.
   Faça uma segunda cópia em outro lugar. Apague do computador a chave reserva depois de conferir as cópias.
7. Salve as duas chaves **públicas** num arquivo só: selecione as duas (Ctrl + clique) > **Exportar** >
   nome `cxos.asc`. Faça isso antes de apagar a reserva.
8. Abra o `cxos.asc` no Bloco de Notas. Ele deve começar com `BEGIN PGP PUBLIC KEY BLOCK`.
   Se aparecer `PRIVATE`, pare: é o arquivo errado.
9. Envie o `cxos.asc`: no GitHub, ramo `cx-os`, pasta `distro/chave`, **Add file > Upload files**.
   Ou mande o arquivo nesta conversa que eu coloco.

Sem esse arquivo, nenhuma atualização é preparada.

## Assinar uma versão

O pipeline testa tudo e deixa o pacote no ramo `cx-os-preparo`, ainda sem assinatura.

1. No GitHub, ramo `cx-os-preparo`: abra o arquivo que termina em `.pkg.tar.zst` > **Download raw file**.
2. No Windows, clique com o botão direito no arquivo > **Assinar e criptografar** (pode estar em
   "Mostrar mais opções").
3. Marque só **Assinar**, com a chave `Cx OS`. Deixe **desmarcada** a opção de saída em texto
   (ASCII armor). O resultado é um arquivo terminado em `.sig`.
4. Volte ao ramo `cx-os-preparo` > **Add file > Upload files** e envie o `.sig`.
5. Leia `notas.txt` e preencha a linha `Revisado por:`.
6. Para publicar: **Actions > cx-os-repo > Run workflow**, escreva `PUBLICAR`.

O fluxo confere a assinatura antes de publicar. Se ela não bater, nada é publicado.

## Assinatura automática (não recomendada)

Dá para guardar a chave privada nos segredos do GitHub (Settings > Secrets and variables > Actions:
`CXOS_CHAVE` com o texto da chave, `CXOS_SENHA` com a frase-senha). O pacote passa a sair já assinado.

O custo: quem controlar a sua conta do GitHub consegue usar a chave, e a assinatura deixa de proteger
justamente contra isso. Se escolher este caminho, ligue a verificação em duas etapas na conta.

## Trocar, perder ou cancelar uma chave

- **Trocar com calma:** junte a chave pública nova ao `cxos.asc` (ficam as antigas e a nova) e publique uma
  versão assinada pela chave antiga. Da versão seguinte em diante, assine com a nova.
- **Perdi a principal:** assine a próxima versão com a reserva e, nela, já inclua uma reserva nova.
- **A principal foi roubada:** assine com a reserva uma versão que traga, no arquivo
  `distro/chave/revogadas`, a impressão digital da roubada (no Kleopatra, dois cliques na chave). Troque
  também a senha do GitHub e confira a verificação em duas etapas.
- **Perdi as duas:** os computadores já instalados deixam de receber o Cx OS. Não há conserto por tela.
  Por isso as duas cópias.

Limite: o cancelamento só vale no computador depois que ele instala a versão que o traz.
