# Resultados da arquitetura iterativa

Quartus II 13.0 (Web Edition), EP3C25F324C6, compilado em 09/12/2026. Arquivos originais do Quartus nesta pasta: `Simon.map.summary`, `Simon.fit.summary`, `Simon.sta.summary` e `Simon.pow.summary`.

| Métrica | Valor |
|---|---|
| Elementos lógicos | 379 de 24.624 (2 %) |
| Funções combinacionais | 314 |
| Registradores lógicos | 202 |
| Pinos | 104 |
| Fmax (Slow 1200mV 85C) | 205,47 MHz (período de 4,867 ns) |
| Ciclos por bloco (do `start` ao `done`) | 45 |
| Latência | 45 × 4,867 ns = 219,0 ns |
| Throughput | 64 bits / 219,0 ns = 292,2 Mbit/s (36,5 MB/s) |
| Throughput contando os 6 ciclos de carga | 64 bits / (51 × 4,867 ns) = 257,8 Mbit/s |
| Potência total estimada | 199,17 mW |
| — dinâmica do núcleo | 28,06 mW |
| — estática do núcleo | 81,25 mW |
| — pinos de I/O | 89,86 mW |

A Fmax vem do relatório de timing no modelo mais lento (Slow 1200mV 85C). O `setclock.sdc` pede 250 MHz (4 ns), por isso o Quartus mostra slack negativo: o circuito não chega a 250 MHz, mas funciona até 205 MHz.

A potência foi estimada pelo PowerPlay com a taxa de chaveamento padrão (12,5 %), sem arquivo de simulação, e o próprio Quartus marca a confiança como baixa. Serve para comparar as arquiteturas entre si, não como medida absoluta. Quase metade dela vem dos pinos de I/O.
