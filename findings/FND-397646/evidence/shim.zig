//! Zig side of the s1 host model harness: thin C-callable wrappers around the instrumented tree.
const s448 = @import("schnorr448");
const decaf448 = s448.decaf448;

export fn h_sign(sk: *const [56]u8, digest: *const [32]u8, aux: ?*const [32]u8, out: *[112]u8) c_int {
    const a: ?[32]u8 = if (aux) |p| p.* else null;
    const sig = s448.sign(sk.*, digest.*, a) catch return -1;
    out.* = sig;
    return 0;
}
export fn h_smbase(k: *const [56]u8, out: *[56]u8) c_int {
    const s = decaf448.Scalar.fromBytesCanonical(k.*) catch return -1;
    const p = decaf448.Element.scalarMulBase(s);
    out.* = p.encode();
    return 0;
}
export fn h_smbase_noenc(k: *const [56]u8) c_int {
    const s = decaf448.Scalar.fromBytesCanonical(k.*) catch return -1;
    const p = decaf448.Element.scalarMulBase(s);
    return @intFromBool(p.isIdentity());
}
export fn h_wide(b: *const [112]u8, out: *[56]u8) void {
    out.* = decaf448.Scalar.fromBytesWide(b.*).toBytes();
}
export fn h_master(seed: [*]const u8, len: usize, out_sk: *[56]u8) c_int {
    const m = s448.masterFromSeed(seed[0..len]) catch return -1;
    out_sk.* = m.seckey;
    return 0;
}
export fn h_pubkey(sk: *const [56]u8, out: *[56]u8) c_int {
    out.* = decaf448.derivePublicKey(sk.*) catch return -1;
    return 0;
}
export fn h_verify(pk: *const [56]u8, digest: *const [32]u8, sig: *const [112]u8) c_int {
    s448.verify(pk.*, digest.*, sig.*) catch return -1;
    return 0;
}
