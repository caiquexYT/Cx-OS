# Cx OS: análise do projeto

24/12/2026. Marcação usada: **[F]** fato verificado (código, página ou medição), **[I]** inferência, **[O]** opinião. Confiança entre parênteses quando não for alta.

## Veredito

Dá para chegar a uma ISO que instala, abre um desktop no estilo Windows e é usável por quem faz navegador, arquivos, documentos e vídeo. **Não dá** para prometer "melhor que o Windows" em tudo: programas, jogos e alguns serviços brasileiros ficam de fora, e nenhuma quantidade de trabalho nosso muda isso. [O]

Os três maiores riscos, em ordem [O]:

1. **Dados do usuário na instalação ao lado do Windows** (BitLocker e Secure Boot, abaixo).
2. **Manutenção.** Base rolling, compositor que quebra a cada versão menor e shell compilado contra bibliotecas que mudam. Uma ISO se faz uma vez; um sistema se mantém toda semana.
3. **Volume de código do desktop.** Minimizar, barra de título, encaixe, barra inferior, Alt+Tab, telas de configuração e boas-vindas são código nosso sobre um compositor de tiling.

## O que "pronto para uso real" exige

| Exigência | Como se prova |
|---|---|
| Instalar sem terminal e sem destruir dados | instalação em VM nos três modos e em um computador real |
| Atualizar sem comando e voltar atrás se quebrar | atualização de uma imagem antiga; restauração testada |
| Hardware comum funcionando | matriz por máquina real: Wi-Fi, Bluetooth, áudio, vídeo, suspensão, brilho, impressora |
| Os programas que a pessoa precisa | lista dela, testada um a um |
| Correções de segurança chegando | repositório assinado e alguém que o mantém |
| Poder ser distribuído | licenças limpas, código-fonte disponível, marca revisada |

Em VM eu provo boa parte das duas primeiras. Hardware real só quem pode testar é o dono. [F]

## "Melhor e muito mais leve", em números

"Bonito" e "profissional" são julgamento. O resto dá para medir do mesmo jeito em cada versão:

| Medida | Como | Meta proposta [O] |
|---|---|---|
| RAM ociosa da sessão | soma PSS dos processos do usuário, 5 min parado | abaixo do original e do KDE Plasma |
| CPU ociosa | 60 s, sessão inteira | menos de 0,5% de um núcleo |
| Boot até a área de trabalho | tela da VM observada de fora | não piorar em relação ao original |
| Menu de apps | tela observada após soltar a tecla | menos de 200 ms |
| Tamanho da ISO e do sistema instalado | arquivo e disco | registrar; meta depois da F2 |
| Conexões de rede sem o usuário pedir | captura de tráfego na VM | nenhuma além de horário e busca de atualização |

O Windows 11 exige 4 GB de RAM, 64 GB de disco e TPM 2.0 [F, página da Microsoft]. Rodar em máquina sem TPM 2.0 é uma vantagem real e barata de cumprir [O]. Não medi o Windows: exigiria uma cópia licenciada dele na VM. A comparação honesta é no computador do dono: RAM no Gerenciador de Tarefas antes, e no Cx OS depois.

### Medições até agora

VM no GitHub Actions, 1920x1080, 4 GB, 2 vCPUs, **sem GPU** (o processador desenha a tela, então a RAM sai maior que no hardware real; compare só entre linhas). Ver a seção "Linha de base" em DECISIONS.md.

| Medida (mediana de 3) | Hyprland + shell original | KDE Plasma |
|---|---|---|
| RAM usada no sistema, 5 min parado | **1386 MiB** | **999 MiB** |
| CPU ociosa da sessão (um núcleo) | 0,30% | 0,10% |
| Área de trabalho na tela, desde ligar a VM | 11,9 s | 10,8 s |
| Boot pelo systemd (kernel, initrd, sistema) | 3,72 s | 3,96 s |
| Menu de apps, primeira abertura completa | 1553 ms | 580 ms |
| Menu de apps, segunda abertura completa | 999 ms | 405 ms |
| Menu, primeira mudança na tela (segunda vez) | 378 ms | 132 ms |
| ISO (releng + desktop, sem apps) | 1,69 GB | 1,84 GB |

Fonte: execução 51665514779 no Actions; detalhes e limites em DECISIONS.md. [F]

