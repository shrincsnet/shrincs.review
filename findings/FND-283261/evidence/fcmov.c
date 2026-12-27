#include "util.h"
#include "field_impl.h"
int w(p521_fe *r, const p521_fe *a, int f) { p521_fe_cmov(r, a, f); return 0; }
