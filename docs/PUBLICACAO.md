# Publicar uma atualização do Cx OS

## O caminho

1. Uma mudança entra no ramo `cx-os`.
2. O fluxo `cx-os` roda todos os testes: nomes e traduções, desktop, instalação pela ISO e atualização
   numa máquina virtual (inclui pacote sem assinatura, byte trocado e volta pela cópia).
3. Só se tudo passar, o pacote `cxos-desktop`, o índice e as notas vão para o ramo `cx-os-preparo`.
   Sem a chave pública, nada é preparado. Sem a chave privada, o pacote fica lá sem assinatura.
4. O dono assina ([ASSINATURA.md](ASSINATURA.md)), revisa as notas e publica.

Nenhum computador lê o ramo `cx-os-preparo`. Só o fluxo `cx-os-repo` publica, e ele publica o mesmo
arquivo que foi testado. As versões assinadas saem em `releases/download/atualizacoes`.

## A primeira publicação: a versão-ponte

Quem instalou o Cx OS antes da chave aceita pacotes sem assinatura e não conhece a chave. Um pacote assinado
seria recusado, e o computador ficaria sem atualização nenhuma (testado em `ci/transicao-teste.sh`). Por isso
a primeira publicação faz duas coisas:

1. Publica a versão assinada no endereço novo.
2. Publica a mesma versão, **sem assinatura**, no endereço antigo (`releases/download/repo`), uma única vez.
   Ela traz a chave, muda o computador para o endereço novo e passa a exigir assinatura.

Depois disso o endereço antigo fica parado (o arquivo `PONTE.txt` marca que já foi feito). É a única
publicação sem assinatura, e só chega a quem já aceita pacotes sem assinatura hoje. Faz parte do `PUBLICAR`.

## Regras

| Regra | Quem garante |
|---|---|
| Nada é publicado sem o "sim" do dono | `cx-os-repo` só roda com `PUBLICAR` digitado ou envio ao ramo `cx-os-repo` |
| Uma versão por vez | `cx-os-preparo` guarda só a última; publicar usa só ela |
| Testes completos antes | o preparo depende de todos os outros trabalhos do fluxo |
| Assinatura válida | `ci/conferir-publicacao.sh` recusa (a única exceção é a versão-ponte, acima) |
| Notas em linguagem simples, revisadas por uma pessoa | o arquivo é `distro/notas.md`; sem `Revisado por:` preenchido, recusa |
| Hyprland mudou de versão | sem um parágrafo começando com `ATENÇÃO`, recusa |
| Mudança de kernel que afete o Cx OS | o kernel vem do Arch e não passa por aqui: quem revisa as notas põe o `ATENÇÃO` |

O `cx-os-iso` (imagem congelada) não recebe nada.

Enviar direto ao ramo `cx-os-repo` também publica. A conferência de assinatura e de notas vale do mesmo
jeito, mas o pacote vem sempre do `cx-os-preparo`.

## O que é público, item por item

Situação em 02/01/2027. Nada novo foi publicado.

| Item | Situação | Pendência | "Sim" do dono |
|---|---|---|---|
| Código-fonte (`cx-os`, `main`) | público | avançar a `main` quando o dono disser | falta para o que é novo |
| Página do GitHub (README) | publicada | trocar as fotos pelo visual atual | falta |
| Site (GitHub Pages) | no ar, versão antiga | mandar as capturas e publicar | falta |
| Atualizações (`cx-os-repo`) | **não publicar agora** | criar a chave (o teste da atualização em VM já passou) | falta |
| Imagem de instalação (ISO) | **não publicar agora** | computador real, advogado, chave | falta |
| Notas de versão | escritas em `distro/notas.md` | revisão de texto por pessoa de fora | falta |
