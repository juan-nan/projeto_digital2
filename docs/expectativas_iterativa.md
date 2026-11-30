# Expectativas da arquitetura iterativa (Fase 3)

> **Observação:** este registro foi escrito **depois** da primeira síntese no Quartus. Por isso ele separa o que se pode prever só pela arquitetura (ciclos, latência, contagem de registradores) do que é estimativa (Fmax e área combinacional). Para as próximas arquiteturas, as hipóteses serão registradas **antes** da síntese.

## 1. Número de ciclos

A FSM passa por `S_LOAD` (1 ciclo, carrega plaintext e chave) e depois fica 44 ciclos em `S_ROUND`, um por rodada.

**Expectativa: 45 ciclos por bloco de 64 bits.** O `done` sobe 45 ciclos depois da borda em que `start` é lido.

**Resultado da simulação:** 45 ciclos, conferido no testbench `tb_Simon`, que verifica `done = '1'` exatamente nesse ciclo.

## 2. Latência

Latência = 45 ciclos × período do clock.

Como a arquitetura não tem pipeline, só existe um bloco em processamento por vez. A latência de cada bloco é igual ao intervalo entre dois resultados.

## 3. Utilização de recursos

**Registradores (previsível pela arquitetura):**

| Bloco | Bits |
|---|---|
| RegX, RegY | 2 × 32 = 64 |
| RegK0 a RegK3 | 4 × 32 = 128 |
| Contador de rodadas | 6 |
| Estado da FSM (4 estados) | 2 (binário) ou 4 (one-hot) |
| **Total** | **200 a 202** |

**Lógica combinacional (estimativa):**

- Cada bit de `x_out` depende de 5 sinais: 3 bits de x, 1 de y e 1 de k. Isso dá 1 a 2 LUTs de 4 entradas por bit, cerca de 32 a 64 LUTs.
- Cada bit de `new_k` depende de cerca de 5 sinais, o que dá outros 32 a 64 LUTs. O bit 0 depende também do `z`, que é escolhido por um mux de 64 entradas.
- Os 6 muxes 2:1 de 32 bits somam até 192 LUTs. Parte deles pode ser absorvida nas mesmas LUTs da lógica da rodada.
- **Estimativa: algo entre 250 e 350 elementos lógicos** para o núcleo `Simon`.

## 4. Frequência máxima

O caminho crítico esperado é RegX/RegY/RegK → lógica da rodada ou da expansão de chave → mux de carga → registrador. São de 2 a 4 níveis de LUT.

O pior caso deve ser o bit 0 da expansão de chave, porque inclui o mux de 64 entradas do `z`.

**Estimativa: entre 150 e 250 MHz** no Cyclone III, speed grade 6.

## 5. Throughput

Throughput = 8 bytes / (45 ciclos × período) = 8 × Fmax / 45.

Por exemplo, a 150 MHz isso dá cerca de 26,7 MB/s.

## 6. Comparação com o resultado do Quartus

Dados do Quartus II 13.0 Web Edition (build 156), EP3C25F324C6, modelo Slow 1200mV 85C.

| Métrica | Expectativa | Obtido | Comentário |
|---|---|---|---|
| Ciclos por bloco | 45 | 45 (simulação) | Confirmado |
| Registradores do núcleo | 200 a 202 | 202 | O Quartus codificou a FSM em one-hot (4 registradores) |
| Funções combinacionais do núcleo | 250 a 350 | 272 | Dentro da faixa |
| Fmax | 150 a 250 MHz | **168,21 MHz** | Dentro da faixa, perto do limite inferior |
| Latência | 45 × período | 45 × 5,94 ns ≈ **267,5 ns** | |
| Throughput | 8 × Fmax / 45 | 8 × 168,21 MHz / 45 ≈ **29,9 MB/s** | |
| Potência estimada | — | a medir (PowerPlay) | Pendente |

**Observações:**

- Os números do núcleo (272 funções combinacionais e 202 registradores) vêm da síntese com o top `Simon`, no relatório Analysis & Synthesis.
- A compilação completa (fitter e TimeQuest) foi feita com o top `Simon_FPGA`, porque o `Simon` tem 260 portas e o dispositivo tem 215 pinos de I/O de usuário. O `Simon_FPGA` acrescenta 192 registradores de entrada e um mux de saída. No total ficaram 534 elementos lógicos, 394 registradores e 73 pinos.
- O TimeQuest acusa slack negativo contra a meta de 250 MHz do `setclock.sdc`. Os piores caminhos vão dos registradores RegX/RegY até os pinos `data_out`, ou seja, são de saída e não da lógica da rodada. O Fmax registrador–registrador é o valor da tabela.