**O que isso diz:** nesta VM o KDE Plasma é mais leve que o ponto de partida escolhido: cerca de 390 MiB a menos de RAM e menu 2 a 3 vezes mais rápido. [F] Nenhum dos dois cumpre a meta de menu completo em menos de 200 ms aqui. Em um computador com GPU a diferença pode encolher [I, confiança baixa]; só a medição no hardware real decide.

## Contradições e buracos do pedido

1. **Secure Boot fora do escopo × público vindo do Windows.** PCs com Windows 11 costumam vir com Secure Boot ligado [I, confiança alta]; sem assinatura, a pessoa precisa desligá-lo na BIOS. E mudar a ordem ou a configuração de boot pode fazer o BitLocker pedir a chave de recuperação [F, FAQ do BitLocker]. Quem não tiver a chave guardada perde o acesso aos dados do Windows. Mitigação mínima: o instalador detecta BitLocker, explica e não segue sem a pessoa confirmar que tem a chave. Assinar o boot é a solução de verdade e precisa de decisão e processo próprios.
2. **"Sem digitar comandos" × Arch.** O Arch às vezes pede intervenção manual: a página inicial mostra duas em 2026 (julho e setembro) e há uma de dezembro de 2025 sobre pacotes .NET [F]. Ver "Atualizações" abaixo.
3. **Versão fixa do Hyprland × `pacman -Syu`.** Só se resolve com repositório próprio (D4).
4. **"Repositórios oficiais sempre que possível" × o que o projeto precisa.** Calamares não está neles, o Hyprland fixado também não, e o shell modificado é nosso. O repositório Cx deixa de ser exceção e vira peça central.
5. **Leveza × shell em QML.** Ver os números. O shell original é o maior consumidor da sessão [F]; o quanto disso é renderização por software não sei.
6. **Substituir o Windows × programas.**
   - Funciona pelo navegador ou Flatpak: e-mail, Office na web, streaming, mensageiros. [I]
   - IRPF: há um pacote no Flathub (`br.gov.fazenda.receita.irpf2026`) [F]; quem o publica eu NÃO VERIFIQUEI.
   - Bancos com o módulo Warsaw: um relato de 2026 no Ubuntu exige vários comandos e ajustes manuais para funcionar [F sobre o relato; I que no Cx seria igual, confiança média]. É software proprietário e não sei se podemos redistribuí-lo. Para quem depende disso no computador, o Cx hoje não serve.
   - Photoshop, Office instalado, jogos com anti-cheat: não prometer. [I]
7. **Marca na tela.** A barra do shell mostra o logotipo da distribuição, lido do `os-release` [F]: sem troca, o Cx OS exibiria o logo do Arch. Precisa de logotipo próprio.
8. **Apagar disco digitando o nome.** O Calamares não tem essa confirmação [F]; é um passo nosso.
9. **hyprlang "por mais algumas versões".** Já não existe na 0.57.2 [F].
10. **Recuperação.** O pedido não fala em desfazer uma atualização quebrada. Sem terminal, atualização quebrada é computador parado. Ver abaixo.

## Atualizações sem terminal

Regras de desenho (D23):

- Botão "Atualizar" em Configurações, com senha. Por baixo, a atualização completa do pacman.
- O Cx nunca edita arquivo que pertence a um pacote do Arch; usa pastas de acréscimo. Assim não aparecem arquivos `.pacnew` para a pessoa resolver. [I]
- Antes de atualizar, o atualizador lê um aviso assinado do Cx: "segure" ou "aplique a correção N" (a correção roda sozinha).
- Cópia do sistema antes de atualizar, com opção no menu de boot para voltar (Btrfs). Muda o particionamento do instalador; é escopo novo e precisa do OK do dono.

Limite honesto: o aviso assinado só protege se alguém o publicar a tempo. A única forma mais forte é um espelho próprio do Arch, atrasado e testado (modelo do Omarchy), que custa hospedagem e atrasa correções de segurança. Nenhuma opção em base rolling garante 100%. [O, confiança média]

Uma base estável (Debian, Fedora) reduziria muito esse problema. Não reabri essa decisão, que é do dono; registro que é o preço dela. [O]

## Hyprland + shell ou KDE Plasma

O dono escolheu Hyprland + shell e é o que sigo. O Plasma entra só como régua.

