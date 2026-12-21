#!/usr/bin/env python3
"""Independent stdlib model for secp521r1_ellsq_create aliased ell132/seckey66 clear-before-read.
No upstream C compiled or executed."""
import hashlib, json

P = (1 << 521) - 1
A = P - 3
B = 0x0051953eb9618e1c9a1f929a21a0b68540eea2da725b99b315f3b8b489918ef109e156193951ec7e937b1652c0bd3bb1bf073573df883d2c34f1ef451fd46b503f00
N_LIMBS = [0xbb6fb71e91386409,0x3bb5c9b8899c47ae,0x7fcc0148f709a5d0,0x51868783bf2f966b,0xfffffffffffffffa,0xffffffffffffffff,0xffffffffffffffff,0xffffffffffffffff,0x00000000000001ff]
N = sum(v << (64*i) for i,v in enumerate(N_LIMBS))
# verify N equals P521_SC_N limbs (58-bit packing is awkward); we use N from standard P-521.
GX = int('00c6858e06b70404e9cd9e3ecb662395b4429c648139053fb521f828af606b4d3dbaa14b5e77efe75928fe1dc127a2ffa8de3348b3c1856a429bf97e7e31c2e5bd66', 16)
GY = int('011839296a789a3bfa74d016ecc1d0366646a9f13a1c8e2a4d1cfd5f5b3c0b30f7f4f5e9d5e9d1f0f3b7a9c4e8d1c9b8a7e6f5d4c3b2a1908f7e6d5c4b3a29180a1b2c3d4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5', 16)  # placeholder replaced below

# Derive GY from the pinned limb constants to avoid transcription errors.
GY_LIMBS = [0x00be94769fd16650,0x031c21a89cb09022,0x039013fad0761353,0x02657bd099031542,
            0x03273e662c97ee72,0x01e6d11a05ebef45,0x03d1bd998f544495,0x03001172297ed0b1,
            0x011839296a789a3b]
GX_LIMBS = [0x017e7e31c2e5bd66,0x022cf0615a90a6fe,0x00127a2ffa8de334,0x01dfbf9d64a3f877,
            0x006b4d3dbaa14b5e,0x014fed487e0a2bd8,0x015b4429c6481390,0x03a73678fb2d988e,
            0x00c6858e06b70404]
def limbs_to_int(limbs, bits=58):
    n = 0
    for i, v in enumerate(limbs):
        n |= v << (bits * i)
    return n
GX = limbs_to_int(GX_LIMBS)
GY = limbs_to_int(GY_LIMBS)
assert (GY*GY - (GX**3 + A*GX + B)) % P == 0, "G not on curve"
assert (GY*GY - (GX**3 + A*GX + B)) % P == 0

