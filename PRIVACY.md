# Privacidade

O Cx OS não coleta nem envia dados. Não há telemetria, conta Cx nem relatório automático.

| Dado | Onde fica | Para quê | Como apagar |
|---|---|---|---|
| Nome de usuário e senha (cifrada) | no computador (/etc/passwd e /etc/shadow) | entrar | remover a conta nos Ajustes |
| Relatório "Este computador" | só na tela, não é gravado | avisar antes de instalar | não há o que apagar |
| Histórico de copiar e colar | no computador, desligado por padrão | Super + V | "Limpar" no próprio histórico ou desligar |
| Registros do sistema | no computador (journal) | diagnosticar problemas | apagados sozinhos pelo sistema |
| Medição de desempenho | arquivo em Documentos, só quando você pede | mandar a quem for ajudar | apagar o arquivo |

## Com quem o computador fala
Procurar atualizações e a Loja acessam os servidores da base (Arch Linux), do Flathub e do GitHub (atualizações do Cx OS), que veem seu endereço IP. O Firefox vem sem telemetria, mas os termos da Mozilla valem.

Medido na máquina virtual em 25/12/2026, capturando a rede durante a instalação e o primeiro uso do sistema instalado, sem ninguém abrir programa:

| Endereço | Para quê |
|---|---|
| ping.archlinux.org | o NetworkManager testa se há internet |
| pool.ntp.org | acertar o relógio |
| dl.flathub.org | catálogo de programas (qual componente faz a busca: NÃO VERIFICADO) |
| redirect.archlinux.org | visto só na sessão do pendrive (motivo: NÃO VERIFICADO) |

Para a LGPD: não há tratamento de dados pelo projeto, porque nada sai do computador para ele. Revisão jurídica: NÃO FEITA.
