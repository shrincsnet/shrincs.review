#!/usr/bin/env sh
set -eu
REPO="${1:?usage: run_repro.sh <path-to-TF-PSA-Crypto-at-14681136>}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/inc/psa" "$TMP/inc/mbedtls/private" "$TMP/src"
cp "$REPO/drivers/builtin/src/psa_crypto_ecp.c" "$TMP/src/"

cat <<'H' > "$TMP/inc/tf_psa_crypto_common.h"
#ifndef TF_PSA_CRYPTO_COMMON_H
#define TF_PSA_CRYPTO_COMMON_H
#include <stddef.h>
#include <stdint.h>
#define MBEDTLS_PSA_CRYPTO_C 1
#define MBEDTLS_ECP_RESTARTABLE 1
#define MBEDTLS_PSA_BUILTIN_KEY_TYPE_ECC_KEY_PAIR_GENERATE 1
#define MBEDTLS_PRIVATE(m) m
#endif
H
cat <<'H' > "$TMP/inc/mbedtls/private/error_common.h"
#ifndef EC_H
#define EC_H
#define MBEDTLS_ERR_ERROR_CORRUPTION_DETECTED -0x006E
#endif
H
cat <<'H' > "$TMP/inc/mbedtls/private/ecdsa.h"
#ifndef ECDSA_H
#define ECDSA_H
#endif
H
cat <<'H' > "$TMP/inc/mbedtls/private/ecp.h"
#ifndef ECP_H
#define ECP_H
#include <stddef.h>
#include <stdint.h>
typedef enum {
    MBEDTLS_ECP_DP_NONE = 0,
    MBEDTLS_ECP_DP_SECP521R1,
    MBEDTLS_ECP_DP_CURVE25519,
    MBEDTLS_ECP_DP_CURVE448
} mbedtls_ecp_group_id;
typedef enum {
    MBEDTLS_ECP_TYPE_NONE = 0,
    MBEDTLS_ECP_TYPE_SHORT_WEIERSTRASS,
    MBEDTLS_ECP_TYPE_MONTGOMERY
} mbedtls_ecp_curve_type;
#define MBEDTLS_ERR_ECP_BAD_INPUT_DATA -0x4F80
#define MBEDTLS_ERR_ECP_BUFFER_TOO_SMALL -0x4F00
#define MBEDTLS_ERR_MPI_BUFFER_TOO_SMALL -0x0008
typedef struct { size_t nbits; mbedtls_ecp_group_id id; } mbedtls_ecp_group;
typedef struct { uint8_t be[128]; size_t nbytes; } mbedtls_mpi;
typedef struct { mbedtls_ecp_group grp; mbedtls_mpi d; } mbedtls_ecp_keypair;
void mbedtls_ecp_keypair_init(mbedtls_ecp_keypair *k);
void mbedtls_ecp_keypair_free(mbedtls_ecp_keypair *k);
int mbedtls_ecp_group_load(mbedtls_ecp_group *g, mbedtls_ecp_group_id id);
mbedtls_ecp_curve_type mbedtls_ecp_get_type(const mbedtls_ecp_group *g);
int mbedtls_ecp_gen_privkey(const mbedtls_ecp_group *g, mbedtls_mpi *d,
                            int (*f_rng)(void *, unsigned char *, size_t), void *p_rng);
int mbedtls_mpi_write_binary(const mbedtls_mpi *X, unsigned char *buf, size_t buflen);
int mbedtls_ecp_write_key_ext(const mbedtls_ecp_keypair *key, size_t *olen,
                              unsigned char *buf, size_t buflen);
