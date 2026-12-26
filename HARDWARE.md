# Onde o Cx OS foi testado

| Data | Computador | O que passou | O que não foi testado |
|---|---|---|---|
| 25/12/2026 | Máquina virtual (QEMU/KVM, 2 processadores, 4 GB, sem placa 3D), UEFI | Pendrive liga, instalação em disco vazio, entrada com senha, área de trabalho, apps | Wi-Fi, Bluetooth, som real, vídeo com placa, suspensão, bateria, impressora |
| 25/12/2026 | A mesma, disco com um Windows falso (arquivos de boot e documentos) | Instalar lado a lado: documentos e boot do Windows iguais, Windows no menu de boot, Cx OS liga | Windows de verdade, BitLocker, Inicialização Rápida, Secure Boot |
| 25/12/2026 | A mesma, com 2 GB | 25 minutos de uso repetido (abaixo do mínimo, só como informação) | idem |
| 26/12/2026 | A mesma, em modo BIOS com placa de vídeo VGA (computador antigo) | O pendrive liga, instalação em disco vazio e ao lado do Windows falso, o sistema liga pelo disco, reparo da inicialização | Computador antigo de verdade, remover o Cx OS em modo BIOS |

Nenhum computador real ainda.
