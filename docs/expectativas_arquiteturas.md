# Expectativas das arquiteturas 2, 3 e 4 (escritas antes da síntese)

Referência: a iterativa (1) deu 379 elementos lógicos, 202 registradores, Fmax de 205,47 MHz, 45 ciclos por bloco e 199 mW.

Todas usam as mesmas peças de `src/comum/`: `Simon_Etapa` (uma rodada mais a expansão de chave), `Reg`, `Mux2p1` e `Contador`.

## 2. Desenrolada parcial (4 rodadas por ciclo)

| Métrica | Expectativa | Por quê |
|---|---|---|
| Ciclos por bloco | 12 (1 de `S_LOAD` + 11 de cálculo) | 44 rodadas / 4 = 11 |
| Registradores | cerca de 200 | os mesmos da iterativa, com contador de 4 bits |
| Elementos lógicos | 3 a 4 vezes a lógica da rodada da iterativa (algo entre 900 e 1.300) | 4 etapas em vez de 1 |
| Fmax | bem menor que a iterativa (algo entre 50 e 90 MHz) | o caminho crítico passa por 4 rodadas em sequência |
| Latência | 12 / Fmax | |
| Throughput | 64 bits × Fmax / 12 | parecido ou um pouco maior que o da iterativa |

## 3. Desenrolada total (44 rodadas sem registradores entre elas)

| Métrica | Expectativa | Por quê |
|---|---|---|
| Ciclos por bloco | 1 (`S_CALC`) | a cadeia inteira calcula em um ciclo |
| Registradores | cerca de 258 | 192 de entrada + 64 de saída + estado |
| Elementos lógicos | cerca de 44 vezes a lógica de uma etapa (vários milhares) | 44 etapas lado a lado |
| Fmax | muito baixa (dezenas de MHz) | o caminho crítico atravessa as 44 rodadas |
| Latência | 1 / Fmax, próxima da latência da iterativa | |
| Throughput | 64 bits × Fmax | só um bloco por vez; sem ganho grande sobre a iterativa |

## 4. Pipeline (44 rodadas com registradores entre elas)

| Métrica | Expectativa | Por quê |
|---|---|---|
| Ciclos | 44 de latência; depois do enchimento, 1 bloco por ciclo | um estágio por rodada |
| Registradores | cerca de 8.600 | 44 estágios × (x, y, k0..k3 = 192 bits + 1 bit de válido) + 128 da chave |
| Elementos lógicos | os da desenrolada total + os registradores | mesma lógica, com registrador em cada estágio |
| Fmax | perto da iterativa (cerca de 200 MHz ou mais) | o caminho crítico é uma rodada só |
| Latência | 44 / Fmax | parecida com a da iterativa |
| Throughput | 64 bits × Fmax | o maior de todos, cerca de 44 vezes o da iterativa |
| Potência | a maior de todas | milhares de registradores chaveando a cada ciclo |
| Pinos | 168 | o plaintext entra inteiro (64 bits) para permitir 1 bloco por ciclo |

## Hipóteses para conferir

1. Desenrolar sem registrador aumenta a área e derruba a Fmax quase na mesma proporção, então o throughput quase não muda.
2. O pipeline troca área e potência por throughput: a latência continua parecida com a da iterativa, mas a vazão sobe muito depois que o pipeline enche.
3. A iterativa deve ter a melhor relação entre throughput e área para aplicações com pouco espaço.

## Comparação com o resultado do Quartus

| Arquitetura | Métrica | Expectativa | Obtido | Bateu? |
|---|---|---|---|---|
| 2. Parcial | Registradores | cerca de 200 | 200 | sim |
| 2. Parcial | Elementos lógicos | 900 a 1.300 | 871 | quase: um pouco abaixo |
| 2. Parcial | Fmax | 50 a 90 MHz | 136,15 MHz | não: bem melhor que o esperado, porque uma rodada do SIMON é rasa (AND, XOR e fios) e 4 em sequência ainda formam um caminho curto |
| 2. Parcial | Throughput | parecido ou um pouco maior que o da iterativa | 726 Mbit/s (2,5 × a iterativa) | maior que o esperado, pela mesma razão |
| 3. Total | Elementos lógicos | vários milhares | 6.848 | sim |
| 3. Total | Fmax | dezenas de MHz | 17,55 MHz | sim |
| 3. Total | Latência | próxima da iterativa | 57 ns (iterativa: 219 ns) | não: menor, porque não paga o atraso dos registradores 44 vezes |
| 3. Total | Throughput | sem ganho grande | 1.123 Mbit/s (3,8 × a iterativa) | em parte: ganha, mas com 18 vezes a área |
| 4. Pipeline | Registradores | cerca de 8.600 | 7.920 | quase: o Quartus juntou registradores repetidos da janela de chave |
| 4. Pipeline | Fmax | perto da iterativa | 204,25 MHz | sim |
| 4. Pipeline | Latência | parecida com a iterativa | 215 ns | sim |
| 4. Pipeline | Throughput | cerca de 44 × a iterativa | 13.072 Mbit/s (45 ×) | sim |
| 4. Pipeline | Potência | a maior | 344 mW | sim |

Hipóteses:
1. "Desenrolar sem registrador aumenta a área e derruba a Fmax quase na mesma proporção": vale para a desenrolada total (18 × área, Fmax 12 × menor). Não vale para a parcial, onde a Fmax caiu bem menos que a área subiu.
2. "O pipeline troca área e potência por throughput": confirmada.
3. "A iterativa tem a melhor relação entre throughput e área": confirmada só entre as arquiteturas sem pipeline. Pela eficiência da especificação (throughput / (área × potência)), o pipeline fica um pouco à frente (4,55 contra 3,87), porque o throughput cresce mais que a área vezes a potência.
