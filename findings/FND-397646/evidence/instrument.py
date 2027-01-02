#!/usr/bin/env python3
"""Make an instrumented copy of the pinned tree: every production widening multiply in
deps/decaf448.zig/src/{field,scalar}.zig goes through hook.mw(site, x, y), which returns the same
product and reports the two operands to model.c. Nothing else is changed."""
import shutil, os, sys, re
SRC='/work/w/s448'; DST='/work/w/model/tree'
if os.path.exists(DST): shutil.rmtree(DST)
os.makedirs(DST+'/deps/decaf448.zig')
shutil.copytree(SRC+'/src',DST+'/src')
shutil.copytree(SRC+'/deps/decaf448.zig/src',DST+'/deps/decaf448.zig/src')
def patch(path, reps, add_import=True):
    s=open(path).read()
    for old,new,count in reps:
        n=s.count(old)
        assert n==count, (path, old, n, count)
        s=s.replace(old,new)
    if add_import:
        s=s.replace('const std = @import("std");','const std = @import("std");\nconst hook = @import("hook.zig");',1)
        assert 'hook.zig' in s
    open(path,'w').write(s)
f=DST+'/deps/decaf448.zig/src/field.zig'
patch(f,[
 ('acc[i] = @as(u64, self.limbs[i]) * @as(u64, k);','acc[i] = hook.mw(1, self.limbs[i], k);',1),
 ('prod[i + j] += @as(u64, ai) * @as(u64, b[j]);','prod[i + j] += hook.mw(2, ai, b[j]);',1),
 ('prod[2 * i] += @as(u64, ai) * @as(u64, ai);','prod[2 * i] += hook.mw(3, ai, ai);',1),
 ('prod[i + j] += @as(u64, ai2) * @as(u64, a[j]);','prod[i + j] += hook.mw(4, ai2, a[j]);',1),
])
f=DST+'/deps/decaf448.zig/src/scalar.zig'
patch(f,[
 ('const acc: u64 = a_i *% @as(u64, other.limbs[j]) +% @as(u64, prod[i + j]) +% carry;','const acc: u64 = hook.mw(5, @truncate(a_i), other.limbs[j]) +% @as(u64, prod[i + j]) +% carry;',1),
 ('const acc: u64 = h *% @as(u64, c_limbs[j]) +% @as(u64, out[i + j]) +% carry;','const acc: u64 = hook.mw(6, @truncate(h), c_limbs[j]) +% @as(u64, out[i + j]) +% carry;',1),
 ('const acc: u64 = hi3 *% @as(u64, c_limbs[j]) +% @as(u64, r3[j]) +% carry;','const acc: u64 = hook.mw(7, @truncate(hi3), c_limbs[j]) +% @as(u64, r3[j]) +% carry;',1),
])
# iteration marker in the scalar multiplication loop (no arithmetic change)
f=DST+'/deps/decaf448.zig/src/decaf448.zig'
patch(f,[
 ('            i -= 1;\n            acc = acc.dbl();','            i -= 1;\n            hook.mark(1, i);\n            acc = acc.dbl();',1),
 ('    pub fn scalarMul(self: Element, scalar: Scalar) Element {\n        var acc = Element.identity;','    pub fn scalarMul(self: Element, scalar: Scalar) Element {\n        hook.mark(0, 0);\n        defer hook.mark(2, 0);\n        var acc = Element.identity;',1),
])
open(DST+'/deps/decaf448.zig/src/hook.zig','w').write('''//! Model hook (not part of the pinned tree): reports each widening multiply to model.c.
extern fn model_mul(site: u32, x: u32, y: u32) void;
extern fn model_mark(kind: u32, i: u32) void;
pub inline fn mw(comptime site: u32, x: u32, y: u32) u64 {
    if (!@inComptime()) model_mul(site, x, y);
    return @as(u64, x) * @as(u64, y);
}
pub inline fn mark(comptime kind: u32, i: u32) void {
    if (!@inComptime()) model_mark(kind, i);
}
''')
print('instrumented tree written to',DST)
