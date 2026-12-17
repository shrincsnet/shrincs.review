#!/usr/bin/env sh
set -eu
REPO="${1:?usage: run_repro.sh <path-to-TF-PSA-Crypto-at-14681136>}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/inc/mbedtls/private" "$TMP/src"
cp "$REPO/drivers/builtin/src/bignum_mod.c" "$TMP/src/"
cp "$REPO/drivers/builtin/src/bignum_mod.h" "$TMP/inc/"
cp "$REPO/drivers/builtin/src/bignum_mod_raw.h" "$TMP/inc/"
cp "$REPO/drivers/builtin/src/bignum_core.h" "$TMP/inc/"

cat <<'H' > "$TMP/inc/tf_psa_crypto_common.h"
#ifndef TF_PSA_CRYPTO_COMMON_H
#define TF_PSA_CRYPTO_COMMON_H
#include <stddef.h>
#include <stdint.h>
#define MBEDTLS_BIGNUM_C 1
#define MBEDTLS_ECP_WITH_MPI_UINT 1
#define MBEDTLS_PRIVATE(m) m
#define MBEDTLS_STATIC_TESTABLE
#define MBEDTLS_MPI_CHK(f) do { if ((ret = (f)) != 0) goto cleanup; } while (0)
#endif
H
cat <<'H' > "$TMP/inc/mbedtls/platform_util.h"
#ifndef PU_H
#define PU_H
#include <stddef.h>
void mbedtls_platform_zeroize(void *buf, size_t len);
void mbedtls_zeroize_and_free(void *buf, size_t len);
#endif
H
cat <<'H' > "$TMP/inc/mbedtls/private/error_common.h"
#ifndef EC_H
#define EC_H
#define MBEDTLS_ERR_ERROR_CORRUPTION_DETECTED -0x006E
#endif
H
cat <<'H' > "$TMP/inc/mbedtls/private/bignum.h"
#ifndef BN_H
#define BN_H
#include <stdint.h>
#include <stddef.h>
typedef uint64_t mbedtls_mpi_uint;
typedef int64_t mbedtls_mpi_sint;
typedef unsigned __int128 mbedtls_t_udbl;
#define MBEDTLS_ERR_MPI_BAD_INPUT_DATA -0x0004
#define MBEDTLS_ERR_MPI_BUFFER_TOO_SMALL -0x0008
#define MBEDTLS_ERR_MPI_ALLOC_FAILED -0x0010
#define MBEDTLS_ERR_MPI_NOT_ACCEPTABLE -0x000E
#define MBEDTLS_MPI_MAX_LIMBS 10000
typedef struct { size_t n; int s; mbedtls_mpi_uint *p; } mbedtls_mpi;
void mbedtls_mpi_init(mbedtls_mpi *X);
void mbedtls_mpi_free(mbedtls_mpi *X);
int mbedtls_mpi_grow(mbedtls_mpi *X, size_t nblimbs);
int mbedtls_mpi_lset(mbedtls_mpi *X, mbedtls_mpi_sint z);
#endif
H
cat <<'H' > "$TMP/inc/mbedtls/platform.h"
#ifndef PL_H
#define PL_H
#include <stddef.h>
void *mbedtls_calloc(size_t n, size_t sz);
void mbedtls_free(void *ptr);
#endif
H
cat <<'H' > "$TMP/inc/constant_time_internal.h"
#ifndef CT_H
#define CT_H
#include <stdint.h>
typedef uint64_t mbedtls_ct_condition_t;
static inline mbedtls_ct_condition_t mbedtls_ct_bool(uint64_t x) { return x ? ~0ULL : 0ULL; }
#endif
H
cat <<'H' > "$TMP/inc/mbedtls/build_info.h"
#include "tf_psa_crypto_common.h"
H
cat <<'C' > "$TMP/src/repro_mod_mul_zeroize.c"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "tf_psa_crypto_common.h"
#include "mbedtls/platform.h"
#include "mbedtls/platform_util.h"
#include "bignum_core.h"
#include "bignum_mod.h"
#include "bignum_mod_raw.h"

/* Track the last freed buffer contents BEFORE calling free(). */
typedef struct { void *ptr; size_t bytes; int active; } AllocRec;
static AllocRec recs[32];
static int n_recs = 0;
static int free_calls = 0;
static int zeroize_free_calls = 0;
static int last_free_nonzero = -1;
static size_t last_free_bytes = 0;
static uint8_t last_free_snap[512];

