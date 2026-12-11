# Comparação das 4 arquiteturas (SIMON-64/128, EP3C25F324C6)

Quartus II 13.0 Web Edition, compilado em 09/12/2026. A Fmax é do modelo mais lento (Slow 1200mV 85C), e a potência é a estimativa do PowerPlay com a taxa de chaveamento padrão (12,5 %). Os resumos originais de cada arquitetura estão em `resultados/<arquitetura>/`.

| Métrica | 1. Iterativa | 2. Desenrolada parcial | 3. Desenrolada total | 4. Pipeline |
|---|---|---|---|---|
| Elementos lógicos | 379 | 871 | 6.848 | 8.348 |
| Funções combinacionais | 314 | 774 | 6.742 | 4.957 |
| Registradores lógicos | 202 | 200 | 195 | 7.920 |
| Pinos | 104 | 104 | 104 | 168 |
| Fmax (MHz) | 205,47 | 136,15 | 17,55 | 204,25 |
| Ciclos por bloco (`start` → resultado) | 45 | 12 | 1 | 44 de latência; 1 bloco por ciclo depois de cheio |
| Latência (ns) | 219,0 | 88,1 | 57,0 | 215,4 |
| Throughput (Mbit/s) | 292,2 | 726,1 | 1.123,2 | 13.072,0 |
| Throughput (MB/s) | 36,5 | 90,8 | 140,4 | 1.634,0 |
| Potência estimada (mW) | 199,17 | 225,54 | 206,38 | 344,22 |
| — dinâmica do núcleo (mW) | 28,06 | 54,23 | 34,46 | 162,50 |
| Eficiência E = throughput / (LE × mW), em kbit/s por LE·mW | 3,87 | 3,70 | 0,80 | 4,55 |

Como as contas foram feitas:
- latência = ciclos / Fmax;
- throughput das arquiteturas 1 a 3 = 64 bits / latência (um bloco por vez);
- throughput do pipeline = 64 bits × Fmax (um bloco por ciclo depois que o pipeline enche).

Os ciclos de carga de chave e plaintext pelo barramento (6 por bloco nas arquiteturas 1 a 3) não entram na conta.

## O que os números mostram

- **Iterativa:** a menor área (379 LEs) e a Fmax mais alta, mas precisa de 45 ciclos. Tem o menor throughput, mas a segunda melhor eficiência: é a escolha quando falta espaço.
- **Desenrolada parcial:** 4 rodadas por ciclo multiplicam a lógica por cerca de 2,3 e derrubam a Fmax só para 136 MHz (o caminho de 4 rodadas é curto, porque cada rodada é só AND, XOR e fios). Como os ciclos caem de 45 para 12, o throughput sobe cerca de 2,5 vezes com eficiência quase igual à iterativa.
- **Desenrolada total:** 18 vezes a área da iterativa e Fmax de só 17,55 MHz, porque o caminho crítico atravessa as 44 rodadas. Tem a menor latência (57 ns), mas a pior eficiência: muita área para pouco ganho.
- **Pipeline:** a mesma lógica da desenrolada total, mais um registrador entre cada rodada. A Fmax volta a cerca de 204 MHz e a latência fica parecida com a da iterativa (215 ns). O throughput depois que o pipeline enche é cerca de 45 vezes o da iterativa, ao custo da maior área, da maior potência e de mais pinos. Tem a melhor eficiência.
- **Registradores do pipeline:** o Quartus fica com 7.920, menos que os cerca de 8.600 previstos, porque parte da janela de chave (k0 a k3) é repetida de um estágio para o outro e ele junta os registradores iguais.
- **Potência:** nas arquiteturas 1 a 3 ela é quase toda estática e de I/O (cerca de 170 mW). Só no pipeline a parte dinâmica pesa, porque milhares de registradores trocam de valor a cada ciclo.
