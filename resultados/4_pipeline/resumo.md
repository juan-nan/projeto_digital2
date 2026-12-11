# Resultados da arquitetura pipeline

Quartus II 13.0 (Web Edition), EP3C25F324C6, compilado em 09/12/2026. Arquivos originais nesta pasta: `Simon_Pipeline.map.summary`, `Simon_Pipeline.fit.summary`, `Simon_Pipeline.sta.summary` e `Simon_Pipeline.pow.summary`.

| Métrica | Valor |
|---|---|
| Elementos lógicos | 8.348 |
| Funções combinacionais | 4.957 |
| Registradores lógicos | 7.920 |
| Pinos | 168 |
| Fmax (Slow 1200mV 85C) | 204,25 MHz (período de 4,896 ns) |
| Ciclos | 44 |
| Latência | 215,4 ns |
| Throughput | 13.072,0 Mbit/s (1.634,0 MB/s) |
| Potência total estimada | 344,22 mW |
| — dinâmica do núcleo | 162,50 mW |
| — estática do núcleo | 82,05 mW |
| — pinos de I/O | 99,67 mW |

Throughput = 64 bits × Fmax (um bloco por ciclo depois que o pipeline enche); a latência de 44 ciclos só pesa no primeiro bloco.

A potência foi estimada pelo PowerPlay com a taxa de chaveamento padrão (12,5 %), e o Quartus marca a confiança como baixa.