- O Plasma já traz minimizar, barra de título, encaixe, painel inferior, menu e um app de configurações completo [I, confiança alta: conhecimento do produto, não testado aqui]. No nosso caminho, isso é código a escrever e manter.
- O nosso caminho dá identidade visual própria e controle total; o custo está nas F3 e F4. [O]
- Nesta VM, o Plasma venceu em RAM, CPU e velocidade do menu (ver os números). Para "muito mais leve que o Windows", a escolha do compositor ajuda menos do que o peso do shell.
- Minha opinião (confiança média): se leveza e pronto para uso pesarem mais que identidade própria, o Plasma com tema próprio é o caminho mais curto e mais seguro. Se o visual e o controle do desktop forem o ponto, Hyprland, sabendo que o peso precisa cair na F2 e na F3.
- **Decidido pelo dono em 24/12/2026: manter o Hyprland.**
- Depois disso medi uma barra mínima própria: 826 MiB no sistema, abaixo dos 999 MiB do Plasma [F, uma rodada]. O peso está na interface do shell atual, não no compositor. Isso enfraquece a minha preferência pelo Plasma, desde que a interface seja reescrita leve (D24). A barra mínima não tem quase nenhuma função, então o número final será maior [I].

## Custo de manutenção

| Item | Evidência | Frequência |
|---|---|---|
| Recompilar o Quickshell e o shell quando o Qt muda | hoje o pacote oficial do Quickshell está compilado contra Qt 6.12.0 com 6.12.1 instalado, e avisa que pode travar [F, log da VM] | a cada atualização do Qt |
| Adaptar ao Hyprland | a 0.57.0 saiu em 28/10/2026; o shell se adaptou em 04/12/2026 [F] | a cada 2 ou 3 meses |
| Intervenções do Arch | ver acima | algumas por ano |
| Calamares, hyprbars, repositório, chave, ISO mensal | — | contínuo |
| Suporte a usuários | o Arch não apoia derivados | contínuo |

Construir é um projeto; manter é um compromisso sem data para acabar. Antes de distribuir a outras pessoas, precisa estar claro quem faz isso. [O]

## Riscos

| Risco | Chance | Estrago | O que fazer |
|---|---|---|---|
| BitLocker pede chave após instalar | média | perda de acesso aos dados | detectar, avisar, exigir confirmação |
| Atualização quebra o desktop | alta ao longo de um ano | computador parado | versão fixa, aviso assinado, cópia para voltar |
| Hardware sem suporte (Wi-Fi, NVIDIA) | média | instalação inútil | sessão ao vivo para testar antes; matriz |
| Arquivo sem licença vai na ISO | alta se nada mudar | problema legal | remover na F1; auditoria antes de cada ISO |
| Nome "Cx OS" já registrado | não sei | trocar de nome depois | busca de marca por advogado |
| Projeto para por falta de manutenção | média | usuários sem correções | não distribuir sem responsável |

## Plano por fase

| Fase | Entrega | Critério de aceite | Precisa do dono |
|---|---|---|---|
| F0 | decisões, licenças, dependências, linha de base | números com o registro do teste | — |
| F1 | fork v2.6.0 com histórico, renomeado | shell sobe sem "Caelestia" na tela (captura) | — |
| F2 | enxugamento | RAM e CPU abaixo da linha de base, ganho por remoção | — |
| F3 | barra, janelas, atalhos | 10 apps testados na VM, resultado de cada um | provar o jeito de usar |
| F4 | visual editorial | captura de todas as telas revisada | gosto |
| F5 | boas-vindas, sessão ao vivo, instalador | boot BIOS e UEFI; instalar em VM, sozinho e ao lado | **testar num computador real por pendrive** |
| F6 | lançamento | documentação, somas, assinatura, avisos | hospedagem, suporte, advogado, decisão de publicar |

Não estimo datas: não tenho base para isso. O que limita o ritmo é cada teste em VM, que leva de 30 a 60 minutos.

## Fontes

- https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/faq
- https://support.microsoft.com/topic/86c11283-ea52-4782-9efd-7674389a7ba3
- https://archlinux.org/
- https://archlinux.org/news/net-packages-may-require-manual-intervention/
- https://hisham.hm/2026/08/14/configuracao-do-warsaw-para-acessar-o-banco-do-brasil-no-linux-em-2026/
- https://flathub.org/pl/apps/br.gov.fazenda.receita.irpf2026/install
