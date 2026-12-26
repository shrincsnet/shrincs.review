#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
void w1425_probe_seckey(p521_scalar *r, const unsigned char *bin) { (void)p521_scalar_set_b66_seckey(r, bin); }
int w1425_probe_sz(const p521_scalar *a) { return p521_scalar_is_zero(a); }
void w1425_probe_cmov(p521_scalar *r, const p521_scalar *a, int f) { p521_scalar_cmov(r, a, f); }
void w1425_probe_setb66(p521_scalar *r, const unsigned char *bin, int *ov) { p521_scalar_set_b66(r, bin, ov); }
int w1425_probe_add(p521_scalar *r, const p521_scalar *a, const p521_scalar *b) { return p521_scalar_add(r, a, b); }
int w1425_probe_equal(const p521_fe *a, const p521_fe *b) { return p521_fe_equal(a, b); }
