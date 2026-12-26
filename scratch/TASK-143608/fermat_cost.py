"""What a Fermat inversion costs on P-521 and P-384, counted from operations that run.

Every chain below is executed on real field elements; the squarings and multiplications
are counted as they happen, so the count cannot disagree with the chain. Each chain's
result is then compared with an independent modular inverse, pow(a, -1, p), for 200
random a. Own code, public parameters only.

    python3 -I fermat_cost.py
"""
import random

P521 = 2**521 - 1
P384 = 2**384 - 2**128 - 2**96 + 2**32 - 1


class Field:
    """A prime field that counts the squarings and multiplications asked of it."""

    def __init__(self, p):
        self.p = p
        self.S = 0
        self.M = 0

    def sqr(self, a):
        self.S += 1
        return a * a % self.p

    def mul(self, a, b):
        self.M += 1
        return a * b % self.p

    def sqr_n(self, a, n):
        for _ in range(n):
            a = self.sqr(a)
        return a


def naive_binary(f, x, e):
    """Left-to-right square-and-multiply: a squaring per bit, a multiply per set bit."""
    bits = bin(e)[2:]
    acc = x
    for b in bits[1:]:
        acc = f.sqr(acc)
        if b == "1":
            acc = f.mul(acc, x)
    return acc


def runs_of(e):
    """The exponent's binary as runs: [('1', 519), ('0', 1), ('1', 1), ...]."""
    bits = bin(e)[2:]
    out = []
    i = 0
    while i < len(bits):
        j = i
        while j < len(bits) and bits[j] == bits[i]:
            j += 1
        out.append((bits[i], j - i))
        i = j
    return out


def block_chain(f, x, e):
    """Build x^(2^k - 1) blocks by a doubling ladder, reuse them for every run of ones.

    ones(2m) = ones(m)^(2^m) * ones(m) costs m squarings and one multiplication, so a
    block of n ones costs about n squarings in all; ones(m+1) = ones(m)^2 * x adds the
    odd bits of n. Every length the ladder passes through is memoised, so a shorter run
    of ones is free once a longer one has been built through its length.
    """
    memo = {1: x}

    def get_ones(n):
        if n in memo:
            return memo[n]
        v = memo[1]
        have = 1
        for b in bin(n)[2:][1:]:
            target = have * 2
            if target in memo:
                v = memo[target]
            else:
                v = f.mul(f.sqr_n(v, have), v)
                memo[target] = v
            have = target
            if b == "1":
                target = have + 1
                if target in memo:
                    v = memo[target]
                else:
                    v = f.mul(f.sqr(v), x)
                    memo[target] = v
                have = target
        return v

    acc = None
    for value, length in runs_of(e):
        if acc is not None:
            acc = f.sqr_n(acc, length)
        if value == "1":
            block = get_ones(length)
            acc = block if acc is None else f.mul(acc, block)
    return acc


def window_binary(f, x, e, w):
    """2^w-ary: precompute the odd powers x^1, x^3, ... x^(2^w - 1), then scan."""
    bits = bin(e)[2:]
    x2 = f.sqr(x)
    odd = {1: x}
    for k in range(3, 2 ** w, 2):
        odd[k] = f.mul(odd[k - 2], x2)
    acc = None
    i = 0
    while i < len(bits):
        if bits[i] == "0":
            acc = f.sqr(acc) if acc is not None else None
            i += 1
            continue
        # longest window of at most w bits that ends in a 1
        j = min(i + w, len(bits))
        while bits[j - 1] == "0":
            j -= 1
        chunk = int(bits[i:j], 2)
        if acc is None:
            acc = odd[chunk]
        else:
            acc = f.mul(f.sqr_n(acc, j - i), odd[chunk])
        i = j
    return acc


def measure(p, chain, label, **kw):
    """Run one chain on 200 random a, count the operations of the first, check them all."""
    rng = random.Random(7)
    counts = None
    bad = 0
    for n in range(200):
        a = rng.randrange(1, p)
        f = Field(p)
        got = chain(f, a, p - 2, **kw) if kw else chain(f, a, p - 2)
        if got != pow(a, -1, p):
            bad += 1
        if n == 0:
            counts = (f.S, f.M)
    return label, counts[0], counts[1], bad


for p, name in ((P521, "P-521"), (P384, "P-384")):
    e = p - 2
    bits = bin(e)[2:]
    ones = [length for value, length in runs_of(e) if value == "1"]
    print(f"## {name}: p has {p.bit_length()} bits; the Fermat exponent p-2 has {len(bits)} bits")
    print(f"   p-2: {bits.count('1')} bits set, {len(ones)} runs of ones, longest run {max(ones)}")
    rows = [
        measure(p, naive_binary, "naive square-and-multiply"),
        measure(p, block_chain, "blocks of ones, reused"),
        measure(p, window_binary, "4-bit window", w=4),
        measure(p, window_binary, "5-bit window", w=5),
    ]
    for label, S, M, bad in rows:
        flag = "ok" if bad == 0 else f"MISMATCHES {bad}"
        print(f"   {label:<28} {S:>4} squarings {M:>4} multiplications   "
              f"vs pow(a,-1,p) on 200 random a: {flag}")
    print()

print("## against the question's figure for P-521, 520 squarings and about 15 multiplications")
_, S, M, bad = measure(P521, block_chain, "blocks")
print(f"   blocks of ones: {S} squarings, {M} multiplications, control {'ok' if bad == 0 else 'FAILED'}")
print(f"   squarings: question 520, measured {S} -> {'agrees' if S == 520 else 'differs'}")
print(f"   multiplications: question about 15, measured {M} -> "
      f"{'within range' if 10 <= M <= 20 else 'outside'}")
print()

print("## the note's own square-root exponents, for comparison")
f = Field(P521)
rng = random.Random(11)
bad = 0
for _ in range(200):
    a = rng.randrange(1, P521)
    g = Field(P521)
    r = g.sqr_n(a, 519)
    if pow(a, (P521 + 1) // 4, P521) != r:
        bad += 1
    S521 = (g.S, g.M)
print(f"   P-521 root (p+1)/4 == 2^519: {(P521 + 1) // 4 == 2**519}; "
      f"executed {S521[0]} squarings, {S521[1]} multiplications, "
      f"matches pow(a,(p+1)/4,p) on 200 random a: {'ok' if bad == 0 else f'MISMATCHES {bad}'}")

r384 = (P384 + 1) // 4
rng = random.Random(13)
bad = 0
S384 = None
for n in range(200):
    a = rng.randrange(1, P384)
    g = Field(P384)
    got = block_chain(g, a, r384)
    if got != pow(a, r384, P384):
        bad += 1
    if n == 0:
        S384 = (g.S, g.M)
print(f"   P-384 root (p+1)/4 has {r384.bit_length()} bits, {bin(r384).count('1')} set; "
      f"blocks give {S384[0]} squarings, {S384[1]} multiplications, "
      f"matches pow(a,(p+1)/4,p) on 200 random a: {'ok' if bad == 0 else f'MISMATCHES {bad}'}")
