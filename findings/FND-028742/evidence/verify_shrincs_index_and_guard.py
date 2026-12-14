#!/usr/bin/env python3
"""Clean-room verification of explorer SHRINCS stateful index-bound and 1-byte guard omissions."""
import math

SHRINCS_N = 16
WOTS_C_SIG = 514
STATELESS_IND = 255
STATELESS_SIZE = 5777
VALID_SIGHASH = {0x01, 0x02, 0x03, 0x81, 0x82, 0x83}

def shrincs_sig_size(ind: int) -> int:
    if ind == STATELESS_IND:
        return STATELESS_SIZE
    depth = STATELESS_IND - ind
    idx_sz = math.ceil(min(depth, 64) / 8)
    return 1 + SHRINCS_N + idx_sz + WOTS_C_SIG + depth * SHRINCS_N

def explorer_decode_shrincs(hex_str: str):
    size = len(hex_str) / 2
    try:
        ind = int(hex_str[:2], 16)
    except ValueError:
        return {"kind": "malformed", "size": size}
    if size != shrincs_sig_size(ind):
        return {"kind": "malformed", "size": size}
    if ind == STATELESS_IND:
        return {"kind": "stateless", "size": size}
    depth = STATELESS_IND - ind
    idx_sz = math.ceil(min(depth, 64) / 8)
    idx_hex = hex_str[(1 + SHRINCS_N) * 2 : (1 + SHRINCS_N + idx_sz) * 2]
    return {"kind": "stateful", "size": size, "leafHeight": ind, "leafIndex": str(int(idx_hex or "0", 16))}

def explorer_decode_p2mr_shrincs_sig(hex_str: str):
    size = len(hex_str) / 2
    last_byte = int(hex_str[-2:], 16)
    shrincs = explorer_decode_shrincs(hex_str[:-2])
    return {
        "size": size,
        "sighash": last_byte,
        "shrincs": shrincs,
        "wellFormed": shrincs["kind"] != "malformed" and last_byte in VALID_SIGHASH,
    }

# 1. Count non-byte-aligned depths in 1..63 where consensus enforces leaf_index < 2^depth
affected_depths = [d for d in range(1, 64) if d % 8 != 0]
assert len(affected_depths) == 56

# Concrete counterexample at depth=1 (indicator=254, index_size=1):
# R1 allows only leaf_index in {0, 1}; index=255 (0xff) is invalid in consensus.
ind = 254
sig_len = shrincs_sig_size(ind)
assert sig_len == 548
bad_sig = bytes([ind]) + bytes(16) + bytes([0xFF]) + bytes(sig_len - 18) + bytes([0x01])
res = explorer_decode_p2mr_shrincs_sig(bad_sig.hex())
assert res["shrincs"]["kind"] == "stateful"
assert res["shrincs"]["leafIndex"] == "255"
assert res["wellFormed"] is True

# 2. Concrete 1-byte non-signature witness item on a SHRINCS key (0x01):
one_byte = explorer_decode_p2mr_shrincs_sig("01")
assert one_byte["shrincs"]["kind"] == "malformed"
assert one_byte["shrincs"]["size"] == 0
assert one_byte["sighash"] == 1
assert one_byte["wellFormed"] is False

print(f"OK: {len(affected_depths)} depths lack canonical index check; depth=1 index=255 marked wellFormed=True; 1-byte 0x01 gets sighash=1.")
