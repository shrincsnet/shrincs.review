#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Independent recomputation script for TVS-000077 (TASK-045390).

Completely separate from generate.py. Recomputes every vector's 35 WOTS+TW
chain indexes using TWO independent formulas (base-16 division/modulo and
FIPS-205 shifted-byte bit extraction) and recomputes every row's 16-byte
wots_tw_pubkey_from_sig via stdlib hashlib.sha256. Enforces exact vector count
(545), required observed outputs from all 4 routines, shard integrity against
lane_provenance.json, coverage invariants, and a 210-case adjacent-index
perturbation control.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
import sys
from pathlib import Path

sys.dont_write_bytecode = True

EXPECTED_VECTOR_COUNT = 545


def fips205_base2b(buf: bytes, b: int, count: int) -> list[int]:
    """Direct bit-stream extraction matching FIPS 205 Algorithm 4."""
    bitstr = "".join(f"{byte:08b}" for byte in buf)
    needed = b * count
    if len(bitstr) < needed:
        bitstr += "0" * (needed - len(bitstr))
    return [int(bitstr[i * b : (i + 1) * b], 2) for i in range(count)]


def map_direct_divmod(msg: bytes) -> tuple[int, int, list[int]]:
    nibbles: list[int] = []
    for byte in msg:
        hi, lo = divmod(byte, 16)
        nibbles.extend((hi, lo))
    s = sum(nibbles)
    c = 480 - s
    c2 = c % 16
    c1 = (c // 16) % 16
    c0 = c // 256
    return s, c, nibbles + [c0, c1, c2]


def map_fips205_shifted(msg: bytes) -> list[int]:
    m_digits = fips205_base2b(msg, 4, 32)
    csum = (480 - sum(m_digits)) << 4
    csum_bytes = csum.to_bytes(2, "big")
    c_digits = fips205_base2b(csum_bytes, 4, 3)
    return m_digits + c_digits


def thash_independent(pk_seed: bytes, adrs: bytes, body: bytes) -> bytes:
    h = hashlib.sha256()
    h.update(pk_seed)
    h.update(b"\x00" * 48)
    h.update(adrs)
    h.update(body)
    return h.digest()[:16]


def recover_pk_independent(
    sig: bytes,
    indexes: list[int],
    pk_seed: bytes,
    layer: int,
    tree: int,
    keypair: int,
) -> bytes:
    parts: list[bytes] = []
    for chain in range(35):
        val = sig[chain * 16 : (chain + 1) * 16]
        for h_idx in range(indexes[chain], 15):
            adrs = struct.pack(">BQBIII", layer, tree, 0, keypair, chain, h_idx)
            val = thash_independent(pk_seed, adrs, val)
        parts.append(val)
    pk_adrs = struct.pack(">BQBIII", layer, tree, 1, keypair, 0, 0)
    return thash_independent(pk_seed, pk_adrs, b"".join(parts))


def collect_shards(vec_dir: Path) -> list[Path]:
    files = [vec_dir / "vectors.jsonl"]
    files.extend(sorted(p for p in vec_dir.glob("vectors-*.jsonl")))
    return files


def verify_provenance(vec_dir: Path, shards: list[Path]) -> None:
    prov_path = vec_dir / "lane_provenance.json"
    assert prov_path.is_file(), f"Missing {prov_path}"
    prov = json.loads(prov_path.read_text(encoding="utf-8"))
    assert prov["vector_count"] == EXPECTED_VECTOR_COUNT
    assert prov["disagreements"] == 0
    by_name = {p.name: p for p in shards}
    prov_shards = {s["file"]: s for s in prov["shards"]}
    assert set(by_name.keys()) == set(prov_shards.keys()), "Shard file set mismatch vs lane_provenance.json"
    for name, path in by_name.items():
        raw = path.read_bytes()
        meta = prov_shards[name]
        assert len(raw) == meta["bytes"], f"{name}: byte size mismatch vs provenance"
        assert len(raw) <= 262144, f"{name}: exceeds 262144 bytes"
        assert hashlib.sha256(raw).hexdigest() == meta["sha256"], f"{name}: sha256 mismatch vs provenance"
        assert len(raw.decode("utf-8").splitlines()) == meta["lines"], f"{name}: line count mismatch"


def main() -> int:
    ap = argparse.ArgumentParser(description="Independently verify all TVS-000077 vectors.")
    ap.add_argument("vec_dir", nargs="?", default=str(Path(__file__).resolve().parent))
    ap.add_argument(
        "--allow-unobserved",
        action="store_true",
        help="Allow spec-only shards without observed lane outputs or lane_provenance.json",
    )
    args = ap.parse_args()

    vec_dir = Path(args.vec_dir)
    shards = collect_shards(vec_dir)
    if not args.allow_unobserved:
        verify_provenance(vec_dir, shards)

    keys: dict[str, dict] = {}
    vectors: list[dict] = []

    for sp in shards:
        for line in sp.read_text(encoding="utf-8").splitlines():
            if not line.strip():
                continue
            obj = json.loads(line)
            if obj.get("kind") == "key":
                keys[obj["key"]] = obj
            else:
                vectors.append(obj)

    assert len(vectors) == EXPECTED_VECTOR_COUNT, f"Expected {EXPECTED_VECTOR_COUNT} vectors, got {len(vectors)}"
    assert "tvs77-wots-tw-ctx-0" in keys, "Missing context key row"
    ctx = keys["tvs77-wots-tw-ctx-0"]
    fixed_sig = bytes.fromhex(ctx["fixed_sig"])
    assert len(fixed_sig) == 560

    seen_checksums: set[int] = set()
    seen_messages: set[str] = set()
    nibble_hit_0 = [False] * 32
    nibble_hit_15 = [False] * 32
    isolated_0 = [False] * 32
    isolated_15 = [False] * 32
    saw_all_zero = False
    saw_all_ff = False
    carry_checks: dict[int, list[int]] = {}
    by_id: dict[str, dict] = {}
    observed_rows = 0

    for row in vectors:
        vid = row["id"]
        by_id[vid] = row
        inp = row["input"]
        exp = row["expected"]
        msg_hex = inp["message"]
        msg = bytes.fromhex(msg_hex)
        pk_seed = bytes.fromhex(inp["pk_seed"])
        layer = int(inp["layer"])
        tree = int(inp["tree_address"])
        keypair = int(inp["keypair_index"])

        assert msg_hex not in seen_messages, f"Duplicate message in {vid}"
        seen_messages.add(msg_hex)
        assert pk_seed == bytes.fromhex(ctx["pubkey"])
        assert layer == ctx["layer"] and tree == ctx["tree_address"] and keypair == ctx["keypair_index"]

        s, c, idx_div = map_direct_divmod(msg)
        idx_fips = map_fips205_shifted(msg)
        assert idx_div == idx_fips, f"Direct vs FIPS-205 mismatch on {vid}"
        assert s == exp["digit_sum"] and c == exp["checksum"], f"Sum/checksum mismatch on {vid}"
        assert idx_div == exp["indexes"], f"Indexes mismatch on {vid}"

        pk = recover_pk_independent(fixed_sig, idx_div, pk_seed, layer, tree, keypair)
        assert pk.hex() == exp["wots_pk"], f"wots_pk mismatch on {vid}"

        obs = row.get("observed")
        if obs is None:
            if not args.allow_unobserved:
                raise AssertionError(f"{vid}: missing required `observed` field")
        else:
            observed_rows += 1
            for lane in ("bip_impl_plain", "bip_impl_alt", "net_wallet"):
                assert obs[lane]["indexes"] == exp["indexes"], f"{vid}: {lane} indexes mismatch"
                assert obs[lane]["wots_pk"] == exp["wots_pk"], f"{vid}: {lane} wots_pk mismatch"
            assert obs["net_node"]["msg_nibbles"] == exp["indexes"][:32], f"{vid}: net_node msg_nibbles mismatch"
            assert obs["net_node"]["wots_pk"] == exp["wots_pk"], f"{vid}: net_node wots_pk mismatch"

        seen_checksums.add(c)
        if msg == b"\x00" * 16:
            saw_all_zero = True
        if msg == b"\xff" * 16:
            saw_all_ff = True
        for pos in range(32):
            if idx_div[pos] == 0:
                nibble_hit_0[pos] = True
            if idx_div[pos] == 15:
                nibble_hit_15[pos] = True
        if row.get("class") == "nibble-zero":
            pos = row["meta"]["isolated_nibble_pos"]
            assert idx_div[pos] == 0 and all(idx_div[j] == 15 for j in range(32) if j != pos)
            isolated_0[pos] = True
        if row.get("class") == "nibble-max":
            pos = row["meta"]["isolated_nibble_pos"]
            assert idx_div[pos] == 15 and all(idx_div[j] == 0 for j in range(32) if j != pos)
            isolated_15[pos] = True
        if c in (0, 15, 16, 255, 256, 260, 480) and vid.startswith("TVS-000077/csum-"):
            carry_checks[c] = idx_div[32:]

    assert seen_checksums == set(range(481)), f"Missing checksums: {set(range(481)) - seen_checksums}"
    assert saw_all_zero and saw_all_ff, "Missing all-0x00 or all-0xff message"
    assert all(nibble_hit_0) and all(nibble_hit_15), "Missing 0 or 15 at some nibble position"
    assert all(isolated_0) and all(isolated_15), "Missing isolated 0 or 15 nibble row"
    assert carry_checks[0] == [0, 0, 0]
    assert carry_checks[15] == [0, 0, 15] and carry_checks[16] == [0, 1, 0]
    assert carry_checks[255] == [0, 15, 15] and carry_checks[256] == [1, 0, 0]
    assert carry_checks[260] == [1, 0, 4]
    assert carry_checks[480] == [1, 14, 0]

    # Independent adjacent-index perturbation control: replacing any single chain's
    # index with one adjacent value (+1 when < 15, -1 when == 15) on all 6
    # boundary/carry rows (210 mutations) must alter wots_pk.
    idx_ctrl_total = 0
    idx_ctrl_changed = 0
    for csum in (0, 15, 16, 255, 256, 480):
        row = by_id[f"TVS-000077/csum-{csum:03d}"]
        base_idx = list(row["expected"]["indexes"])
        base_pk = row["expected"]["wots_pk"]
        pk_seed = bytes.fromhex(row["input"]["pk_seed"])
        for chain in range(35):
            idx_ctrl_total += 1
            alt_idx = list(base_idx)
            alt_idx[chain] = alt_idx[chain] + 1 if alt_idx[chain] < 15 else alt_idx[chain] - 1
            mut_pk = recover_pk_independent(
                fixed_sig,
                alt_idx,
                pk_seed,
                int(row["input"]["layer"]),
                int(row["input"]["tree_address"]),
                int(row["input"]["keypair_index"]),
            ).hex()
            assert mut_pk != base_pk, f"Index perturbation control failed at c={csum} chain={chain}"
            idx_ctrl_changed += 1

    report = {
        "verified": True,
        "shards": [p.name for p in shards],
        "vector_count": len(vectors),
        "observed_rows_verified": observed_rows,
        "unique_messages": len(seen_messages),
        "checksum_values_covered": len(seen_checksums),
        "all_zero_present": saw_all_zero,
        "all_ff_present": saw_all_ff,
        "nibble_positions_hitting_0": sum(nibble_hit_0),
        "nibble_positions_hitting_15": sum(nibble_hit_15),
        "isolated_nibble_zero_rows": sum(isolated_0),
        "isolated_nibble_max_rows": sum(isolated_15),
        "carry_boundaries": carry_checks,
        "adjacent_index_perturbation_control": f"{idx_ctrl_changed}/{idx_ctrl_total}",
    }
    print(json.dumps(report, indent=2, sort_keys=True))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