void mbedtls_platform_zeroize(void *buf, size_t len) {
    volatile uint8_t *p = (volatile uint8_t *)buf;
    while (len--) *p++ = 0;
}
void *mbedtls_calloc(size_t n, size_t sz) {
    void *p = calloc(n, sz);
    if (p && n_recs < 32) {
        recs[n_recs++] = (AllocRec){ p, n * sz, 1 };
    }
    return p;
}
void mbedtls_free(void *ptr) {
    if (!ptr) return;
    free_calls++;
    for (int i = n_recs - 1; i >= 0; i--) {
        if (recs[i].active && recs[i].ptr == ptr) {
            size_t b = recs[i].bytes;
            int nz = 0;
            uint8_t *u = (uint8_t *)ptr;
            for (size_t j = 0; j < b; j++) if (u[j] != 0) nz++;
            last_free_nonzero = nz;
            last_free_bytes = b;
            size_t cp = b < sizeof(last_free_snap) ? b : sizeof(last_free_snap);
            memcpy(last_free_snap, ptr, cp);
            recs[i].active = 0;
            break;
        }
    }
    free(ptr);
}
void mbedtls_zeroize_and_free(void *ptr, size_t len) {
    zeroize_free_calls++;
    if (ptr && len) mbedtls_platform_zeroize(ptr, len);
    mbedtls_free(ptr);
}

