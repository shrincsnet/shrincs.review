#!/usr/bin/env python3
"""Clean-room model of bip-wayscript.md lines 243-282 for one vs two outputs.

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
    amounts = b''.join(le64(100000 + i) for i in range(2))
    spks = b''.join(b'\x22' + bytes([0x52, 0x20]) + bytes([0x30 + i]) * 32 for i in range(2))
    seqs = le32(0xffffffff) + le32(0xffffffff)
    annexes = b'\x00\x00'
    out0 = le64(90000) + b'\x22' + bytes([0x52, 0x20]) + b'\xaa' * 32
    out1 = le64(80000) + b'\x22' + bytes([0x52, 0x20]) + b'\xbb' * 32
    script = b'\x51'
    k0 = th('TapLeaf', bytes([0xc2]) + cs(len(script)) + script)
    leaf_path_hash = th('TapLeafPath', k0)
    pubkey = b'\x01' + bytes([0x11]) * 32

    def sigmsg(outputs_serialized):
        msg = bytes([hash_type]) + le32(nVersion) + le32(nLockTime)
        msg += hashlib.sha256(prevouts).digest()
        msg += hashlib.sha256(amounts).digest()
        msg += hashlib.sha256(spks).digest()
        msg += hashlib.sha256(seqs).digest()
        msg += hashlib.sha256(annexes).digest()
        msg += hashlib.sha256(outputs_serialized).digest()
        msg += b'\x02'
        msg += le32(0)
        msg += leaf_path_hash
        msg += pubkey
        msg += le32(0xffffffff)
        return msg

    for label, outputs in [('one_output', out0), ('two_outputs', out0 + out1)]:
        m = sigmsg(outputs)
        h = th('TapSighash', b'\x01' + m)
        print(label, 'len', len(m), 'sha_outputs', hashlib.sha256(outputs).hexdigest(), 'digest', h.hex())


if __name__ == '__main__':
    main()
