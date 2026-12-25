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
Procurar atualizações e a Loja acessam os servidores da base (Arch Linux) e do Flathub, que veem seu endereço IP. A hora é acertada por NTP. O Firefox vem sem telemetria, mas os termos da Mozilla valem. A lista completa, medida na máquina virtual, entra aqui depois do próximo teste.

Para a LGPD: não há tratamento de dados pelo projeto, porque nada sai do computador para ele. Revisão jurídica: NÃO FEITA.
