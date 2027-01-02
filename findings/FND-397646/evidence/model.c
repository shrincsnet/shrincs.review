/* Host model for run s1 (model.c). It receives every widening multiply (site, x, y) of the
   instrumented decaf448.zig field and scalar code and adds up, per call segment and per site,
   a set of per-multiply cost rules, each evaluated twice: with x and with y as the operand that
   controls the rule. No target code is executed; the rules are transcriptions of core documents,
   public RTL or helper sources named in s1-summary.md. */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#define NS 8
#define NSEG 6
#define NM 18
enum { M_CNT, M_M4K, M_ARM7, M_XSC, M_US3, M_US12, M_I386, M_ROCK, M_E902, M_M4KZ, M_BL, M_POP, M_L16, M_ZERO, M_SP12, M_CARRY, M_M4KV, M_M4KZV };
const char *g_mname[NM] = {"cnt","m4k","arm7","xscale","us3","us12","i386","rocket","e902","m4kz","bl","pop","l16","zero","sp12","carry","m4kv","m4kzv"};
uint64_t g_tot[NSEG][NS][2][NM];
static FILE *dumpf;
static int seg = 0, cur_it = -1, in_sm = 0;
int g_trace_on = 0;
#define MAXIT 448
uint64_t g_it[MAXIT][2][NM];             /* per-iteration totals over all sites (trace mode) */
static inline int bl32(uint32_t v){ return v ? 32 - __builtin_clz(v) : 0; }
static inline void costs(uint32_t v, uint32_t w, uint64_t *c){
    int b = bl32(v);
    c[M_M4KV] = 0; c[M_M4KZV] = 0;
    c[M_CNT]  = 1;
    c[M_M4K]  = !((v < 0x8000u) || (v >= 0xffff8000u));  /* second pass unless rt fits 16 bits sign-extended */
    c[M_ARM7] = v < 0x100u ? 1 : v < 0x10000u ? 2 : v < 0x1000000u ? 3 : 4;
    c[M_XSC]  = v < 0x8000u ? 0 : v < 0x8000000u ? 1 : 2;
    c[M_US3]  = b <= 16 ? 1 : (b + 15) / 16;   /* 16-bit steps, at least one */
    c[M_US12] = (b + 1) / 2;
    c[M_I386] = b < 3 ? 3 : b;
    c[M_ROCK] = 1 + ((b + 7) / 8 < 1 ? 1 : (b + 7) / 8);
    c[M_E902] = b ? b - 1 : 0;
    c[M_M4KZ] = (v >= 0x10000u);            /* second pass unless rt fits 16 bits zero-extended */
    c[M_BL]   = b;
    c[M_POP]  = __builtin_popcount(v);
    c[M_L16]  = bl32(v & 0xffff) + bl32(v >> 16);
    c[M_ZERO] = (v == 0);
    c[M_SP12] = (v < 4096u && w < 4096u);
    { uint32_t ul = v & 0xffff, uh = v >> 16, vl = w & 0xffff, vh = w >> 16;
      uint32_t x0 = ul * vl, x1 = ul * vh, x2 = uh * vl; x1 += x0 >> 16; x1 += x2; c[M_CARRY] = (x1 < x2); }
}

/* Which multiplies of the mips32r2 ReleaseFast code have their result read by the very next instruction
   (MFHI or MFLO directly after MADDU/MULTU). Only those can show the multiplier's second pass as a stall.
   Read from build/asm/mips32r2el.ReleaseFast.s (s1-1-evidence/mips_read_distance.txt):
   field.Fe.mul, three loops (a0*b0, a1*b1, sa*sb), by index j of the rt limb; field.sq8 by product (i, j). */
