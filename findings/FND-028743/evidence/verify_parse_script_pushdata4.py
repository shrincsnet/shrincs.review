#!/usr/bin/env python3
"""Clean-room verification that explorer parseScript omits OP_PUSHDATA4 (0x4e)."""

def explorer_parse_script(hex_str: str):
    ops = []
    i = 0
    def read_byte():
        nonlocal i
        if i + 2 > len(hex_str):
            i += 2
            return None
        b = int(hex_str[i:i+2], 16)
        i += 2
        return b
    while i < len(hex_str):
        op = read_byte()
        if op is None:
            return None
        size = -1
        if 0x01 <= op <= 0x4B:
            size = op
        elif op == 0x4C:
            b = read_byte()
            if b is None:
                return None
            size = b
        elif op == 0x4D:
            b1, b2 = read_byte(), read_byte()
            if b1 is None or b2 is None:
                return None
            size = b1 + (b2 << 8)
        # Note: 0x4e (OP_PUSHDATA4) is missing!
        if size >= 0:
            if i + size * 2 > len(hex_str):
                return None
            ops.append((op, hex_str[i:i+size*2]))
            i += size * 2
        else:
            ops.append((op, None))
    return ops

# Valid consensus 0xc2 pk leaf: OP_PUSHDATA4 <49-byte 0x01||pk> OP_CHECKSIG
key = bytes([0x01]) + bytes(range(48))
script_pd4 = bytes([0x4E]) + (49).to_bytes(4, "little") + key + bytes([0xAC])
script_direct = bytes([49]) + key + bytes([0xAC])

ops_direct = explorer_parse_script(script_direct.hex())
assert len(ops_direct) == 2 and ops_direct[0][1] == key.hex() and ops_direct[1] == (0xAC, None)

ops_pd4 = explorer_parse_script(script_pd4.hex())
# With 0x4e unhandled, 0x4e is treated as a bare opcode, followed by 0x31 (49-byte push!) eating 00 00 00 + first 46 bytes of key,
# then bytes 46, 47, 0xac get parsed as extra opcodes (or truncated -> None)!
assert ops_pd4 is None or len(ops_pd4) != 2 or ops_pd4[0][1] != key.hex()

# Also test a 66-byte 0xc4 P-521 key pushed with OP_PUSHDATA4:
p521_key = bytes([0x02]) * 66
script_c4_pd4 = bytes([0x4E]) + (66).to_bytes(4, "little") + p521_key + bytes([0xAC])
ops_c4_pd4 = explorer_parse_script(script_c4_pd4.hex())
assert ops_c4_pd4 is None or len(ops_c4_pd4) != 2 or ops_c4_pd4[0][1] != p521_key.hex()

print(f"OK: direct push parses cleanly (2 ops); OP_PUSHDATA4 0xc2 -> {ops_pd4 if ops_pd4 is None else len(ops_pd4)}; 0xc4 -> {ops_c4_pd4 if ops_c4_pd4 is None else len(ops_c4_pd4)}.")
