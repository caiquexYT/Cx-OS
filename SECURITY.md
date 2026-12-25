# Segurança

## O que o Cx OS protege
- Rede: firewall (nftables) bloqueia o que entra, menos respostas, ping e a descoberta de impressoras (mDNS). O computador não se anuncia na rede.
- Contas: senha obrigatória, sem senha vazia; o administrador (root) não tem senha e não entra; mudanças pedem a sua senha.
- Pacotes: só dos repositórios oficiais da base, com assinatura conferida pelo pacman. A interface sempre faz a atualização completa, nunca parcial.
- Tela bloqueia sozinha e ao suspender.

## O que não protege
- Quem tem o computador na mão e não há criptografia de disco (opção do instalador, em LUKS1; NÃO TESTADA).
- Secure Boot: não há cadeia de boot assinada; precisa estar desligado.
- Programas do Windows rodados no Bottles e apps do Flatpak com permissões amplas.

## Auditoria
Lynis roda no teste de instalação (ci/instalar-vm.sh). Resultado: aguardando a primeira execução.

## Como avisar uma falha
Abra um aviso em https://github.com/caiquexYT/Cx-OS/issues sem detalhes que permitam explorar, e peça contato. (Canal privado: depende de o dono ligar "Private vulnerability reporting" no GitHub. Não há prazo de resposta prometido.)
