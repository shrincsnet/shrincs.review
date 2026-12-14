#!/usr/bin/env python3
"""Clean-room verification of backend Common.setP2mrSighashFlags setting sighash_default on 0xc2."""

FLAG_DEFAULT = 1 << 0
FLAG_ALL     = 1 << 1
FLAG_NONE    = 1 << 2
FLAG_SINGLE  = 1 << 3
FLAG_ACP     = 1 << 4

def backend_set_sighash_flags(flags: int, sig_hex: str) -> int:
    tail = sig_hex[-2:]
    if tail == "01": return flags | FLAG_ALL
    if tail == "02": return flags | FLAG_NONE
    if tail == "03": return flags | FLAG_SINGLE
    if tail == "81": return flags | FLAG_ALL | FLAG_ACP
    if tail == "82": return flags | FLAG_NONE | FLAG_ACP
    if tail == "83": return flags | FLAG_SINGLE | FLAG_ACP
    return flags | FLAG_DEFAULT  # fallback unconditionally sets sighash_default

def backend_set_p2mr_sighash_flags(witness):
    flags = 0
    if not witness or len(witness) < 3:
        return flags
    has_annex = witness[-1].startswith("50")
    cb = witness[len(witness) - (2 if has_annex else 1)] or ""
    leaf_ver = int(cb[:2], 16) & 0xFE
    for i in range(len(witness) - (3 if has_annex else 2)):
        w = witness[i]
        if not w:
            continue
        if leaf_ver == 0xC4:
            if len(w) in (132 * 2, 196 * 2):
                flags |= FLAG_DEFAULT
            elif len(w) in (133 * 2, 197 * 2):
                flags |= backend_set_sighash_flags(flags, w)
        elif leaf_ver == 0xC2 and len(w) >= 549 * 2:
            flags |= backend_set_sighash_flags(flags, w)
    return flags

# Case 1: 0xc2 spend with a 550-byte non-signature witness payload ending in 0x00 (or any of 250 non-sighash bytes)
# (e.g. script: OP_DROP <pk> OP_CHECKSIG; valid in consensus and standard policy under 6000 B limit)
valid_c2_sig = (bytes([0xFE]) + bytes(547) + bytes([0x01])).hex()
data_item_00 = (bytes(549) + bytes([0x00])).hex()
leaf_script = "75" + "31" + ("01" + "00" * 48) + "ac"  # OP_DROP <49B key> OP_CHECKSIG
control_block = "c3" + "11" * 32

flags_c2 = backend_set_p2mr_sighash_flags([data_item_00, valid_c2_sig, leaf_script, control_block])
assert (flags_c2 & FLAG_DEFAULT) != 0, "Expected spurious FLAG_DEFAULT on 0xc2"
assert (flags_c2 & FLAG_ALL) != 0

# Count trailing bytes on a 550-byte non-signature 0xc2 item that trigger FLAG_DEFAULT:
default_trigger_bytes = sum(
    1 for b in range(256)
    if backend_set_p2mr_sighash_flags([(bytes(549) + bytes([b])).hex(), leaf_script, control_block]) & FLAG_DEFAULT
)
assert default_trigger_bytes == 250

# Case 2: 0xc4 spend with a 133-byte non-signature item ending in 0x42 sets FLAG_DEFAULT via default branch
flags_c4 = backend_set_p2mr_sighash_flags([(bytes(132) + bytes([0x42])).hex(), "7551", "c5" + "22" * 32])
assert (flags_c4 & FLAG_DEFAULT) != 0

print(f"OK: {default_trigger_bytes}/256 trailing bytes on >=549B 0xc2 witness items set impossible FLAG_DEFAULT; 133B 0xc4 non-sighash also sets FLAG_DEFAULT.")
