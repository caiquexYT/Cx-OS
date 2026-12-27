# Certificado digital (ICP-Brasil) no Cx OS

**Nada aqui foi testado com um certificado real.** Em 27/12, com um certificado A1 **de teste** (autoridade e pessoa inventadas) e os pacotes do Arch que vão no Cx OS, o Firefox entrou num site que exigia o certificado e um PDF foi assinado e conferido como válido (`ci/certificado-a1.sh`). O que segue vem de documentação pública, consultada em 26/12/2026.

## A1 (arquivo .pfx ou .p12)
1. No Firefox, abra **Configurações > Privacidade e segurança > Certificados > Ver certificados**.
2. Na aba **Seus certificados**, clique em **Importar**, escolha o arquivo e digite a senha dele.
3. Guarde o arquivo em lugar seguro. Quem tiver o arquivo e a senha assina como você.

Se um site não reconhecer o certificado, instale a cadeia da AC Raiz pelo [site do ITI](https://www.gov.br/iti/pt-br/assuntos/navegadores).

## A3 (cartão ou token USB)
O Cx OS 1.0 **não** traz o suporte pronto. Cada fabricante tem o próprio driver (por exemplo, SafeNet eToken e SafeSign), e eles não estão nos repositórios oficiais do Arch, que são os únicos que o Cx OS usa. Se você depende de um A3, teste antes de trocar de sistema ou mantenha o Windows ao lado.

## Programas próprios de assinatura
Tribunais e conselhos às vezes exigem um programa próprio. Nenhum foi testado no Cx OS.

Fontes: [ITI, navegadores](https://www.gov.br/iti/pt-br/assuntos/navegadores), [Arch Wiki, cartões inteligentes](https://wiki.archlinux.org/title/Smartcard).
