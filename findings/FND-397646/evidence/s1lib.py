"""Shared helpers for the s1 host model runs."""
import subprocess, hashlib, random, numpy as np, os
L = 2**446 - 0x8335DC163BB124B65129C96FDE933D8D723A70AADC873D6D54A7BB0D
MODELS = ["cnt","m4k","arm7","xscale","us3","us12","i386","rocket","e902","m4kz","bl","pop","l16","zero","sp12","carry","m4kv","m4kzv"]
NSEG, NS, NM = 6, 8, 18
def tagged(domain, data):
    prefix = hashlib.sha256(b"decaf448/" + domain).digest() * 2
    return hashlib.sha256(prefix + data).digest()
def expand(domain, data, count):
    return b"".join(tagged(domain, data + bytes([i])) for i in range(count))
def scalar(domain, data):
    return int.from_bytes(expand(domain, data, 4)[:112], "little") % L
def nonce(sk_int, pk_bytes, digest, aux):
    """Nonce k of schnorr448 sign (README L57; src/schnorr.zig L77-89), aux=None means 32 zero bytes."""
    mask = expand(b"schnorr/aux", aux if aux is not None else bytes(32), 2)[:56]
    t = bytes(a ^ b for a, b in zip(sk_int.to_bytes(56, "little"), mask))
    return scalar(b"schnorr/nonce", t + pk_bytes + digest)
def lz446(v):
    """Leading zero bits of a scalar in the 446-bit ladder (bit 445 first)."""
    return 446 - v.bit_length()
def run(cmds, out):
    """Run harness on a list of command lines; return (stdout lines, dict label -> array[seg][site][order][model])."""
    p = subprocess.run(["./harness", out], input="\n".join(cmds) + "\n", capture_output=True, text=True)
    res = {}; trace = {}; cur = None
    for l in open(out):
        f = l.split()
        if f[0] == "RUN":
            cur = f[1]; res[cur] = np.zeros((NSEG, NS, 2, NM), dtype=np.int64); trace[cur] = np.zeros((446, 2, NM), dtype=np.int64)
        elif f[0] == "T":
            res[cur][int(f[1]), int(f[2]), int(f[3])] = [int(x) for x in f[4:]]
        elif f[0] == "I":
            trace[cur][int(f[1]), int(f[2])] = [int(x) for x in f[3:]]
    return p.stdout.strip().split("\n"), res, trace
def h56(v): return v.to_bytes(56, "little").hex()