#endif
H
cat <<'H' > "$TMP/inc/psa/crypto.h"
#ifndef PSA_CRYPTO_H
#define PSA_CRYPTO_H
#include <stddef.h>
#include <stdint.h>
typedef int32_t psa_status_t;
typedef uint16_t psa_key_type_t;
typedef uint8_t psa_ecc_family_t;
#define PSA_SUCCESS 0
#define PSA_ERROR_NOT_SUPPORTED -134
#define PSA_ERROR_INVALID_ARGUMENT -135
#define PSA_ERROR_BUFFER_TOO_SMALL -138
#define PSA_ERROR_CORRUPTION_DETECTED -151
#define PSA_ECC_FAMILY_SECP_R1 0x12
#define PSA_ECC_FAMILY_MONTGOMERY 0x41
#define PSA_KEY_TYPE_ECC_KEY_PAIR(f) ((psa_key_type_t)(0x7100 | (f)))
#define PSA_KEY_TYPE_ECC_GET_FAMILY(t) ((psa_ecc_family_t)((t) & 0xFF))
#define PSA_BITS_TO_BYTES(b) (((b) + 7) / 8)
typedef struct { psa_key_type_t type; size_t bits; } psa_key_attributes_t;
static inline psa_key_type_t psa_get_key_type(const psa_key_attributes_t *a) { return a->type; }
static inline size_t psa_get_key_bits(const psa_key_attributes_t *a) { return a->bits; }
#endif
H
cat <<'H' > "$TMP/inc/psa_crypto_core.h"
#ifndef PCC_H
#define PCC_H
#endif
H
cat <<'H' > "$TMP/inc/psa_crypto_ecp.h"
#ifndef PCE_H
#define PCE_H
#include <psa/crypto.h>
#include <mbedtls/private/ecp.h>
typedef struct {
    mbedtls_ecp_keypair ecp;
    uint32_t num_ops;
} mbedtls_psa_generate_key_iop_t;
psa_status_t mbedtls_psa_ecp_generate_key(
    const psa_key_attributes_t *attributes,
    uint8_t *key_buffer, size_t key_buffer_size, size_t *key_buffer_length);
psa_status_t mbedtls_psa_ecp_generate_key_iop_setup(
    mbedtls_psa_generate_key_iop_t *operation,
    const psa_key_attributes_t *attributes);
psa_status_t mbedtls_psa_ecp_generate_key_iop_complete(
    mbedtls_psa_generate_key_iop_t *operation,
    uint8_t *key_output, size_t key_output_size, size_t *key_len);
psa_status_t mbedtls_psa_ecp_generate_key_iop_abort(
    mbedtls_psa_generate_key_iop_t *operation);
#endif
H
cat <<'H' > "$TMP/inc/psa_crypto_random_impl.h"
#ifndef PCRI_H
#define PCRI_H
#include <stddef.h>
int mbedtls_psa_get_random(void *ctx, unsigned char *out, size_t len);
#define MBEDTLS_PSA_RANDOM_STATE NULL
#endif
H
cat <<'H' > "$TMP/inc/psa_util_internal.h"
#ifndef PUI_H
#define PUI_H
#include <psa/crypto.h>
#include <mbedtls/private/ecp.h>
mbedtls_ecp_group_id mbedtls_ecc_group_from_psa(psa_ecc_family_t family, size_t bits);
psa_status_t mbedtls_to_psa_error(int ret);
#endif
H
echo "/* empty */" > "$TMP/inc/constant_time_internal.h"
echo "/* empty */" > "$TMP/inc/mbedtls/platform.h"

cat <<'C' > "$TMP/src/repro_iop_keygen.c"
#include <stdio.h>
#include <string.h>
#include <stdint.h>
#include <psa/crypto.h>
#include <mbedtls/private/ecp.h>
#include "psa_crypto_ecp.h"
#include "psa_util_internal.h"
#include "psa_crypto_random_impl.h"

/* Deterministic xorshift64* PRNG for reproducible offline testing. */
static uint64_t rng_state = 0x9E3779B97F4A7C15ULL;
static uint8_t next_byte(void) {
    uint64_t x = rng_state;
    x ^= x >> 12; x ^= x << 25; x ^= x >> 27;
    rng_state = x;
    return (uint8_t)((x * 0x2545F4914F6CDD1DULL) >> 56);
}
static int fixed_p521_mode = 0;
int mbedtls_psa_get_random(void *ctx, unsigned char *out, size_t len) {
    (void)ctx;
    if (fixed_p521_mode) {
        for (size_t i = 0; i < len; i++) out[i] = (uint8_t)(0xA0 + (i & 0x1F));
        out[0] = 0x01;
        out[len - 1] = 0xEF;
        return 0;
    }
    for (size_t i = 0; i < len; i++) out[i] = next_byte();
    return 0;
}

