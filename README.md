# SIMON-64/128 — arquitetura iterativa (entrega parcial)

## Arquivos

- `src/`: código VHDL.
  - `Reg.vhd`, `Mux2p1.vhd`: componentes da aula.
  - `Contador.vhd`: contador de rodadas.
  - `Simon_Round.vhd`: uma rodada da cifra (combinacional).
  - `Simon_KeyExp.vhd`: geração da próxima subchave (combinacional).
  - `PO_Simon.vhd`: parte operativa.
  - `PC_Simon.vhd`: parte de controle (FSM de Moore).
  - `Simon.vhd`: top-level (PC + PO).
  - `Simon_FPGA.vhd`: top-level usado só no Quartus (veja abaixo).
- `tb/`: testbenches.
  - `tb_Simon_Round.vhd`: uma rodada.
  - `tb_Simon.vhd`: cifra completa.
  - `tb_Simon_FPGA.vhd`: top do Quartus.
- `golden/`: modelo C do Apêndice B (`simon_golden.c`) e os vetores gerados.
- `sim/`: scripts do ModelSim (`.do`).
- `quartus/`: projeto do Quartus (`.qpf`, `.qsf`) e `setclock.sdc`.

## Funcionamento

Uma rodada por ciclo. A PC tem 4 estados:

| Estado | O que acontece |
|---|---|
| `S_IDLE` | espera `start` |
| `S_LOAD` | carrega `plaintext` e `key` |
| `S_ROUND` | 44 ciclos, uma rodada por ciclo |
| `S_DONE` | `done = '1'` |

O resultado fica pronto 45 ciclos depois do `start`.

## Simulação (ModelSim)

`File > Change Directory` → pasta `sim`, depois rode o script desejado:

```
do run_tb_Simon.do
```

Cada vetor aparece como APROVADO ou REPROVADO. Os 3 testbenches aprovam 10 de 10 vetores, incluindo o vetor oficial do SIMON (ciphertext `44C8FC20 B9DFA07A`).

## Síntese (Quartus)

Abrir `quartus/Simon.qpf` e compilar.

O `Simon` tem 259 portas, e o EP3C25F324C6 tem só 216 pinos. Por isso o top do Quartus é o `Simon_FPGA`:

- ele carrega a chave e o texto em 6 registradores de 32 bits, um por vez (`we`, `addr`, `data_in`);
- ele entrega o resultado em duas metades (`out_sel`, `data_out`);
- com isso o projeto fica com 73 pinos.

Resultado da compilação (Slow 1200mV 85C):

| Métrica | Valor |
|---|---|
| Elementos lógicos | 534 |
| Registradores | 394 (202 da cifra + 192 de entrada) |
| Pinos | 73 |
| Fmax | 168,21 MHz |