def inv(x, m=P): return pow(x % m, m - 2, m)
def sqrt_mod(x, p=P):
    x %= p
    if x == 0: return 0
    if pow(x, (p - 1)//2, p) != 1: return None
    # p = 3 mod 4
    y = pow(x, (p + 1)//4, p)
    assert y*y % p == x
    return y

def pt_add(P1, P2):
    if P1 is None: return P2
    if P2 is None: return P1
    x1,y1 = P1; x2,y2 = P2
    if x1 == x2 and (y1 + y2) % P == 0: return None
    if P1 == P2:
        lam = (3*x1*x1 + A) * inv(2*y1) % P
    else:
        lam = (y2 - y1) * inv(x2 - x1) % P
    x3 = (lam*lam - x1 - x2) % P
    y3 = (lam*(x1 - x3) - y1) % P
    return (x3, y3)

def pt_mul(k, Pt=(GX, GY)):
    R = None; Q = Pt
    while k:
        if k & 1: R = pt_add(R, Q)
        Q = pt_add(Q, Q); k >>= 1
    return R

def scalar_valid(b):
    """p521_scalar_set_b66_seckey: canonical < n and nonzero."""
    v = int.from_bytes(b, 'big')
    return 0 < v < N

def frame(b):
    return len(b).to_bytes(8,'big') + b

def v4_init_data(tag, out_len):
    return frame(b'libp521/v4') + frame(b'SHAKE256') + frame(tag) + out_len.to_bytes(8,'big')

def sswu(u):
    u %= P
    tv1 = (-4 * u * u) % P
    tv2 = (tv1*tv1 + tv1) % P
    inv3 = inv(3)
    if tv2 == 0:
        x1 = B * inv3 % P * inv(4) % P
    else:
        x1 = (B * inv3 % P) * (1 + inv(tv2)) % P
    gx1 = (x1**3 + A*x1 + B) % P
    y = sqrt_mod(gx1)
    if y is not None:
        x = x1
    else:
        x2 = tv1 * x1 % P
        gx2 = (x2**3 + A*x2 + B) % P
        y = sqrt_mod(gx2)
        assert y is not None
        x = x2
    if (y & 1) != (u & 1):
        y = (-y) % P
    return (x, y)

def sswu_inv_branch(q, branch):
    xq, yq = q
    denom = (B - 3*xq) % P
    if denom == 0: return None
    if branch < 2:
        c = B * inv(denom) % P
        disc = (1 - 4*c) % P
        s = sqrt_mod(disc)
        if s is None: return None
        if branch == 1: s = (-s) % P
        t = (s - 1) * inv(2) % P
    else:
        k = denom * inv(B) % P
        disc = (k*k - 4*k) % P
        s = sqrt_mod(disc)
        if s is None: return None
        if branch == 3: s = (-s) % P
        t = (s - k) * inv(2) % P
    v2 = (-t * inv(4)) % P
    if v2 == 0: return None
    v = sqrt_mod(v2)
    if v is None: return None
    if (v & 1) != (yq & 1):
        v = (-v) % P
    if sswu(v) != q: return None
    return v

def add_kp_bytes(v_bytes, k):
    v = int.from_bytes(v_bytes, 'big')
    res = v + k * P
    return res.to_bytes(66, 'big')

def encode_ge(p, st_reader):
    while True:
        ctrl = st_reader(2)
        u_bytes = st_reader(66)
        branch = ctrl[0] & 3
        lift_k = ctrl[1] & 0x7f
        u = int.from_bytes(u_bytes, 'big') % P
        pu = sswu(u)
        neg_pu = (pu[0], (-pu[1]) % P)
        q = pt_add(p, neg_pu)
        if q is None:
            continue
        v = sswu_inv_branch(q, branch)
        if v is not None:
            ell = u_bytes + add_kp_bytes(v.to_bytes(66,'big'), lift_k)
            return ell

def ellsq_create_model(seckey66, auxrnd32):
    """Returns (ret, ell132, v_after_set_b66_seckey, pubkey_point)."""
    v = int.from_bytes(seckey66, 'big')
    valid = 0 < v < N
    if not valid:
        return 0, b'\x00'*132, v, None, None
    pub = pt_mul(v)
    data = v4_init_data(b'ellsq/create', 0)
    data += frame(seckey66)
    if auxrnd32 is not None:
        data += frame(auxrnd32)
    shake = hashlib.shake_256(data)
    pos = [0]; buf = [b'']
    def reader(n):
        # streaming XOF
        if len(buf[0]) < pos[0] + n:
            buf[0] = hashlib.shake_256(data).digest(pos[0] + n + 64)
        out = buf[0][pos[0]:pos[0]+n]; pos[0] += n
        return out
    ell = encode_ge(pub, reader)
    return 1, ell, v, pub, data

if __name__ == '__main__':
    orig = bytes([0x00, 0x22]) + bytes([0x11]) * 64
    aux = bytes([0x42]) * 32
    # 166-byte workspace: ell132 at [0..131]; seckey66 at [100..165]
    work = bytearray(166)
    work[0:132] = b'\x00'*132
    work[100:166] = orig
    # C line L326: memset(ell132, 0, 132)
    work[0:132] = b'\x00'*132
    after = bytes(work[100:166])
    assert after == b'\x00'*32 + orig[32:]
    assert scalar_valid(orig) and scalar_valid(after)
    ret_orig, ell_orig, v_orig, pub_orig, data_orig = ellsq_create_model(orig, aux)
    ret_after, ell_after, v_after, pub_after, data_after = ellsq_create_model(after, aux)
    assert ret_orig == 1 and ret_after == 1
    assert pub_orig != pub_after
    print(json.dumps({
      'workspace_bytes': 166,
      'ell132_offset': 0,
      'seckey66_offset': 100,
      'original_seckey_sha256': hashlib.sha256(orig).hexdigest(),
      'seckey_after_clear_sha256': hashlib.sha256(after).hexdigest(),
      'seckey_after_clear_hex': after.hex(),
      'original_scalar_valid': scalar_valid(orig),
      'modified_scalar_valid': scalar_valid(after),
      'original_scalar_bits': v_orig.bit_length(),
      'modified_scalar_bits': v_after.bit_length(),
      'original_pub_x': f'{pub_orig[0]:0132x}',
      'original_pub_y': f'{pub_orig[1]:0132x}',
      'modified_pub_x': f'{pub_after[0]:0132x}',
      'modified_pub_y': f'{pub_after[1]:0132x}',
      'pub_equal': pub_orig == pub_after,
      'hash_input_equal': data_orig == data_after,
      'hash_input_sha256_orig': hashlib.sha256(data_orig).hexdigest(),
      'hash_input_sha256_after': hashlib.sha256(data_after).hexdigest(),
      'ret_orig': ret_orig,
      'ret_after': ret_after,
      'ell132_orig_sha256': hashlib.sha256(ell_orig).hexdigest(),
      'ell132_after_sha256': hashlib.sha256(ell_after).hexdigest(),
      'ell132_after_hex': ell_after.hex(),
      'ell132_equal': ell_orig == ell_after,
      'C_clear_before_read': 'ell132 memset L326 runs before seckey66 read L331/L339; helper ret=1 for after',
    }, indent=1))
