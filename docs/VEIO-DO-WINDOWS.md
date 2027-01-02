# Veio do Windows

33 tarefas comuns e como fazer no Cx OS. "Testado" quer dizer passado em máquina virtual em 26/12/2026; **nada foi testado em computador real**.

| Tarefa | No Cx OS | Situação |
|---|---|---|
| Abrir o menu Iniciar e procurar um programa | tecla Windows, ou digitar com a área de trabalho clicada | testado |
| Trocar de janela | Alt + Tab | testado com duas janelas; com dez, em correção |
| Ver todas as janelas | Super + Tab | testado |
| Encaixar janela numa metade | Super + setas, ou arrastar até a borda | testado |
| Área de trabalho virtual | Super + Ctrl + D, ← e → | testado |
| Mostrar a área de trabalho | Super + D | testado |
| Abrir os arquivos | Super + E | testado |
| Abrir documento .docx, .xlsx, .pptx | dois cliques (LibreOffice); ver as diferenças em [COMPATIBILIDADE.md](COMPATIBILIDADE.md) | testado |
| Ler PDF | dois cliques | testado |
| Abrir fotos, vídeos e músicas | dois cliques | testado |
| Abrir um .zip | dois cliques | testado |
| Copiar e colar várias coisas | Super + V (ligar o histórico antes) | testado |
| Emojis | Super + ponto | testado |
| Capturar a tela | PrtScn ou Super + Shift + S | testado |
| Gravar a tela | Super + Shift + R | testado |
| Bloquear a tela | Super + L | testado |
| Gerenciador de tarefas | Ctrl + Shift + Esc | testado |
| Ajustes | Super + I | testado |
| Wi-Fi e volume | Super + A | testado com rede simulada; Wi-Fi de verdade só no PC |
| Mudar papel de parede e tema | Super + C ou Ajustes > Aparência | testado |
| Mudar a escala da tela | Ajustes > Tela | testado em 150% |
| Segundo monitor | liga sozinho; Ajustes > Tela | testado com monitor virtual |
| Pendrive | abre no gerenciador de arquivos | testado |
| Trazer arquivos do Windows | Ajustes > Armazenamento > Copiar (as senhas salvas não vêm sozinhas) | testado com Windows falso |
| Trazer as redes Wi-Fi | antes, no Windows, no Prompt de Comando como administrador: `netsh wlan export profile key=clear folder=%USERPROFILE%\Documents`; depois, no Cx OS, o mesmo botão Copiar. Os arquivos têm as senhas abertas: apague-os depois. Redes de empresa e de escola não vêm | testado com rede simulada |
| Trazer os favoritos do Chrome, Edge ou Brave | o mesmo botão cria `favoritos-do-navegador.html`; no Firefox: Favoritos > Gerenciar favoritos > Importar de arquivo HTML | em teste |
| Trazer as senhas salvas | antes de instalar, no Windows, exporte as senhas do navegador em CSV; no Firefox: Senhas > ⋯ > Importar de um arquivo; depois apague o CSV | não testado |
| Impressora de rede | aparece sozinha | testado com impressora simulada; de verdade só no PC |
| Instalar programas | Loja (Flathub) | existe, sem teste de instalação |
| Programas .exe | o Cx OS explica os limites e abre no Bottles com um botão | 3 programas gratuitos testados (ver [COMPATIBILIDADE.md](COMPATIBILIDADE.md)) |
| Atualizar o sistema | Ajustes > Atualizações | testado |
| Voltar o sistema atrás | Ajustes > Atualizações, ou pelo menu ao ligar | testado |
| Voltar para o Windows (dual boot) | Sair > Reiniciar no Windows | testado com Windows falso |
| Suspender | fechar a tampa ou Super + X | testado sem tampa; com tampa só no PC |

## O que não tem substituto direto
- **Microsoft Office e Adobe:** não rodam. Há o LibreOffice e as versões web (Office 365, Google Documentos, Photopea). Arquivos abrem, mas a aparência pode mudar: fontes da Microsoft não vêm (há Carlito e Caladea, com as mesmas medidas de Calibri e Cambria), macros e alguns efeitos podem se perder. Compare antes de enviar um documento importante.
- **Jogos com anti-cheat:** muitos não rodam. Veja [JOGOS.md](JOGOS.md).
- **OneDrive:** não há cliente da Microsoft para Linux; use o site.
- **Drivers e programas de fabricante** (luzes do teclado, impressora multifunção): muitos não existem para Linux.
- **Assinatura com certificado ICP-Brasil:** não testada.