mbedtls_ecp_group_id mbedtls_ecc_group_from_psa(psa_ecc_family_t f, size_t bits) {
    /* Exact match to drivers/builtin/src/psa_util_internal.c:218-280 */
    if (f == PSA_ECC_FAMILY_SECP_R1 && bits == 521) return MBEDTLS_ECP_DP_SECP521R1;
    if (f == PSA_ECC_FAMILY_MONTGOMERY && bits == 255) return MBEDTLS_ECP_DP_CURVE25519;
    if (f == PSA_ECC_FAMILY_MONTGOMERY && bits == 448) return MBEDTLS_ECP_DP_CURVE448;
    return MBEDTLS_ECP_DP_NONE;
}
psa_status_t mbedtls_to_psa_error(int ret) {
    if (ret == 0) return PSA_SUCCESS;
    if (ret == MBEDTLS_ERR_ECP_BUFFER_TOO_SMALL) return PSA_ERROR_BUFFER_TOO_SMALL;
    return PSA_ERROR_INVALID_ARGUMENT;
}
void mbedtls_ecp_keypair_init(mbedtls_ecp_keypair *k) { memset(k, 0, sizeof(*k)); }
void mbedtls_ecp_keypair_free(mbedtls_ecp_keypair *k) { memset(k, 0, sizeof(*k)); }
int mbedtls_ecp_group_load(mbedtls_ecp_group *g, mbedtls_ecp_group_id id) {
    g->id = id;
    /* Exact nbits from ecp_curves.c:3719 (254), 3781 (447), and P-521 (521) */
    if (id == MBEDTLS_ECP_DP_SECP521R1) { g->nbits = 521; return 0; }
    if (id == MBEDTLS_ECP_DP_CURVE25519) { g->nbits = 254; return 0; }
    if (id == MBEDTLS_ECP_DP_CURVE448) { g->nbits = 447; return 0; }
    return MBEDTLS_ERR_ECP_BAD_INPUT_DATA;
}
mbedtls_ecp_curve_type mbedtls_ecp_get_type(const mbedtls_ecp_group *g) {
    if (g->id == MBEDTLS_ECP_DP_SECP521R1) return MBEDTLS_ECP_TYPE_SHORT_WEIERSTRASS;
    if (g->id == MBEDTLS_ECP_DP_CURVE25519 || g->id == MBEDTLS_ECP_DP_CURVE448) return MBEDTLS_ECP_TYPE_MONTGOMERY;
    return MBEDTLS_ECP_TYPE_NONE;
}

/* Exact semantics of ecp.c:2904-2932 mbedtls_ecp_gen_privkey_mx & SW P-521 */
int mbedtls_ecp_gen_privkey(const mbedtls_ecp_group *g, mbedtls_mpi *d,
                            int (*f_rng)(void *, unsigned char *, size_t), void *p_rng) {
    size_t n = (g->nbits + 7) / 8;
    d->nbytes = n;
    f_rng(p_rng, d->be, n);
    if (g->id == MBEDTLS_ECP_DP_CURVE25519) {
        /* high_bit = 254: shift_r by 1 -> top bit 255 = 0; set bit 254 = 1; clear bits 0,1,2 */
        d->be[0] = (uint8_t)((d->be[0] & 0x3F) | 0x40);
        d->be[n - 1] &= (uint8_t)~0x07;
    } else if (g->id == MBEDTLS_ECP_DP_CURVE448) {
        /* high_bit = 447: set bit 447 = 1; clear bits 0,1 */
        d->be[0] |= 0x80;
        d->be[n - 1] &= (uint8_t)~0x03;
    } else if (g->id == MBEDTLS_ECP_DP_SECP521R1) {
        d->be[0] &= 0x01;
    }
    return 0;
}

/* Exact semantics of mbedtls_mpi_write_binary (big-endian, zero-padded on left to buflen) */
int mbedtls_mpi_write_binary(const mbedtls_mpi *X, unsigned char *buf, size_t buflen) {
    if (buflen < X->nbytes) return MBEDTLS_ERR_MPI_BUFFER_TOO_SMALL;
    size_t pad = buflen - X->nbytes;
    memset(buf, 0, pad);
    memcpy(buf + pad, X->be, X->nbytes);
    return 0;
}
/* Exact semantics of mbedtls_mpi_write_binary_le (little-endian, zero-padded on right to buflen) */
static int write_le(const mbedtls_mpi *X, unsigned char *buf, size_t buflen) {
    if (buflen < X->nbytes) return MBEDTLS_ERR_MPI_BUFFER_TOO_SMALL;
    for (size_t i = 0; i < X->nbytes; i++) buf[i] = X->be[X->nbytes - 1 - i];
    memset(buf + X->nbytes, 0, buflen - X->nbytes);
    return 0;
}
/* Exact match to ecp.c:3118-3148 mbedtls_ecp_write_key_ext */
int mbedtls_ecp_write_key_ext(const mbedtls_ecp_keypair *key, size_t *olen,
                              unsigned char *buf, size_t buflen) {
    size_t len = (key->grp.nbits + 7) / 8;
    if (len > buflen) { *olen = 0; return MBEDTLS_ERR_ECP_BUFFER_TOO_SMALL; }
    *olen = len;
    if (mbedtls_ecp_get_type(&key->grp) == MBEDTLS_ECP_TYPE_MONTGOMERY)
        return write_le(&key->d, buf, len);
    return mbedtls_mpi_write_binary(&key->d, buf, len);
}

