"""Static byte-layout and arithmetic model for TASK-934472 (FND-160513):
secp521r1_musig_aggnonce_parse memsets its 268-byte output before parsing an
aliased in132.

Models p521/src/modules/musig/session_impl.h:266 memset(nonce, 0, 268),
:270 parse of in132 == nonce->data, :274 p521_musig_aggnonce_save (magic
0xa8b7e852 and p521_ge_to_bytes_ext), and the load path at :158-177.
Independent Python; no upstream C is compiled or run.
"""
P = (1 << 521) - 1
B = 0x0051953eb9618e1c9a1f929a21a0b68540eea2da725b99b315f3b8b489918ef109e156193951ec7e937b1652c0bd3bb1bf073573df883d2c34f1ef451fd46b503f00
Gx = 0x00c6858e06b70404e9cd9e3ecb662395b4429c648139053fb521f828af606b4d3dbaa14b5e77efe75928fe1dc127a2ffa8de3348b3c1856a429bf97e7e31c2e5bd66
Gy = 0x011839296a789a3bc0045c8a5fb42c7d1bd998f54449579b446817afbd17273e662c97ee72995ef42640c550b9013fad0761353c7086a272c24088be94769fd16650
MAGIC = bytes([0xa8, 0xb7, 0xe8, 0x52])
INF_CANON = bytes([0x40]) + bytes(131)


def rhs(x):
    return (pow(x, 3, P) - 3 * x + B) % P


def inv(a):
    return pow(a, P - 2, P)


def add(p1, p2):
    x1, y1 = p1
    x2, y2 = p2
    if x1 == x2 and (y1 + y2) % P == 0:
        return None
    lam = ((3 * x1 * x1 - 3) * inv(2 * y1) if p1 == p2 else (y2 - y1) * inv(x2 - x1)) % P
    x3 = (lam * lam - x1 - x2) % P
    y3 = (lam * (x1 - x3) - y1) % P
    return (x3, y3)


def mul(pt, k):
    r = None
    base = pt
    while k:
        if k & 1:
            r = base if r is None else add(r, base)
        base = add(base, base)
        k >>= 1
    return r


def key_bytes(pt):
    x, y = pt
    return x.to_bytes(66, 'big') + y.to_bytes(66, 'big')


def packed66(pt):
    x, y = pt
    out = bytearray(x.to_bytes(66, 'big'))
    if y & 1:
        out[0] |= 0x80
    return bytes(out)


def parse_packed(pub66):
    """p521_eckey_pubkey_parse_packed (eckey_impl.h:23-39)."""
    assert len(pub66) == 66
    if pub66[0] & 0x7e:
        return None
    y_odd = (pub66[0] >> 7) & 1
    xb = bytes([pub66[0] & 0x01]) + pub66[1:]
    x = int.from_bytes(xb, 'big')
    if x >= P:
        return None
    r = rhs(x)
    if pow(r, (P - 1) // 2, P) != 1 and r != 0:
        return None
    y = pow(r, (P + 1) // 4, P)  # P == 3 mod 4
    if (y & 1) != y_odd:
        y = P - y
    return (x, y)


G = (Gx, Gy)
G2 = mul(G, 2)

print('b quadratic residue mod p (legendre == 1):', pow(B, (P - 1) // 2, P) == 1)
y0 = pow(B, (P + 1) // 4, P)  # P == 3 mod 4
print('y_even^2 == b mod p:', (y0 * y0 - B) % P == 0)
print('y_even is even:', y0 % 2 == 0)
P0 = (0, y0)
print('P0 on curve:', (y0 * y0 - rhs(0)) % P == 0)
print('P0 != G and P0 != 2G:', P0 != G and P0 != G2)
print('P0 y != 0:', y0 != 0)
print('0x00^66 parses to P0:', parse_packed(bytes(66)) == P0)
print('P0 is not the infinity sentinel encoding:', key_bytes(P0) != INF_CANON)

intended = packed66(G) + packed66(G2)
print('intended aggregate-nonce input length:', len(intended))
print('intended input is packed66(G)||packed66(2G):',
      intended == packed66(G) + packed66(G2))
print('intended halves parse to G and 2G:',
      parse_packed(intended[:66]) == G and parse_packed(intended[66:]) == G2)

# One 268-byte secp521r1_musig_aggnonce; caller passes in132 = nonce->data.
nonce = bytearray(268)
nonce[0:132] = intended
print('input before clear first bytes: %02x %02x' % (nonce[0], nonce[1]))
# session_impl.h:266 memset(nonce, 0, sizeof(*nonce)) (268 bytes)
nonce[:] = b'\x00' * 268
in132_after = bytes(nonce[0:132])
print('alias in132 after memset is all zero:', in132_after == bytes(132))
print('both halves are 0x00^66:',
      in132_after[0:66] == bytes(66) and in132_after[66:132] == bytes(66))
r0 = parse_packed(in132_after[0:66])
r1 = parse_packed(in132_after[66:132])
print('both parsed halves are P0:', r0 == P0 and r1 == P0)
print('parse returns 1 (both halves non-NULL):', r0 is not None and r1 is not None)

# Saved aggnonce: magic || to_bytes_ext(r0) || to_bytes_ext(r1). Normal points
# use p521_ge_to_bytes (x||y); infinity is 0x40||zeros.
def to_bytes_ext(pt):
    if pt is None:
        return INF_CANON
    return key_bytes(pt)


saved = MAGIC + to_bytes_ext(r0) + to_bytes_ext(r1)
print('saved aggnonce length:', len(saved), 'magic ok:', saved[:4] == MAGIC)
print('saved aggnonce encodes P0||P0:',
      saved[4:136] == key_bytes(P0) and saved[136:268] == key_bytes(P0))
print('saved aggnonce differs from intended:',
      saved[4:268] != key_bytes(G) + key_bytes(G2))

# Load path (session_impl.h:158-177): magic, sentinel check, x<p, y!=0,
# on-curve.  P0||P0 is accepted and is not the infinity sentinel.
halves_ok = all(
    saved[4 + 132 * i:4 + 132 * (i + 1)] != INF_CANON and
    int.from_bytes(saved[4 + 132 * i:4 + 132 * i + 66], 'big') < P and
    int.from_bytes(saved[4 + 132 * i + 66:4 + 132 * (i + 1)], 'big') < P and
    int.from_bytes(saved[4 + 132 * i + 66:4 + 132 * (i + 1)], 'big') != 0 and
    (int.from_bytes(saved[4 + 132 * i + 66:4 + 132 * (i + 1)], 'big') ** 2 -
     rhs(int.from_bytes(saved[4 + 132 * i:4 + 132 * i + 66], 'big'))) % P == 0
    for i in (0, 1))
print('saved aggnonce passes the load checks (not infinity sentinel):', halves_ok)

# nonce_process rejects only infinity halves (session_impl.h:537-539), so
# P0||P0 proceeds into the binding and R = U + b*V computations.
print('P0 halves are not set to infinity:', r0 is not None and r1 is not None)
print('P0 x hex:', key_bytes(P0)[:66].hex())
print('P0 y hex:', key_bytes(P0)[66:].hex())
