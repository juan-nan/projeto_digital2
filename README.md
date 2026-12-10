# SIMON-64/128 — exploração de arquiteturas em FPGA

## Situação

| Arquitetura | Pasta | Situação |
|---|---|---|
| 1. Iterativa | `1_iterativa` | pronta e validada (12 de 12 vetores) |
| 2. Desenrolada parcial (4 rodadas por ciclo) | `2_desenrolada_parcial` | a fazer |
| 3. Desenrolada total | `3_desenrolada_total` | a fazer |
| 4. Pipeline | `4_pipeline` | a fazer |

## Arquivos

Cada arquitetura tem uma subpasta com o mesmo nome em `src/`, `tb/`, `sim/`, `quartus/` e `resultados/`.

- `src/comum/`: peças usadas por todas as arquiteturas.
  - `Reg.vhd`, `Mux2p1.vhd`: componentes da aula.
  - `Contador.vhd`: contador de rodadas.
  - `Simon_Round.vhd`: uma rodada da cifra (combinacional).
  - `Simon_KeyExp.vhd`: geração da próxima subchave (combinacional).
- `src/1_iterativa/`:
  - `PO_Simon.vhd`: parte operativa.
  - `PC_Simon.vhd`: parte de controle (FSM de Moore).
  - `Simon.vhd`: top-level (PC + PO), usado na simulação e no Quartus.
- `tb/`: testbenches.
  - `tb_Simon_Round.vhd`: uma rodada (vale para todas as arquiteturas).
  - `1_iterativa/tb_Simon.vhd`: cifra completa.
- `golden/`: modelo C do Apêndice B (`simon_golden.c`) e os vetores gerados.
- `sim/`: scripts do ModelSim (`.do`).
- `quartus/`: projetos do Quartus (`.qpf`, `.qsf`, `setclock.sdc`).
- `resultados/`: resumos dos relatórios do Quartus (área, timing, potência).
- `docs/`: diagramas RTL e expectativas.
  - `RTL_1_Simon_Round.png`: rodada.
  - `RTL_2_Simon_KeyExp.png`: expansão de chave.
  - `RTL_3_PO_Simon.png`: parte operativa da iterativa.
  - `RTL_4_PC_Simon.png`: parte de controle da iterativa e ligação PC + PO.
  - `expectativas_iterativa.md`: ciclos, Fmax, recursos, latência e throughput, comparados com o Quartus.

## Funcionamento

Uma rodada por ciclo. A PC tem 4 estados:

| Estado | O que acontece |
|---|---|
| `S_IDLE` | espera `start` (chave e plaintext são gravados aqui, com `escreve`) |
| `S_LOAD` | zera o contador de rodadas |
| `S_ROUND` | 44 ciclos, uma rodada por ciclo |
| `S_DONE` | `done = '1'` |

O resultado fica pronto 45 ciclos depois do `start`.

Uso:

1. Gravar chave e plaintext em 6 palavras de 32 bits, uma por ciclo: `escreve = '1'`, a palavra em `dado` e o registrador de destino em `endereco`:

   | `endereco` | Registrador | Conteúdo |
   |---|---|---|
   | `000` | RegK0 | k0 = key(31..0) |
   | `001` | RegK1 | k1 = key(63..32) |
   | `010` | RegK2 | k2 = key(95..64) |
   | `011` | RegK3 | k3 = key(127..96) |
   | `100` | RegY | y = plaintext(31..0) |
   | `101` | RegX | x = plaintext(63..32) |

   As palavras vão direto para os registradores que a PO já usa nas rodadas.
2. Pulsar `start` por 1 ciclo.
3. Esperar `done = '1'`: o `ciphertext` está pronto.

Os registradores mudam durante as rodadas, então chave e plaintext precisam ser gravados de novo antes de cada bloco.

## Simulação (ModelSim)

No ModelSim, `File > Change Directory`. Para a rodada, escolha a pasta `sim` e rode `do run_tb_Simon_Round.do`. Para a cifra completa, escolha `sim/1_iterativa` e rode:

```
do run_tb_Simon.do
```

Cada vetor aparece como APROVADO ou REPROVADO. Os 2 testbenches aprovam **12 de 12 vetores**:

| # | Vetor | Nome no framework do professor |
|---|---|---|
| 0 | oficial do SIMON (ciphertext `44C8FC20 B9DFA07A`) | `SIMON64_128_OFFICIAL` |
| 1 | plaintext zero | — |
| 2 | chave zero | — |
| 3 | chave e plaintext zero | `SIMON_ZERO` |
| 4 | tudo em um | `SIMON_ALL_ONES` |
| 5, 6 | padrões alternados | — |
| 7–9 | aleatórios | — |
| 10 | chave zero, plaintext em um | `SIMON_ZERO_KEY_ONE_PLAIN` |
| 11 | chave em um, plaintext zero | `SIMON_ONE_KEY_ZERO_PLAIN` |

Os 5 vetores do SIMON do framework de golden vectors do professor estão incluídos. O `simon_golden.c` usa o mesmo kernel (`simon64_128_ref.c`) e a mesma convenção: `key = k3 k2 k1 k0`, `plaintext = x y`. Os resultados conferem com os do framework.

## Síntese (Quartus)

Abrir `quartus/1_iterativa/Simon.qpf` e compilar. O top é o próprio `Simon`.

Com tudo em paralelo, o `Simon` teria 260 portas, e o EP3C25F324C6 tem só 215 pinos de I/O de usuário. Por isso chave e plaintext entram por um barramento de 32 bits (`escreve`, `endereco`, `dado`), gravados direto nos registradores da PO. Não tem registrador extra, e o projeto fica com 104 pinos:

| Porta | Bits |
|---|---|
| `clk`, `reset`, `start`, `done` | 4 |
| `escreve` | 1 |
| `endereco` | 3 |
| `dado` | 32 |
| `ciphertext` | 64 |
| **Total** | **104** |

Resultado da compilação da iterativa (Slow 1200mV 85C; detalhes em `resultados/1_iterativa/resumo.md`):

| Métrica | Valor |
|---|---|
| Elementos lógicos | 379 |
| Registradores lógicos | 202 |
| Pinos | 104 |
| Fmax | 205,47 MHz |
| Latência (45 ciclos) | 219,0 ns |
| Throughput | 292,2 Mbit/s |
| Potência estimada | 199,17 mW |
