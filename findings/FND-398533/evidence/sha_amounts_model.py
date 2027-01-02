#!/usr/bin/env python3
"""Clean-room model of bip-wayscript.md lines 243-282 for equal vs varying spent amounts.

Standard library only; no pinned or contributor code is imported or executed.
"""
import hashlib
import struct


def th(tag, msg):
    t = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(t + t + msg).digest()


def cs(n):
    if n < 253:
        return bytes([n])
    if n <= 0xffff:
        return b'\xfd' + struct.pack('<H', n)
    raise ValueError


def le32(x):
    return struct.pack('<I', x)


def le64(x):
    return struct.pack('<Q', x)


def main():
    hash_type = 1
    nVersion = 2
    nLockTime = 0
    prevouts = b''.join(bytes([i + 1]) * 32 + le32(i) for i in range(2))
    spks = b''.join(b'\x22' + bytes([0x52, 0x20]) + bytes([0x30 + i]) * 32 for i in range(2))
    seqs = le32(0xffffffff) + le32(0xffffffff)
    annexes = b'\x00\x00'
    out0 = le64(90000) + b'\x22' + bytes([0x52, 0x20]) + b'\xaa' * 32
    script = b'\x51'
    k0 = th('TapLeaf', bytes([0xc2]) + cs(len(script)) + script)
    leaf_path_hash = th('TapLeafPath', k0)
    pubkey = b'\x01' + bytes([0x11]) * 32

    def sigmsg(amounts_serialized):
        msg = bytes([hash_type]) + le32(nVersion) + le32(nLockTime)
        msg += hashlib.sha256(prevouts).digest()
        msg += hashlib.sha256(amounts_serialized).digest()
        msg += hashlib.sha256(spks).digest()
        msg += hashlib.sha256(seqs).digest()
        msg += hashlib.sha256(annexes).digest()
        msg += hashlib.sha256(out0).digest()
        msg += b'\x02'
        msg += le32(0)
        msg += leaf_path_hash
        msg += pubkey
        msg += le32(0xffffffff)
        return msg

    cases = [
        ('both_zero', [0, 0]),
        ('both_100000', [100000, 100000]),
        ('varying', [100000, 200000]),
    ]
    for label, amounts in cases:
        good_pre = b''.join(le64(a) for a in amounts)
        bad_pre = le64(amounts[0]) * len(amounts)  # repeats the first input's amount
        g_sha = hashlib.sha256(good_pre).digest()
        b_sha = hashlib.sha256(bad_pre).digest()
        g_msg = sigmsg(good_pre)
        b_msg = sigmsg(bad_pre)
        print(label, 'amounts', amounts)
        print('  good_pre_len', len(good_pre), 'good_sha_amounts', g_sha.hex(), 'good_digest', th('TapSighash', b'\x01' + g_msg).hex())
        print('  bad_pre_len ', len(bad_pre), 'bad_sha_amounts ', b_sha.hex(), 'bad_digest ', th('TapSighash', b'\x01' + b_msg).hex())
        print('  same_sha_amounts', g_sha == b_sha, 'same_digest', g_msg == b_msg)


if __name__ == '__main__':
    main()
