# Segurança

## O que o Cx OS protege
- Rede: firewall (nftables) bloqueia o que entra, menos respostas, ping e a descoberta de impressoras (mDNS). O computador não se anuncia na rede.
- Contas: senha obrigatória, sem senha vazia; o administrador (root) não tem senha e não entra; mudanças pedem a sua senha.
- Pacotes: os da base vêm dos repositórios oficiais, com assinatura conferida pelo pacman. A interface sempre faz a atualização completa, nunca parcial.
- Tela bloqueia sozinha e ao suspender.

## O que não protege
- Quem tem o computador na mão e não há criptografia de disco (opção do instalador, em LUKS1; NÃO TESTADA).
- Secure Boot: não há cadeia de boot assinada; precisa estar desligado.
- Os pacotes do Cx OS publicados ainda **não são assinados** (falta a chave do dono, [docs/ASSINATURA.md](docs/ASSINATURA.md)): quem controlar a conta do GitHub do projeto pode publicar uma atualização falsa. A conta deve ter verificação em duas etapas. Com a chave, o computador recusa pacote sem assinatura válida.
- Programas do Windows rodados no Bottles e apps do Flatpak com permissões amplas.

## Auditoria
Lynis roda no teste de instalação (ci/instalar-vm.sh), no sistema instalado na máquina virtual. Primeira execução (25/12/2026): índice de reforço 68 de 100, nenhum alerta, só sugestões. As principais, ainda não adotadas: reforçar serviços do systemd, exigir senha mais forte, desligar protocolos de rede raros (dccp, sctp, rds, tipc) e instalar verificador de pacotes vulneráveis ou antivírus.

No mesmo teste, o único serviço escutando a rede era o avahi (mDNS, porta 5353), para achar impressoras, sem anunciar o computador.

## Como avisar uma falha
Abra um aviso em https://github.com/caiquexYT/Cx-OS/issues sem detalhes que permitam explorar, e peça contato. (Canal privado: depende de o dono ligar "Private vulnerability reporting" no GitHub. Não há prazo de resposta prometido.)
