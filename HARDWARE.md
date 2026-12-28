# Hardware: em que computadores o Cx OS roda

O Cx OS não promete rodar em qualquer computador. Antes de instalar, o relatório **Este computador** diz o nível de suporte da máquina.

## Níveis de suporte

| Nível | O que quer dizer | Quando é | O que o instalador faz |
|---|---|---|---|
| 1 | Testado pelo projeto | O modelo está na [lista de testados](distro/raiz/usr/share/cxos/maquinas-nivel1) | Segue |
| 2 | Deve funcionar, sem garantia | 64 bits, UEFI ou BIOS, 4 GB ou mais, vídeo Intel ou AMD, Wi-Fi com driver incluído | Segue |
| 3 | Funciona com ressalvas | Placa NVIDIA, duas placas de vídeo, placa de vídeo de outra marca, Wi-Fi MediaTek MT7921, MT7922 ou MT7925, leitor de digital sem suporte | Segue e mostra as ressalvas |
| 4 | Não suportado | 32 bits, menos de 4 GB, sem vídeo reconhecido, Wi-Fi ou som sem driver, sem disco de 15 GB | Avisa em vermelho antes de qualquer mudança no disco e só segue se você marcar que sabe disso |

Computadores ARM não ligam o pendrive do Cx OS. Máquina virtual conta como nível 2.

## Computadores testados (nível 1)

**Nenhum ainda.** O Cx OS nunca rodou em um computador real. Entram aqui as máquinas de referência do dono do projeto (Intel, AMD e pelo menos uma NVIDIA) depois de passarem os [roteiros](docs/ROTEIROS-PC.md) e as [medições](docs/MEDICAO.md).

## Peças com ressalva conhecida

| Peça | Situação |
|---|---|
| Wi-Fi MediaTek MT7921, MT7922, MT7925 | A lista do projeto registra falhas em versões do kernel de 2026. Não verificado por nós. Se acontecer depois de uma atualização, ligue pelo kernel anterior no menu de inicialização. |
| Wi-Fi Realtek | Sem informação verificada. |
| NVIDIA | Começa com o driver livre; o oficial é instalado em Ajustes > Sistema. Nunca testado numa placa. |
| Leitor de digital | Só os que o [libfprint](https://fprint.freedesktop.org/supported-devices.html) suporta. A senha sempre funciona. |

## Onde já foi testado (máquinas virtuais)

| Data | Computador | O que passou | O que não foi testado |
|---|---|---|---|
| 25/12/2026 | Máquina virtual (QEMU/KVM, 2 processadores, 4 GB, sem placa 3D), UEFI | Pendrive liga, instalação em disco vazio, entrada com senha, área de trabalho, apps | Wi-Fi, Bluetooth, som real, vídeo com placa, suspensão, bateria, impressora |
| 25/12/2026 | A mesma, disco com um Windows falso (arquivos de boot e documentos) | Instalar lado a lado: documentos e boot do Windows iguais, Windows no menu de boot, Cx OS liga | Windows de verdade, BitLocker, Inicialização Rápida, Secure Boot |
| 25/12/2026 | A mesma, com 2 GB | 25 minutos de uso repetido (abaixo do mínimo, só como informação) | idem |
| 26/12/2026 | A mesma, em modo BIOS com placa de vídeo VGA (computador antigo) | O pendrive liga, instalação em disco vazio e ao lado do Windows falso, o sistema liga pelo disco, reparo da inicialização | Computador antigo de verdade, remover o Cx OS em modo BIOS |
| 27/12/2026 | A mesma, UEFI e BIOS | Instalação criptografada e com partições à mão; hibernar e voltar | Hibernar num notebook de verdade |
