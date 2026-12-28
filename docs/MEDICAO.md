# Como medir o desempenho

Só se afirma o que foi medido. **Ainda não há nenhum número de computador real**, então o Cx OS não se anuncia mais leve nem mais rápido que outro sistema.

## Para a versão 1.0, em cada computador de nível 1

| O que | Como | Meta |
|---|---|---|
| Tempo para ligar | Ligue, espere a área de trabalho e grave uma medição (Ajustes > Desempenho). A primeira linha do arquivo traz o tempo. Repita 3 vezes | A primeira medição de cada máquina vira a linha de base; uma versão nova não passa dela em mais de 10% |
| Uso parado | Na tomada, sem programas abertos: espere 5 minutos, grave 1 hora e não toque no computador. Repita na bateria | Proposta: média da coluna `cpu_pct` abaixo de 1% (ainda não verificada em computador real) |

O arquivo fica em Documentos.

## Comparação com o Windows 11 e o Caelestia original

No mesmo computador e no mesmo disco, os três sistemas atualizados, um de cada vez, com os mesmos programas: navegador com as mesmas 10 páginas, um documento aberto e uma chamada de vídeo. Cada medida 3 vezes; publica-se o valor do meio e os três.

| Medida | Windows 11 | Caelestia e Cx OS |
|---|---|---|
| Memória parado (5 min depois de ligar) | Gerenciador de Tarefas, "Em uso" | `free -m`, total menos disponível |
| Memória em uso típico (5 min depois de abrir tudo) | idem | idem |
| Processador parado, 60 min | Monitor de Desempenho, "% Tempo de Processador (_Total)" | `vmstat 30 120` |
| Placa de vídeo parada | Gerenciador de Tarefas | `intel_gpu_top`, `radeontop` ou `nvidia-smi` |
| Tempo para ligar | Filmar, do botão até o menu abrir | igual |
| Abrir o menu e um programa, primeira vez e segunda | Filmar a 60 quadros por segundo e contar os quadros | igual |
| Bateria | De 100% a 20%, brilho em 50%, Wi-Fi ligado, o mesmo vídeo local repetindo; horas | igual |
| Temperatura depois de 1 hora do teste de bateria | HWiNFO, processador | `sensors` |

A placa de vídeo é medida por programas diferentes em cada sistema: serve para ver a ordem de grandeza, não diferenças pequenas. "Mais leve" só se afirma onde o valor do Cx OS é menor por mais do que a variação entre as três medições. Junto com a tabela vão o modelo, as versões, as datas e os arquivos brutos.
