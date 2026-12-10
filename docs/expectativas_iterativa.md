# Expectativas da arquitetura iterativa (Fase 3)

> **Observação:** este registro foi escrito **depois** da primeira síntese no Quartus. Por isso ele separa o que se pode prever só pela arquitetura (ciclos, latência, contagem de registradores) do que é estimativa (Fmax e área combinacional). Para as próximas arquiteturas, as hipóteses serão registradas **antes** da síntese.

## 1. Número de ciclos

A FSM passa por `S_LOAD` (1 ciclo, zera o contador; chave e plaintext já foram gravados antes do `start`) e depois fica 44 ciclos em `S_ROUND`, um por rodada.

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

Versão com chave e plaintext carregados por um barramento de 32 bits direto nos registradores da PO (top `Simon`, 104 pinos), compilada em 09/12/2026.

| Métrica | Expectativa | Obtido | Comentário |
|---|---|---|---|
| Ciclos por bloco | 45 | 45 (simulação) | Confirmado (sem contar os 6 ciclos de carga) |
| Registradores | 200 a 202 | 202 | Confirmado: x, y, k0..k3, contador e estado |
| Elementos lógicos | 250 a 350 | 379 | Um pouco acima: o decodificador de endereço e os muxes de carga ocupam lógica |
| Pinos | 104 | 104 | Confirmado |
| Fmax | 150 a 250 MHz | 205,47 MHz | Dentro da faixa |
| Latência | 45 × período | 219,0 ns | |
| Throughput | 8 × Fmax / 45 | 292,2 Mbit/s (36,5 MB/s) | |
| Potência estimada | — | 199,17 mW | Confiança baixa (taxa de chaveamento padrão); 89,86 mW são dos pinos de I/O |