/* Minimal stubs for unused bignum_mod.c helpers + realistic mod_raw_mul. */
int mbedtls_mpi_grow(mbedtls_mpi *X, size_t n) { X->p = mbedtls_calloc(n, 8); X->n = n; X->s = 1; return X->p ? 0 : -0x10; }
int mbedtls_mpi_mod_raw_random(mbedtls_mpi_uint *X, mbedtls_mpi_uint m, const mbedtls_mpi_mod_modulus *N, int (*f)(void*,unsigned char*,size_t), void *p) { (void)X;(void)m;(void)N;(void)f;(void)p; return 0; }
void mbedtls_mpi_init(mbedtls_mpi *X) { memset(X, 0, sizeof(*X)); }
void mbedtls_mpi_free(mbedtls_mpi *X) { if (X->p) mbedtls_zeroize_and_free(X->p, X->n * sizeof(mbedtls_mpi_uint)); memset(X, 0, sizeof(*X)); }
size_t mbedtls_mpi_core_bitlen(const mbedtls_mpi_uint *X, size_t n) {
    while (n > 0 && X[n-1] == 0) n--;
    if (n == 0) return 0;
    return (n - 1) * 64 + (64 - (size_t)__builtin_clzll(X[n-1]));
}
mbedtls_ct_condition_t mbedtls_mpi_core_lt_ct(const mbedtls_mpi_uint *A, const mbedtls_mpi_uint *B, size_t n) {
    for (size_t i = n; i-- > 0;) { if (A[i] != B[i]) return A[i] < B[i] ? ~0ULL : 0ULL; }
    return 0;
}
mbedtls_mpi_uint mbedtls_mpi_core_montmul_init(const mbedtls_mpi_uint *N) { (void)N; return 1; }
int mbedtls_mpi_core_get_mont_r2_unsafe(mbedtls_mpi *rr, const mbedtls_mpi *N) {
    rr->p = mbedtls_calloc(N->n, sizeof(mbedtls_mpi_uint));
    rr->n = N->n; rr->s = 1;
    for (size_t i = 0; i < N->n; i++) rr->p[i] = 0xAA00000000000001ULL + i;
    return 0;
}
mbedtls_ct_condition_t mbedtls_mpi_core_check_zero_ct(const mbedtls_mpi_uint *A, size_t n) {
    mbedtls_mpi_uint v = 0; for (size_t i = 0; i < n; i++) v |= A[i]; return mbedtls_ct_bool(v);
}
size_t mbedtls_mpi_mod_raw_inv_prime_working_limbs(size_t n) { return 3 * n; }
void mbedtls_mpi_mod_raw_inv_prime(mbedtls_mpi_uint *X, const mbedtls_mpi_uint *A, const mbedtls_mpi_uint *N, size_t n, const mbedtls_mpi_uint *rr, mbedtls_mpi_uint *T) {
    (void)A; (void)N; (void)rr;
    memset(T, 0x5A, 3 * n * sizeof(mbedtls_mpi_uint));
    memset(X, 0x11, n * sizeof(mbedtls_mpi_uint));
}
void mbedtls_mpi_core_to_mont_rep(mbedtls_mpi_uint *X, const mbedtls_mpi_uint *A, const mbedtls_mpi_uint *N, size_t n, mbedtls_mpi_uint mm, const mbedtls_mpi_uint *rr, mbedtls_mpi_uint *T) { (void)N;(void)mm;(void)rr; memcpy(X, A, n*8); memset(T, 0x33, (2*n+1)*8); }
void mbedtls_mpi_core_from_mont_rep(mbedtls_mpi_uint *X, const mbedtls_mpi_uint *A, const mbedtls_mpi_uint *N, size_t n, mbedtls_mpi_uint mm, mbedtls_mpi_uint *T) { (void)N;(void)mm; memcpy(X, A, n*8); memset(T, 0x44, (2*n+1)*8); }
int mbedtls_mpi_core_random(mbedtls_mpi_uint *X, mbedtls_mpi_uint min, const mbedtls_mpi_uint *N, size_t n, int (*f_rng)(void*,unsigned char*,size_t), void *p_rng) { (void)X;(void)min;(void)N;(void)n;(void)f_rng;(void)p_rng; return 0; }
void mbedtls_mpi_core_cond_assign(mbedtls_mpi_uint *X, const mbedtls_mpi_uint *A, size_t n, mbedtls_ct_condition_t c) { if (c) memcpy(X, A, n*8); }
void mbedtls_mpi_core_cond_swap(mbedtls_mpi_uint *X, mbedtls_mpi_uint *Y, size_t n, mbedtls_ct_condition_t c) { (void)X;(void)Y;(void)n;(void)c; }
void mbedtls_mpi_mod_raw_cond_assign(mbedtls_mpi_uint *X, const mbedtls_mpi_uint *A, const mbedtls_mpi_mod_modulus *N, unsigned char c) { if (c) memcpy(X, A, N->limbs*8); }
void mbedtls_mpi_mod_raw_cond_swap(mbedtls_mpi_uint *X, mbedtls_mpi_uint *Y, const mbedtls_mpi_mod_modulus *N, unsigned char c) { (void)X;(void)Y;(void)N;(void)c; }
void mbedtls_mpi_mod_raw_sub(mbedtls_mpi_uint *X, const mbedtls_mpi_uint *A, const mbedtls_mpi_uint *B, const mbedtls_mpi_mod_modulus *N) { (void)X;(void)A;(void)B;(void)N; }
void mbedtls_mpi_mod_raw_add(mbedtls_mpi_uint *X, const mbedtls_mpi_uint *A, const mbedtls_mpi_uint *B, const mbedtls_mpi_mod_modulus *N) { (void)X;(void)A;(void)B;(void)N; }
int mbedtls_mpi_mod_raw_read(mbedtls_mpi_uint *X, const mbedtls_mpi_mod_modulus *N, const unsigned char *in, size_t len, mbedtls_mpi_mod_ext_rep r) { (void)X;(void)N;(void)in;(void)len;(void)r; return 0; }
int mbedtls_mpi_mod_raw_write(const mbedtls_mpi_uint *A, const mbedtls_mpi_mod_modulus *N, unsigned char *out, size_t len, mbedtls_mpi_mod_ext_rep r) { (void)A;(void)N;(void)out;(void)len;(void)r; return 0; }
int mbedtls_mpi_mod_raw_to_mont_rep(mbedtls_mpi_uint *X, const mbedtls_mpi_mod_modulus *N) { (void)X;(void)N; return 0; }
int mbedtls_mpi_mod_raw_from_mont_rep(mbedtls_mpi_uint *X, const mbedtls_mpi_mod_modulus *N) { (void)X;(void)N; return 0; }
int mbedtls_mpi_mod_raw_canonical_to_modulus_rep(mbedtls_mpi_uint *X, const mbedtls_mpi_mod_modulus *N) { (void)X;(void)N; return 0; }
int mbedtls_mpi_mod_raw_modulus_to_canonical_rep(mbedtls_mpi_uint *X, const mbedtls_mpi_mod_modulus *N) { (void)X;(void)N; return 0; }
void mbedtls_mpi_mod_raw_fix_quasi_reduction(mbedtls_mpi_uint *X, const mbedtls_mpi_mod_modulus *N) { (void)X;(void)N; }
int mbedtls_mpi_core_write_be(const mbedtls_mpi_uint *X, size_t n, unsigned char *o, size_t l) { (void)X;(void)n;(void)o;(void)l; return 0; }
int mbedtls_mpi_core_write_le(const mbedtls_mpi_uint *X, size_t n, unsigned char *o, size_t l) { (void)X;(void)n;(void)o;(void)l; return 0; }
int mbedtls_mpi_core_read_be(mbedtls_mpi_uint *X, size_t n, const unsigned char *i, size_t l) { (void)X;(void)n;(void)i;(void)l; return 0; }
int mbedtls_mpi_core_read_le(mbedtls_mpi_uint *X, size_t n, const unsigned char *i, size_t l) { (void)X;(void)n;(void)i;(void)l; return 0; }

