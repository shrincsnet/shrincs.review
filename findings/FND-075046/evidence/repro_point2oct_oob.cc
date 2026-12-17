#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <openssl/ec.h>
#include <openssl/err.h>

struct BN_MOCK { size_t nbytes; };
struct ec_group_st { struct { BN_MOCK N; } field; int id; };
struct EC_FELEM { uint8_t bytes[66]; };
struct EC_AFFINE { EC_FELEM X, Y; };
struct EC_JACOBIAN { EC_AFFINE aff; int is_inf; };
struct ec_point_st { const EC_GROUP *group; EC_JACOBIAN raw; };

int g_last_err = 0;

static void run_canary(const char *label, size_t field_len, int is_inf,
                       point_conversion_form_t form, size_t max_out, int pass_null) {
  EC_GROUP g;
  g.field.N.nbytes = field_len;
  g.id = 1;
  EC_POINT pt;
  pt.group = &g;
  pt.raw.is_inf = is_inf;
  for (size_t i = 0; i < field_len; i++) {
    pt.raw.aff.X.bytes[i] = (uint8_t)(0x10 + (i & 0x3f));
    pt.raw.aff.Y.bytes[i] = (uint8_t)(0x80 + (i & 0x3f));
  }
  uint8_t buf[256];
  memset(buf, 0xCC, sizeof(buf));
  g_last_err = 0;
  size_t ret = EC_POINT_point2oct(&g, &pt, form, pass_null ? nullptr : buf, max_out, nullptr);
  size_t written = 0, oob = 0;
  for (size_t i = 0; i < sizeof(buf); i++) {
    if (buf[i] != 0xCC) {
      written++;
      if (i >= max_out) oob++;
    }
  }
  printf("%-34s ret=%-3zu err=%-3d written=%-3zu oob=%-3zu buf0=0x%02x buf1=0x%02x\n",
         label, ret, g_last_err, written, oob, buf[0], buf[1]);
}

int main(int argc, char **argv) {
  if (argc > 1 && strcmp(argv[1], "--asan") == 0) {
    EC_GROUP g;
    g.field.N.nbytes = 66;
    g.id = 1;
    EC_POINT pt;
    pt.group = &g;
    pt.raw.is_inf = 0;
    memset(pt.raw.aff.X.bytes, 0x41, 66);
    memset(pt.raw.aff.Y.bytes, 0x42, 66);
    uint8_t *small = (uint8_t *)malloc(16);
    if (!small) return 2;
    size_t ret = EC_POINT_point2oct(&g, &pt, POINT_CONVERSION_HYBRID, small, 16, nullptr);
    printf("asan_ret=%zu\n", ret);
    free(small);
    return 0;
  }
  run_canary("p521_hybrid_max0",       66, 0, POINT_CONVERSION_HYBRID, 0, 0);
  run_canary("p521_hybrid_max16",      66, 0, POINT_CONVERSION_HYBRID, 16, 0);
  run_canary("p521_hybrid_max67",      66, 0, POINT_CONVERSION_HYBRID, 67, 0);
  run_canary("p521_form99_max0",       66, 0, (point_conversion_form_t)99, 0, 0);
  run_canary("p521_form0_max0",        66, 0, (point_conversion_form_t)0, 0, 0);
  run_canary("p384_hybrid_max0",       48, 0, POINT_CONVERSION_HYBRID, 0, 0);
  run_canary("p256_hybrid_max0",       32, 0, POINT_CONVERSION_HYBRID, 0, 0);
  run_canary("p521_hybrid_null",       66, 0, POINT_CONVERSION_HYBRID, 0, 1);
  run_canary("p521_hybrid_inf_max0",   66, 1, POINT_CONVERSION_HYBRID, 0, 0);
  run_canary("p521_compressed_max16",  66, 0, POINT_CONVERSION_COMPRESSED, 16, 0);
  run_canary("p521_compressed_max67",  66, 0, POINT_CONVERSION_COMPRESSED, 67, 0);
  run_canary("p521_uncomp_max67",      66, 0, POINT_CONVERSION_UNCOMPRESSED, 67, 0);
  return 0;
}
