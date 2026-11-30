/*
 * Gerador de golden vectors - SIMON-64/128
 * Modelo de referencia: Apendice B da Especificacao do Trabalho Unificado
 * (funcoes copiadas sem alteracao; so o main() foi adicionado).
 *
 * Compilar:  gcc -O2 -o simon_golden simon_golden.c
 * Executar:  ./simon_golden > golden_vectors.txt
 *
 * Formato de cada linha:  CHAVE(128 bits)  PLAINTEXT(64 bits)  CIPHERTEXT(64 bits)
 *   CHAVE     = k[3] k[2] k[1] k[0]   (master_key[127:0])
 *   PLAINTEXT = x y                   (x = bits 63..32, y = bits 31..0)
 * Tambem gera "round1_vectors.txt" (entrada e saida da 1a rodada) para o
 * testbench da rodada isolada (Fase 2).
 */
#include <stdio.h>
#include <stdint.h>

#define SIMON_C 0xFFFFFFFCu
#define SIMON_Z3 0xFC2CE51207A635DBULL

typedef struct {
    uint32_t k[4];
} simon64_128_key_t;

static uint32_t rotr32(uint32_t x, unsigned int n){
    return (x >> n) | (x << (32 - n));
}

uint32_t simon64_128_next_round_key(simon64_128_key_t *key, int round) {
    uint32_t round_key = key->k[0];
    uint32_t temp = rotr32(key->k[3], 3);
    uint32_t new_key = key->k[0] ^ temp ^ key->k[1] ^ rotr32(temp ^ key->k[1], 1);
    new_key ^= SIMON_C;
    new_key ^= (uint32_t)((SIMON_Z3 >> round) & 0x1ULL);
    key->k[0] = key->k[1];
    key->k[1] = key->k[2];
    key->k[2] = key->k[3];
    key->k[3] = new_key;
    return round_key;
}

static uint32_t rotl32(uint32_t x, unsigned int n) {
    return (x << n) | (x >> (32 - n));
}

uint32_t simon64_128_f(uint32_t x){
    return (rotl32(x, 1) & rotl32(x, 8)) ^ rotl32(x, 2);
}

void simon64_128_encrypt(uint32_t *x, uint32_t *y, simon64_128_key_t key){
    for (int round = 0; round < 44; round++) {
        uint32_t round_key = simon64_128_next_round_key(&key, round);
        uint32_t new_x = *y ^ simon64_128_f(*x) ^ round_key;
        uint32_t new_y = *x;
        *x = new_x;
        *y = new_y;
    }
}

/* ---------------- gerador de vetores ---------------- */

#define NV 12
int main(void){
    /* k3 k2 k1 k0 | x y */
    uint32_t v[NV][6] = {
        /* 0: vetor oficial do artigo do SIMON (Beaulieu et al., 2013) */
        {0x1b1a1918u, 0x13121110u, 0x0b0a0908u, 0x03020100u, 0x656b696cu, 0x20646e75u},
        /* 1: entrada toda em zero */
        {0x1b1a1918u, 0x13121110u, 0x0b0a0908u, 0x03020100u, 0x00000000u, 0x00000000u},
        /* 2: chave toda em zero */
        {0x00000000u, 0x00000000u, 0x00000000u, 0x00000000u, 0x656b696cu, 0x20646e75u},
        /* 3: chave e entrada em zero */
        {0x00000000u, 0x00000000u, 0x00000000u, 0x00000000u, 0x00000000u, 0x00000000u},
        /* 4: tudo em um */
        {0xFFFFFFFFu, 0xFFFFFFFFu, 0xFFFFFFFFu, 0xFFFFFFFFu, 0xFFFFFFFFu, 0xFFFFFFFFu},
        /* 5: padroes alternados */
        {0xAAAAAAAAu, 0xAAAAAAAAu, 0xAAAAAAAAu, 0xAAAAAAAAu, 0x55555555u, 0x55555555u},
        /* 6: padroes alternados (invertido) */
        {0x55555555u, 0x55555555u, 0x55555555u, 0x55555555u, 0xAAAAAAAAu, 0xAAAAAAAAu},
        /* 7..9: valores aleatorios */
        {0x75432777u, 0xCD305E6Au, 0x25DBFAC1u, 0x4B5C952Cu, 0x84DE0E9Bu, 0xE2AA733Eu},
        {0xEA0F8185u, 0xF2D08520u, 0xA63075FFu, 0x81CF8B52u, 0x207DB289u, 0x67549A54u},
        {0x436C41A3u, 0x34003AA6u, 0xB20611CDu, 0x6EDA88C8u, 0x4B8F9587u, 0xE27C553Au},
        /* 10: chave zero, plaintext tudo em um (SIMON_ZERO_KEY_ONE_PLAIN do professor) */
        {0x00000000u, 0x00000000u, 0x00000000u, 0x00000000u, 0xFFFFFFFFu, 0xFFFFFFFFu},
        /* 11: chave tudo em um, plaintext zero (SIMON_ONE_KEY_ZERO_PLAIN do professor) */
        {0xFFFFFFFFu, 0xFFFFFFFFu, 0xFFFFFFFFu, 0xFFFFFFFFu, 0x00000000u, 0x00000000u},
    };

    FILE *r1 = fopen("round1_vectors.txt", "w");
    for (int i = 0; i < NV; i++){
        simon64_128_key_t key = {{v[i][3], v[i][2], v[i][1], v[i][0]}};
        uint32_t x = v[i][4], y = v[i][5];

        /* 1a rodada isolada: entrada (x, y, round key = k[0]) -> saida */
        uint32_t nx = y ^ simon64_128_f(x) ^ key.k[0];
        fprintf(r1, "%08X%08X %08X %08X%08X\n", x, y, key.k[0], nx, x);

        simon64_128_encrypt(&x, &y, key);
        printf("%08X%08X%08X%08X %08X%08X %08X%08X\n",
               v[i][0], v[i][1], v[i][2], v[i][3], v[i][4], v[i][5], x, y);
    }
    fclose(r1);
    return 0;
}