/* Mirror bignum_mod_raw.c:127-141 OPT_RED & MONT behavior: writes secret intermediates/product into T, then X = T[0..N->limbs-1]. */
void mbedtls_mpi_mod_raw_mul(mbedtls_mpi_uint *X, const mbedtls_mpi_uint *A, const mbedtls_mpi_uint *B, const mbedtls_mpi_mod_modulus *N, mbedtls_mpi_uint *T) {
    size_t n = N->limbs;
    for (size_t i = 0; i < n; i++) {
        T[i] = A[i] ^ B[i]; /* reduced secret product written to T[0..n-1] */
        T[n + i] = 0xDEADBEEF00000000ULL | i; /* unreduced/carry upper scratch */
    }
    T[2 * n] = 0xCAFEBABE12345678ULL;
    memcpy(X, T, n * sizeof(mbedtls_mpi_uint));
}

static int dummy_modp(mbedtls_mpi_uint *X, size_t n) { (void)X;(void)n; return 0; }

int main(void) {
    /* P-521 = 9 x 64-bit limbs = 72 bytes; T = (2*9 + 1)*8 = 152 bytes */
    mbedtls_mpi_uint p521[9];
    for (int i = 0; i < 8; i++) p521[i] = ~0ULL;
    p521[8] = 0x1FFULL;

    mbedtls_mpi_uint a[9], b[9], x[9];
    for (int i = 0; i < 8; i++) { a[i] = 0x1122334455667780ULL + i; b[i] = 0x00000000000000FFULL; }
    a[8] = 0x155ULL; b[8] = 0x0AAULL;
    memset(x, 0, sizeof(x));

    /* Case 1: mbedtls_mpi_mod_mul (OPT_RED, P-521) */
    mbedtls_mpi_mod_modulus Nopt;
    mbedtls_mpi_mod_modulus_init(&Nopt);
    mbedtls_mpi_mod_optred_modulus_setup(&Nopt, p521, 9, dummy_modp);
    mbedtls_mpi_mod_residue rX, rA, rB;
    mbedtls_mpi_mod_residue_setup(&rA, &Nopt, a, 9);
    mbedtls_mpi_mod_residue_setup(&rB, &Nopt, b, 9);
    mbedtls_mpi_mod_residue_setup(&rX, &Nopt, x, 9);
    free_calls = zeroize_free_calls = 0;
    int rc = mbedtls_mpi_mod_mul(&rX, &rA, &rB, &Nopt);
    int product_matches = (memcmp(last_free_snap, x, sizeof(x)) == 0);
    printf("mod_mul_optred rc=%d free=%d zeroize_free=%d bytes=%zu nonzero_bytes_at_free=%d exact_X_in_freed_T=%d\n",
           rc, free_calls, zeroize_free_calls, last_free_bytes, last_free_nonzero, product_matches);

    /* Case 1b: mbedtls_mpi_mod_mul (MONTGOMERY, P-521) */
    mbedtls_mpi_mod_modulus Nmont;
    mbedtls_mpi_mod_modulus_init(&Nmont);
    mbedtls_mpi_mod_modulus_setup(&Nmont, p521, 9);
    free_calls = zeroize_free_calls = 0;
    rc = mbedtls_mpi_mod_mul(&rX, &rA, &rB, &Nmont);
    printf("mod_mul_mont   rc=%d free=%d zeroize_free=%d bytes=%zu nonzero_bytes_at_free=%d\n",
           rc, free_calls, zeroize_free_calls, last_free_bytes, last_free_nonzero);

    /* Case 1c: mbedtls_mpi_mod_modulus_free (control: uses mbedtls_zeroize_and_free on rr) */
    free_calls = zeroize_free_calls = 0;
    mbedtls_mpi_mod_modulus_free(&Nmont);
    printf("modulus_free   free=%d zeroize_free=%d bytes=%zu nonzero_bytes_at_free=%d\n",
           free_calls, zeroize_free_calls, last_free_bytes, last_free_nonzero);

    /* Case 2: mbedtls_mpi_mod_inv (control: sibling in same file uses mbedtls_zeroize_and_free) */
    free_calls = zeroize_free_calls = 0;
    rc = mbedtls_mpi_mod_inv(&rX, &rA, &Nopt);
    printf("mod_inv_optred rc=%d free=%d zeroize_free=%d bytes=%zu nonzero_bytes_at_free=%d\n",
           rc, free_calls, zeroize_free_calls, last_free_bytes, last_free_nonzero);

    mbedtls_mpi_mod_modulus_free(&Nopt);
    return 0;
}
C
cd "$TMP"
gcc -O2 -Wall -Wextra -Iinc src/bignum_mod.c src/repro_mod_mul_zeroize.c -o repro
./repro
