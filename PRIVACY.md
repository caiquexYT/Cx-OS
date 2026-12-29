# Privacidade

O Cx OS não coleta nem envia dados. Não há telemetria, conta Cx nem relatório automático.

| Dado | Onde fica | Para quê | Como apagar |
|---|---|---|---|
| Nome de usuário e senha (cifrada) | no computador (/etc/passwd e /etc/shadow) | entrar | remover a conta nos Ajustes |
| Relatório "Este computador" | só na tela, não é gravado | avisar antes de instalar | não há o que apagar |
| Histórico de copiar e colar | no computador, desligado por padrão | Super + V | "Limpar" no próprio histórico ou desligar |
| Registros do sistema | no computador (journal) | diagnosticar problemas | apagados sozinhos pelo sistema |
| Medição de desempenho | arquivo em Documentos, só quando você pede | mandar a quem for ajudar | apagar o arquivo |
| Capturas e gravações de tela, texto lido de imagem (OCR) | pasta Imagens e Vídeos; o OCR roda no computador | o que você pediu | apagar os arquivos |
| Lugar e tamanho das janelas | ~/.local/state/cxos | reabrir onde estava | apagar o arquivo `janelas` |
| Cópias do sistema | no disco (btrfs), sem os seus arquivos pessoais | voltar atrás | o sistema apaga as antigas sozinho |

O relatório de hardware, os registros e as senhas não são enviados a ninguém. Não existe pesquisa de hardware.

## Com quem o computador fala
Procurar atualizações e a Loja acessam os servidores da base (Arch Linux, inclusive a lista de falhas em security.archlinux.org), do Flathub e do GitHub (atualizações do Cx OS), que veem seu endereço IP. Se você ligar Ajustes > Atualizações > "Avisar quando houver atualização" (desligado de fábrica), o computador procura sozinho uma vez por dia nesses servidores da base e do GitHub. O Firefox vem sem telemetria, mas os termos da Mozilla valem.

Medido na máquina virtual em 25/12/2026, capturando a rede durante a instalação e o primeiro uso do sistema instalado, sem ninguém abrir programa:

| Endereço | Para quê |
|---|---|
| ping.archlinux.org | o NetworkManager testa se há internet |
| pool.ntp.org | acertar o relógio |
| dl.flathub.org | catálogo de programas: ao entrar, a interface registra o Flathub para a Loja |
| redirect.archlinux.org | visto só na sessão do pendrive (motivo: NÃO VERIFICADO) |

Quando você pede, o computador também fala com o serviço de firmware dos fabricantes (LVFS, em Ajustes > Atualizações > Firmware) e com os sites que você abrir. Na rede local, ele procura impressoras, mas não se anuncia.

## LGPD
O projeto Cx OS não tem servidor próprio, conta de usuário nem banco de dados: nada do que está no seu computador chega a ele. Os servidores de atualização listados acima veem o endereço IP de quem pede os arquivos, como qualquer site. O que você publicar no GitHub (um pedido de ajuda, por exemplo) fica sob os termos do GitHub.

Esta página ainda **não foi revisada por advogado**.
