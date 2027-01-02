/* Family B, shrincs-c (pinned 345b0a64): local test for the open question raised by FND-003437
 * and left unresolved in GRV-022119:
 *
 *   shrincs_verify_stateful reads its local array `sf` without writing it when the WOTS+C sum
 *   check fails. Does an earlier shrincs_verify call leave bytes there, and can those bytes be
 *   the first 16 bytes of the earlier (rejected) stateless-length input?
 *
 * The library sources are compiled unmodified. This file calls only functions declared in the
 * library's own include/ folder. Everything runs locally on keys generated here.
 *
 * Sequence per leaf q:
 *   1. make a key from a fixed seed, sign message m1 at leaf q, check that it verifies;
 *   2. P := the WOTS+C public key of leaf q, recomputed from that signature with the library's own
 *      public recovery function (the same call uxmss_pk_from_sig makes);
 *   3. pick a different message m2 for which the same signature bytes fail the sum check;
 *   4. control A: shrincs_verify(m2, sig)                         (nothing placed first)
 *      control B: shrincs_verify(x, S') then shrincs_verify(m2, sig), S' = stateless-length input
 *                 whose first 16 bytes are P with one bit changed
 *      test:      shrincs_verify(x, S)  then shrincs_verify(m2, sig), S  = stateless-length input
 *                 whose first 16 bytes are P
 *   The two calls of each pair are consecutive statements of one function.
 *
 * Output: one line per leaf with the six return values, then a total.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "shrincs.h"

#define GUARD 4096

static PublicKey pk;
static SecretKey sk;
static State st;

/* The two calls under test, back to back, from one frame. noinline keeps the frame fixed. */
static void __attribute__((noinline)) pair(const uint8_t *m_a, uint32_t ml_a, const uint8_t *s_a, uint32_t sl_a,
                                           const uint8_t *m_b, uint32_t ml_b, const uint8_t *s_b, uint32_t sl_b,
                                           uint32_t *r_a, uint32_t *r_b)
{
    uint32_t a = shrincs_verify(m_a, ml_a, s_a, sl_a, &pk);
    uint32_t b = shrincs_verify(m_b, ml_b, s_b, sl_b, &pk);
    *r_a = a;
    *r_b = b;
}

static void __attribute__((noinline)) single(const uint8_t *m, uint32_t ml, const uint8_t *s, uint32_t sl, uint32_t *r)
{
    *r = shrincs_verify(m, ml, s, sl, &pk);
}

static uint32_t recover_leaf_key(const uint8_t *sig, const uint8_t *m, uint32_t ml, uint32_t q, uint8_t *out)
{
    /* same preparation as shrincs_verify_stateful (src/shrincs.c L188-L195) and uxmss_pk_from_sig (src/uxmss.c L73-L75) */
    uint8_t adrs[32] = {0};
    SHA256_CTX hc;
    SHA256_Init(&hc);
    sha256_add_to_ctx(&hc, pk.seed, N);
    sha256_add_to_ctx(&hc, adrs, 32);
    sha256_add_to_ctx(&hc, adrs, 16);
    setLayerAddress(adrs, 0);
    setTreeAddress(adrs, 0, 0);
    return wots_pk_from_sig(sig + N, m, ml, pk.root, &hc, adrs, q, 1, 0, out);
}

int main(int argc, char **argv)
{
    uint8_t seed[48];
    for (int i = 0; i < 48; i++) seed[i] = (uint8_t)(0xA0 + i);
    shrincs_restore(seed, &pk, &sk, &st);

    static const uint32_t qs_all[] = {1, 2, 3, 7, 20, HSF - 1};
    uint32_t n_q = (uint32_t)(sizeof qs_all / sizeof qs_all[0]);
    if (argc > 1) n_q = (uint32_t)atoi(argv[1]) < n_q ? (uint32_t)atoi(argv[1]) : n_q;

    printf("params: N=%u W=%u L=%u SWN=%u HSF=%u MAX_SF_SIZE=%u SL_SIZE=%u\n", N, W, L, SWN, HSF, MAX_SF_SIZE, SL_SIZE);
    unsigned accepted = 0, controls_accepted = 0, cases = 0;

    for (uint32_t k = 0; k < n_q; k++) {
        uint32_t q = qs_all[k];
        uint8_t m1[32], m2[32], mx[4] = {1, 2, 3, 4};
        for (int i = 0; i < 32; i++) m1[i] = (uint8_t)(q + i);

        uint32_t sig_len = N + WOTS_SIGN_LEN + q * N;
        uint8_t *sig = calloc(MAX_SF_SIZE + GUARD, 1);
        st.q = q - 1; st.valid = 1;
        if (!shrincs_sign_stateful(m1, sizeof m1, &sk, &st, sig)) { printf("q=%u sign failed\n", q); return 2; }

        uint32_t r_valid; single(m1, sizeof m1, sig, sig_len, &r_valid);

        uint8_t P[N];
        uint32_t ok = recover_leaf_key(sig, m1, sizeof m1, q, P);

        /* a second message for which the unchanged signature bytes fail the sum check */
        uint8_t scratch[N]; uint32_t tries = 0, sum_ok = 1;
        do {
            for (int i = 0; i < 32; i++) m2[i] = (uint8_t)(0x55 ^ (q + i + 31 * tries));
            sum_ok = recover_leaf_key(sig, m2, sizeof m2, q, scratch);
            tries++;
        } while (sum_ok && tries < 1000);

        uint8_t *S = calloc(SL_SIZE + GUARD, 1), *S2 = calloc(SL_SIZE + GUARD, 1);
        memcpy(S, P, N);
        memcpy(S2, P, N); S2[0] ^= 1;

        uint32_t c_a, c_b1, c_b2, t1, t2;
        single(m2, sizeof m2, sig, sig_len, &c_a);
        pair(mx, sizeof mx, S2, SL_SIZE, m2, sizeof m2, sig, sig_len, &c_b1, &c_b2);
        pair(mx, sizeof mx, S, SL_SIZE, m2, sizeof m2, sig, sig_len, &t1, &t2);

        printf("q=%-3u sig_len=%-4u valid_sig_verifies=%u leaf_key_recovered=%u sumcheck_passes_for_m2=%u | "
               "controlA(m2 alone)=%u | controlB(first call,second call)=(%u,%u) | test(first call,second call)=(%u,%u)\n",
               q, sig_len, r_valid, ok, sum_ok, c_a, c_b1, c_b2, t1, t2);
        cases++;
        accepted += t2 ? 1 : 0;
        controls_accepted += (c_a ? 1 : 0) + (c_b2 ? 1 : 0);
        free(sig); free(S); free(S2);
    }
    printf("RESULT cases=%u second_call_accepted_for_m2=%u controls_accepted=%u\n", cases, accepted, controls_accepted);
    return 0;
}
