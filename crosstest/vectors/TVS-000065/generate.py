#!/usr/bin/env python3
"""Clean-room MIT shrincs-vector/1 generator for TVS-000065.

Generates 32 deterministic NIST P-521 / libsecp521r1 test vectors using only
Python 3 standard library (hashlib.shake_256 + exact integer arithmetic;
zero untrusted upstream code executed):
  - packed66 valid boundary encodings (x=0, x=p-1, G, 2G, -G, kG)
  - packed66 invalid rejections (x=p all-ones, reserved bits, non-residue x)
  - libp521/v4 length-framed SHAKE256 domain-separation vectors
  - 528-bit wide scalar reduction mod n (p521_scalar_set_b66_wide boundaries)
"""
import hashlib
import json
import pathlib
import sys

# Pinned NIST P-521 parameters (FIPS 186-5 / SP 800-186 / libsecp521r1 5576d1da)
P = (1 << 521) - 1
A = P - 3
B = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
N = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
GX = 0x00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66
GY = 0x011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650


def is_on_curve(x: int, y: int) -> bool:
    return (0 <= x < P) and (0 < y < P) and ((y * y - (x * x * x + A * x + B)) % P == 0)


def ec_add(p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    x1, y1 = p1
    x2, y2 = p2
    if x1 == x2:
        if (y1 + y2) % P == 0:
            return None
        lam = ((3 * x1 * x1 + A) * pow(2 * y1, P - 2, P)) % P
    else:
        lam = ((y2 - y1) * pow(x2 - x1, P - 2, P)) % P
    x3 = (lam * lam - x1 - x2) % P
    y3 = (lam * (x1 - x3) - y1) % P
    return (x3, y3)


def ec_mul(k: int, pt):
    r = None
    add = pt
    k %= N
    while k:
        if k & 1:
            r = ec_add(r, add)
        add = ec_add(add, add)
        k >>= 1
    return r


def packed66_encode(x: int, y: int) -> bytes:
    assert is_on_curve(x, y)
    b = bytearray(x.to_bytes(66, "big"))
    assert (b[0] & 0xFE) == 0
    if y & 1:
        b[0] |= 0x80
    return bytes(b)


def packed66_decode(buf: bytes):
    if len(buf) != 66:
        return None
    if (buf[0] & 0x7E) != 0:
        return None
    y_odd = (buf[0] >> 7) & 1
    x_bytes = bytearray(buf)
    x_bytes[0] &= 0x01
    x = int.from_bytes(x_bytes, "big")
    if x >= P:
        return None
    rhs = (pow(x, 3, P) + A * x + B) % P
    if rhs == 0:
        return None
    y = pow(rhs, (P + 1) // 4, P)
    if (y * y) % P != rhs:
        return None
    if (y & 1) != y_odd:
        y = P - y
    assert is_on_curve(x, y)
    return (x, y)


def frame(data: bytes) -> bytes:
    return len(data).to_bytes(8, "big") + data


def shake256_v4(tag: bytes, out_len: int, frames: list[bytes]) -> bytes:
    h = hashlib.shake_256()
    h.update(frame(b"libp521/v4"))
    h.update(frame(b"SHAKE256"))
    h.update(frame(tag))
    h.update(out_len.to_bytes(8, "big"))
    for f in frames:
        h.update(frame(f))
    return h.digest(out_len)


def build_vectors() -> list[dict]:
    vecs = []
    G = (GX, GY)
    assert is_on_curve(*G)
    assert ec_mul(N, G) is None

    # 1. packed66-valid-boundary (8 vectors)
    y0_root = pow(B, (P + 1) // 4, P)
    y0_even = y0_root if (y0_root & 1) == 0 else P - y0_root
    y0_odd = P - y0_even
    ypm1_root = pow((B + 2) % P, (P + 1) // 4, P)
    ypm1_even = ypm1_root if (ypm1_root & 1) == 0 else P - ypm1_root
    ypm1_odd = P - ypm1_even

    valid_cases = [
        ("x0-even-all-zeros", (0, y0_even)),
        ("x0-odd", (0, y0_odd)),
        ("x-pm1-even", (P - 1, ypm1_even)),
        ("x-pm1-odd", (P - 1, ypm1_odd)),
        ("generator-G", G),
        ("double-2G", ec_mul(2, G)),
        ("neg-G", (GX, P - GY)),
        ("scalar-0x0123456789abcdef-G", ec_mul(0x0123456789ABCDEF, G)),
    ]
    for name, (x, y) in valid_cases:
        enc = packed66_encode(x, y)
        dec = packed66_decode(enc)
        assert dec == (x, y)
        vecs.append({
            "id": f"TVS-000065-{len(vecs)+1:02d}",
            "category": "packed66-valid-boundary",
            "name": name,
            "input": {"packed66_hex": enc.hex()},
            "expected": {
                "ok": True,
                "x_hex": x.to_bytes(66, "big").hex(),
                "y_hex": y.to_bytes(66, "big").hex(),
                "y_odd": bool(y & 1),
                "roundtrip_hex": enc.hex(),
            },
        })

    # 2. packed66-invalid-reject (8 vectors)
    # Find first 2 non-residue x values > 0
    non_qr_xs = []
    cx = 1
    while len(non_qr_xs) < 2:
        rhs = (pow(cx, 3, P) + A * cx + B) % P
        if pow(rhs, (P - 1) // 2, P) == P - 1:
            non_qr_xs.append(cx)
        cx += 1

    invalid_cases = [
        ("x-eq-p-even", b"\x01" + b"\xff" * 65, "x >= p (all-ones limb)"),
        ("x-eq-p-odd", b"\x81" + b"\xff" * 65, "x >= p (all-ones limb, odd flag)"),
        ("reserved-bit-1", b"\x02" + b"\x00" * 65, "nonzero reserved bit 1"),
        ("reserved-bit-6", b"\x40" + b"\x00" * 65, "nonzero reserved bit 6"),
        ("reserved-all-even", b"\x7e" + b"\x00" * 65, "all reserved bits set"),
        ("reserved-all-odd", b"\xfe" + b"\x00" * 65, "all reserved bits set with odd flag"),
        (f"non-residue-x-{non_qr_xs[0]}", non_qr_xs[0].to_bytes(66, "big"), "x^3 - 3x + b not QR mod p"),
        (f"non-residue-x-{non_qr_xs[1]}", non_qr_xs[1].to_bytes(66, "big"), "x^3 - 3x + b not QR mod p"),
    ]
    for name, raw, reason in invalid_cases:
        assert packed66_decode(raw) is None
        vecs.append({
            "id": f"TVS-000065-{len(vecs)+1:02d}",
            "category": "packed66-invalid-reject",
            "name": name,
            "input": {"packed66_hex": raw.hex()},
            "expected": {"ok": False, "reason": reason},
        })

    # 3. shake256-v4-framing (8 vectors)
    g_enc = packed66_encode(*G)
    v4_cases = [
        ("schnorr-aux-zero32", b"schnorr/aux", 66, [b"\x00" * 32]),
        ("schnorr-nonce-basic", b"schnorr/nonce", 66, [b"\x11" * 66, g_enc, b"shrincs-p521-test"]),
        ("schnorr-challenge-basic", b"schnorr/challenge", 66, [g_enc, g_enc, b"shrincs-p521-test"]),
        ("sp-label-m0", b"sp/label", 66, [b"\x22" * 66, (0).to_bytes(4, "big")]),
        ("sp-sharedsecret-k0", b"sp/sharedsecret", 66, [b"\x33" * 66, (0).to_bytes(4, "big")]),
        ("hd-master-seed32", b"hd/master", 130, [b"\x44" * 32]),
        ("hd-hardened-idx0", b"hd/hardened", 130, [b"\x55" * 66, b"\x66" * 64, (0x80000000).to_bytes(4, "big")]),
        ("musig-list-2keys", b"musig/list", 64, [g_enc + packed66_encode(*ec_mul(2, G))]),
    ]
    for name, tag, out_len, frames in v4_cases:
        out = shake256_v4(tag, out_len, frames)
        exp = {"ok": True, "output_hex": out.hex()}
        if out_len == 66:
            exp["mod_n_hex"] = (int.from_bytes(out, "big") % N).to_bytes(66, "big").hex()
        vecs.append({
            "id": f"TVS-000065-{len(vecs)+1:02d}",
            "category": "shake256-v4-framing",
            "name": name,
            "input": {
                "tag": tag.decode(),
                "out_len": out_len,
                "frames_hex": [f.hex() for f in frames],
            },
            "expected": exp,
        })

    # 4. scalar-wide-reduction (8 vectors)
    ch_bytes = shake256_v4(b"schnorr/challenge", 66, [g_enc, g_enc, b"wide-reduction-test"])
    wide_cases = [
        ("zero", 0),
        ("one", 1),
        ("n-minus-1", N - 1),
        ("exact-n", N),
        ("n-plus-1", N + 1),
        ("2pow521-minus-1", (1 << 521) - 1),
        ("2pow528-minus-1", (1 << 528) - 1),
        ("shake256-challenge-66B", int.from_bytes(ch_bytes, "big")),
    ]
    for name, val in wide_cases:
        in_hex = val.to_bytes(66, "big").hex()
        red = val % N
        vecs.append({
            "id": f"TVS-000065-{len(vecs)+1:02d}",
            "category": "scalar-wide-reduction",
            "name": name,
            "input": {"wide66_hex": in_hex},
            "expected": {
                "ok": True,
                "reduced66_hex": red.to_bytes(66, "big").hex(),
                "is_zero": red == 0,
            },
        })

    assert len(vecs) == 32
    return vecs


def main():
    out_path = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path(__file__).with_name("vectors.jsonl")
    vecs = build_vectors()
    with out_path.open("w", encoding="utf-8") as f:
        for v in vecs:
            f.write(json.dumps(v, sort_keys=True) + "\n")
    print(f"Wrote {len(vecs)} deterministic shrincs-vector/1 rows to {out_path}")


if __name__ == "__main__":
    main()