static const unsigned char vis_mul[3][8] = {{1,1,1,1,1,1,0,1},{1,1,1,1,1,1,0,1},{1,1,1,1,1,1,0,0}};
static const unsigned char vis_sq[8][8] = {{1,1,1,1,1,1,0,1},{0,1,1,1,1,1,0,1},{0,0,1,0,1,1,1,1},{0,0,0,1,1,1,1,1},{0,0,0,0,1,0,1,1},{0,0,0,0,0,1,0,1},{0,0,0,0,0,0,0,1},{0,0,0,0,0,0,0,1}};
static unsigned pos_mul, pos_sq;
static unsigned char sq_i[36], sq_j[36]; static int sq_init;
static int visible(uint32_t site){
    if (!sq_init){ int n = 0; for (int i = 0; i < 8; i++) for (int j = i; j < 8; j++){ sq_i[n] = (unsigned char)i; sq_j[n] = (unsigned char)j; n++; } sq_init = 1; }
    if (site == 2){ unsigned idx = pos_mul++ % 192u; return vis_mul[idx / 64u][idx % 8u]; }
    if (site == 3 || site == 4){ unsigned idx = pos_sq++ % 36u; return vis_sq[sq_i[idx]][sq_j[idx]]; }
    return 1;
}
void model_mul(uint32_t site, uint32_t x, uint32_t y){
    uint64_t cx[NM], cy[NM];
    if (dumpf){ uint8_t b[10]; b[0]=(uint8_t)site; b[1]=(uint8_t)seg; memcpy(b+2,&x,4); memcpy(b+6,&y,4); fwrite(b,1,10,dumpf); }
    costs(x, y, cx); costs(y, x, cy);
    { int v = visible(site); cx[M_M4KV] = v ? cx[M_M4K] : 0; cy[M_M4KV] = v ? cy[M_M4K] : 0; cx[M_M4KZV] = v ? cx[M_M4KZ] : 0; cy[M_M4KZV] = v ? cy[M_M4KZ] : 0; }
    uint64_t *tx = g_tot[seg][site][0], *ty = g_tot[seg][site][1];
    for (int m = 0; m < NM; m++){ tx[m] += cx[m]; ty[m] += cy[m]; }
    if (g_trace_on && in_sm && cur_it >= 0 && cur_it < MAXIT)
        for (int m = 0; m < NM; m++){ g_it[cur_it][0][m] += cx[m]; g_it[cur_it][1][m] += cy[m]; }
}
void model_mark(uint32_t kind, uint32_t i){
    if (kind == 0){ in_sm = 1; cur_it = -1; if (seg < NSEG-1) seg++; }
    else if (kind == 1){ cur_it = (int)i; }
    else { in_sm = 0; cur_it = -1; if (seg < NSEG-1) seg++; }
}
void model_reset(void){ pos_mul = 0; pos_sq = 0; memset(g_tot, 0, sizeof g_tot); memset(g_it, 0, sizeof g_it); seg = 0; in_sm = 0; cur_it = -1; }
void model_trace(int on){ g_trace_on = on; }
void model_dump_open(const char *p){ dumpf = fopen(p, "wb"); }
void model_dump_close(void){ if (dumpf){ fclose(dumpf); dumpf = NULL; } }
/* one text line per (segment, site, order): "T seg site order v0 ... v15" */
void model_write(FILE *f, const char *label){
    fprintf(f, "RUN %s\n", label);
    for (int s = 0; s < NSEG; s++) for (int k = 1; k < NS; k++) for (int o = 0; o < 2; o++){
        if (!g_tot[s][k][o][M_CNT]) continue;
        fprintf(f, "T %d %d %d", s, k, o);
        for (int m = 0; m < NM; m++) fprintf(f, " %llu", (unsigned long long)g_tot[s][k][o][m]);
        fprintf(f, "\n"); }
    if (g_trace_on) for (int i = 445; i >= 0; i--) for (int o = 0; o < 2; o++){
        fprintf(f, "I %d %d", i, o);
        for (int m = 0; m < NM; m++) fprintf(f, " %llu", (unsigned long long)g_it[i][o][m]);
        fprintf(f, "\n"); }
    fprintf(f, "END\n");
}