/* Exact match to core/psa_crypto.c:8654-8657 -> ecp.c:3057-3096 (LE import + clamp) -> write_key_ext */
static void psa_import_mont(mbedtls_ecp_group_id id, const uint8_t *in, size_t len, uint8_t *out) {
    /* mbedtls_mpi_read_binary_le followed by RFC 7748 clamping, then LE export */
    memcpy(out, in, len);
    if (id == MBEDTLS_ECP_DP_CURVE25519) {
        out[0] &= (uint8_t)~0x07;
        out[31] = (uint8_t)((out[31] & 0x3F) | 0x40);
    } else if (id == MBEDTLS_ECP_DP_CURVE448) {
        out[0] &= (uint8_t)~0x03;
        out[55] |= 0x80;
    }
}

int main(void) {
    /* Part 1: P-521 buffer sizing & right-alignment (verbatim mbedtls_psa_ecp_generate_key_iop_complete) */
    fixed_p521_mode = 1;
    psa_key_attributes_t attr_p521 = { PSA_KEY_TYPE_ECC_KEY_PAIR(PSA_ECC_FAMILY_SECP_R1), 521 };
    size_t sizes[] = { 65, 66, 67, 100, 132 };
    for (size_t s = 0; s < sizeof(sizes)/sizeof(sizes[0]); s++) {
        size_t sz = sizes[s];
        uint8_t iop_buf[160], sync_buf[160];
        memset(iop_buf, 0xCC, sizeof(iop_buf));
        memset(sync_buf, 0xCC, sizeof(sync_buf));
        size_t iop_len = 999, sync_len = 999;

        mbedtls_psa_generate_key_iop_t op = {0};
        mbedtls_psa_ecp_generate_key_iop_setup(&op, &attr_p521);
        psa_status_t st_i = mbedtls_psa_ecp_generate_key_iop_complete(&op, iop_buf, sz, &iop_len);
        mbedtls_psa_ecp_generate_key_iop_abort(&op);

        psa_status_t st_s = mbedtls_psa_ecp_generate_key(&attr_p521, sync_buf, sz, &sync_len);

        int lead_zeros = 0;
        if (st_i == PSA_SUCCESS) while (lead_zeros < (int)iop_len && iop_buf[lead_zeros] == 0) lead_zeros++;
        int prefix_eq = (st_i == PSA_SUCCESS && st_s == PSA_SUCCESS && memcmp(iop_buf, sync_buf, iop_len) == 0);
        printf("p521 sz=%3zu | iop(st=%4d len=%2zu b0=0x%02x b65=0x%02x b_end=0x%02x lead0_in_len=%2d) | sync(st=%4d len=%2zu b0=0x%02x b65=0x%02x) | prefix_eq=%d\n",
               sz, st_i, iop_len, iop_buf[0], iop_buf[65], iop_buf[sz-1], lead_zeros,
               st_s, sync_len, sync_buf[0], sync_buf[65], prefix_eq);
    }

    /* Part 2: Montgomery Curve25519 & Curve448 via core/psa_crypto.c:8639-8657 path (10000 keys each) */
    fixed_p521_mode = 0;
    const int N = 10000;
    /* Curve25519 */
    {
        psa_key_attributes_t a255 = { PSA_KEY_TYPE_ECC_KEY_PAIR(PSA_ECC_FAMILY_MONTGOMERY), 255 };
        uint8_t iop_or[32] = {0}, iop_and[32]; memset(iop_and, 0xFF, 32);
        uint8_t syn_or[32] = {0}, syn_and[32]; memset(syn_and, 0xFF, 32);
        int bad_cnt = 0;
        for (int i = 0; i < N; i++) {
            uint8_t key_data[67] = {0}, imp[32]; size_t klen = 0;
            mbedtls_psa_generate_key_iop_t op = {0};
            mbedtls_psa_ecp_generate_key_iop_setup(&op, &a255);
            mbedtls_psa_ecp_generate_key_iop_complete(&op, key_data, sizeof(key_data), &klen);
            mbedtls_psa_ecp_generate_key_iop_abort(&op);
            /* core/psa_crypto.c:8655 slice */
            psa_import_mont(MBEDTLS_ECP_DP_CURVE25519, key_data + (sizeof(key_data) - klen), klen, imp);
            if ((imp[0] & 0xC0) == 0x40 && (imp[31] & 0x07) == 0x00) bad_cnt++;
            for (int j = 0; j < 32; j++) { iop_or[j] |= imp[j]; iop_and[j] &= imp[j]; }

            uint8_t sb[67] = {0}; size_t slen = 0;
            mbedtls_psa_ecp_generate_key(&a255, sb, sizeof(sb), &slen);
            psa_import_mont(MBEDTLS_ECP_DP_CURVE25519, sb, slen, imp);
            for (int j = 0; j < 32; j++) { syn_or[j] |= imp[j]; syn_and[j] &= imp[j]; }
        }
        int iop_vary = 0, syn_vary = 0;
        for (int j = 0; j < 32; j++) {
            iop_vary += __builtin_popcount(iop_or[j] ^ iop_and[j]);
            syn_vary += __builtin_popcount(syn_or[j] ^ syn_and[j]);
        }
        printf("x25519 N=%d double_clamped=%d/%d iop_b0_and=0x%02x iop_b0_or=0x%02x iop_b31_and=0x%02x iop_b31_or=0x%02x iop_varying_bits=%d sync_varying_bits=%d\n",
               N, bad_cnt, N, iop_and[0], iop_or[0], iop_and[31], iop_or[31], iop_vary, syn_vary);
    }
    /* Curve448 */
    {
        psa_key_attributes_t a448 = { PSA_KEY_TYPE_ECC_KEY_PAIR(PSA_ECC_FAMILY_MONTGOMERY), 448 };
        uint8_t iop_or[56] = {0}, iop_and[56]; memset(iop_and, 0xFF, 56);
        uint8_t syn_or[56] = {0}, syn_and[56]; memset(syn_and, 0xFF, 56);
        int bad_cnt = 0;
        for (int i = 0; i < N; i++) {
            uint8_t key_data[67] = {0}, imp[56]; size_t klen = 0;
            mbedtls_psa_generate_key_iop_t op = {0};
            mbedtls_psa_ecp_generate_key_iop_setup(&op, &a448);
            mbedtls_psa_ecp_generate_key_iop_complete(&op, key_data, sizeof(key_data), &klen);
            mbedtls_psa_ecp_generate_key_iop_abort(&op);
            psa_import_mont(MBEDTLS_ECP_DP_CURVE448, key_data + (sizeof(key_data) - klen), klen, imp);
            if ((imp[0] & 0x80) == 0x80 && (imp[55] & 0x03) == 0x00) bad_cnt++;
            for (int j = 0; j < 56; j++) { iop_or[j] |= imp[j]; iop_and[j] &= imp[j]; }

            uint8_t sb[67] = {0}; size_t slen = 0;
            mbedtls_psa_ecp_generate_key(&a448, sb, sizeof(sb), &slen);
            psa_import_mont(MBEDTLS_ECP_DP_CURVE448, sb, slen, imp);
            for (int j = 0; j < 56; j++) { syn_or[j] |= imp[j]; syn_and[j] &= imp[j]; }
        }
        int iop_vary = 0, syn_vary = 0;
        for (int j = 0; j < 56; j++) {
            iop_vary += __builtin_popcount(iop_or[j] ^ iop_and[j]);
            syn_vary += __builtin_popcount(syn_or[j] ^ syn_and[j]);
        }
        printf("x448   N=%d double_clamped=%d/%d iop_b0_and=0x%02x iop_b0_or=0x%02x iop_b55_and=0x%02x iop_b55_or=0x%02x iop_varying_bits=%d sync_varying_bits=%d\n",
               N, bad_cnt, N, iop_and[0], iop_or[0], iop_and[55], iop_or[55], iop_vary, syn_vary);
    }
    return 0;
}
C
cd "$TMP"
gcc -O2 -Wall -Wextra -Iinc src/psa_crypto_ecp.c src/repro_iop_keygen.c -o repro
./repro
