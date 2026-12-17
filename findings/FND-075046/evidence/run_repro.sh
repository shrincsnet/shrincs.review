#!/usr/bin/env bash
# Offline standalone repro for google/boringssl crypto/fipsmodule/ec/oct.cc.inc
# at commit 7ed38a89a1a489d77f5d1de84c68b0e14d427f4b.
# Usage: bash run_repro.sh /path/to/boringssl/crypto/fipsmodule/ec/oct.cc.inc
set -euo pipefail
OCT_SRC="${1:?pass path to crypto/fipsmodule/ec/oct.cc.inc}"
DIR="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/inc/openssl" "$TMP/src"
cat <<'H' > "$TMP/inc/openssl/ec.h"
#pragma once
#include <stddef.h>
#include <stdint.h>
typedef enum {
  POINT_CONVERSION_COMPRESSED = 2,
  POINT_CONVERSION_UNCOMPRESSED = 4,
  POINT_CONVERSION_HYBRID = 6,
} point_conversion_form_t;
typedef struct ec_group_st EC_GROUP;
typedef struct ec_point_st EC_POINT;
typedef struct bignum_ctx BN_CTX;
size_t EC_POINT_point2oct(const EC_GROUP *group, const EC_POINT *point,
                          point_conversion_form_t form, uint8_t *buf,
                          size_t max_out, BN_CTX *ctx);
size_t EC_POINT_point2buf(const EC_GROUP *group, const EC_POINT *point,
                          point_conversion_form_t form, uint8_t **out_buf,
                          BN_CTX *ctx);
int EC_POINT_oct2point(const EC_GROUP *group, EC_POINT *point,
                       const uint8_t *buf, size_t len, BN_CTX *ctx);
H
cat <<'H' > "$TMP/inc/openssl/bn.h"
#pragma once
#include <stddef.h>
typedef struct BN_MOCK { size_t nbytes; } BN_MOCK;
static inline size_t BN_num_bytes(const BN_MOCK *b) { return b->nbytes; }
H
cat <<'H' > "$TMP/inc/openssl/err.h"
#pragma once
enum {
  EC = 1,
  EC_R_INVALID_FORM = 101,
  EC_R_BUFFER_TOO_SMALL = 102,
  EC_R_INCOMPATIBLE_OBJECTS = 103,
  EC_R_POINT_AT_INFINITY = 104,
  EC_R_INVALID_ENCODING = 105,
};
extern int g_last_err;
#define OPENSSL_PUT_ERROR(lib, reason) (g_last_err = (reason))
H
cat <<'H' > "$TMP/src/internal.h"
#pragma once
#include <assert.h>
#include <stdlib.h>
#include <string.h>
#include <openssl/bn.h>
#include <openssl/ec.h>
#define EC_MAX_BYTES 66
typedef uintptr_t crypto_word_t;
struct ec_group_st { struct { BN_MOCK N; } field; int id; };
struct EC_FELEM { uint8_t bytes[EC_MAX_BYTES]; };
struct EC_AFFINE { EC_FELEM X, Y; };
struct EC_JACOBIAN { EC_AFFINE aff; int is_inf; };
struct ec_point_st { const EC_GROUP *group; EC_JACOBIAN raw; };
namespace bssl {
size_t ec_point_byte_len(const EC_GROUP *group, point_conversion_form_t form);
size_t ec_point_to_bytes(const EC_GROUP *group, const EC_AFFINE *point,
                         point_conversion_form_t form, uint8_t *buf, size_t max_out);
int ec_point_from_uncompressed(const EC_GROUP *group, EC_AFFINE *out, const uint8_t *in, size_t len);
int ec_point_from_compressed(const EC_GROUP *group, EC_AFFINE *out, const uint8_t *in, size_t len);
static inline void ec_felem_to_bytes(const EC_GROUP *g, uint8_t *out, size_t *out_len, const EC_FELEM *in) {
  *out_len = g->field.N.nbytes;
  memcpy(out, in->bytes, *out_len);
}
static inline int ec_felem_from_bytes(const EC_GROUP *, EC_FELEM *, const uint8_t *, size_t) { return 0; }
static inline int ec_point_set_affine_coordinates(const EC_GROUP *, EC_AFFINE *, const EC_FELEM *, const EC_FELEM *) { return 0; }
static inline int ec_point_set_compressed_coordinates(const EC_GROUP *, EC_AFFINE *, const EC_FELEM *, crypto_word_t) { return 0; }
static inline void ec_set_to_safe_point(const EC_GROUP *, EC_JACOBIAN *) {}
static inline void ec_affine_to_jacobian(const EC_GROUP *, EC_JACOBIAN *, const EC_AFFINE *) {}
static inline int ec_jacobian_to_affine(const EC_GROUP *, EC_AFFINE *out, const EC_JACOBIAN *in) {
  if (in->is_inf) return 0;
  *out = in->aff;
  return 1;
}
static inline int ec_GFp_simple_is_at_infinity(const EC_GROUP *, const EC_JACOBIAN *in) { return in->is_inf; }
static inline int constant_time_declassify_int(int x) { return x; }
}
static inline int EC_GROUP_cmp(const EC_GROUP *a, const EC_GROUP *b, BN_CTX *) { return a->id != b->id; }
static inline void *OPENSSL_malloc(size_t n) { return malloc(n); }
static inline void OPENSSL_free(void *p) { free(p); }
H

cp "$OCT_SRC" "$TMP/src/oct.cc"
cp "$DIR/repro_point2oct_oob.cc" "$TMP/repro_point2oct_oob.cc"
cd "$TMP"
g++ -O2 -std=c++17 -Wall -Wextra -Iinc -Isrc src/oct.cc repro_point2oct_oob.cc -o ./repro
./repro
echo "=== ASAN HEAP-BUFFER-OVERFLOW (max_out=16, POINT_CONVERSION_HYBRID) ==="
g++ -O1 -g -std=c++17 -fsanitize=address,undefined -Iinc -Isrc src/oct.cc repro_point2oct_oob.cc -o ./repro_asan
if ./repro_asan --asan 2>&1; then
  echo "UNEXPECTED_NO_ASAN_CRASH"
else
  echo "ASAN_EXITED_NONZERO"
fi
