# Resultados da arquitetura desenrolada parcial

Quartus II 13.0 (Web Edition), EP3C25F324C6, compilado em 09/12/2026. Arquivos originais nesta pasta: `Simon_Parcial.map.summary`, `Simon_Parcial.fit.summary`, `Simon_Parcial.sta.summary` e `Simon_Parcial.pow.summary`.

| Métrica | Valor |
|---|---|
| Elementos lógicos | 871 |
| Funções combinacionais | 774 |
| Registradores lógicos | 200 |
| Pinos | 104 |
| Fmax (Slow 1200mV 85C) | 136,15 MHz (período de 7,345 ns) |
| Ciclos | 12 |
| Latência | 88,1 ns |
| Throughput | 726,1 Mbit/s (90,8 MB/s) |
| Potência total estimada | 225,54 mW |
| — dinâmica do núcleo | 54,23 mW |
| — estática do núcleo | 81,36 mW |
| — pinos de I/O | 89,96 mW |

Throughput = 64 bits / latência (um bloco por vez), sem contar os 6 ciclos de carga pelo barramento.

A potência foi estimada pelo PowerPlay com a taxa de chaveamento padrão (12,5 %), e o Quartus marca a confiança como baixa.
