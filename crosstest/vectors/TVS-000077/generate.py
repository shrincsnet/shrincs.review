#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Clean-room MIT generator and 4-routine cross-test runner for TVS-000077 (TASK-045390).

Produces 545 original shrincs-vector/1 unit vectors across 4 sharded JSONL files
(each strictly below the 262,144-byte policy cap) covering:
  - Every WOTS+TW checksum value 0..=480 (481 rows), including all-0xff (c=0),
    all-0x00 (c=480), and checksum digit carries across 15/16 and 255/256.
  - Every one of the 32 message nibble positions isolated at 0 (among 31x15, c=15)
    and at 15 (among 31x0, c=465) (64 rows).
  - Fixed public seed, reachable R4 hypertree ADRS (layer=0, tree_address=0x0123456789
    fitting 36-bit layer-0 tree_index < 2^36, keypair_index=373 in 0..=511), and
    fixed deterministic 560-byte signature so every row also checks one full WOTS+TW
    public-key-from-signature recovery across all 35 chains.

Can run in two modes:
  1. Full 4-routine verification (--bip-impl, --bitcoin-dev, --bdk-shrincs):
     verifies git blob SHA-1s of the 8 directly referenced pinned files, compiles C++20
     node and offline Rust wallet harnesses into a temporary build dir, runs all
     4 pinned routines + matched 35-chain bit-flip controls, asserts 100% agreement,
     embeds all 4 verbatim observed outputs per row, and writes lane_provenance.json.
  2. Spec-only generation (--spec-only -o <fresh_dir>): writes expected values
     without observed fields (refuses to overwrite a directory holding
     lane_provenance.json so committed observed data is never silently stripped).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import platform
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any

sys.dont_write_bytecode = True

TVS_ID = "TVS-000077"
FORMAT = "shrincs-vector/1"
MAX_FILE_BYTES = 262144

# Fixed clean-room public parameters (MIT domain-separated SHA-256 derivations).
PK_SEED = hashlib.sha256(b"TVS-000077:pk_seed").digest()[:16]
LAYER = 0                    # hypertree layer 0 (valid range 0..=4)
TREE_ADDRESS = 0x0123456789  # 4886718345 (33-bit value < 2^36, reachable at layer 0)
KEYPAIR_INDEX = 373          # 9-bit XMSS leaf index (valid range 0..=511)
FIXED_SIG = b"".join(
    hashlib.sha256(f"TVS-000077:sig-chain:{i:02d}".encode("ascii")).digest()[:16]
    for i in range(35)
)

SL_WOTS_TW_HASH = 0
SL_WOTS_TW_PK = 1
WOTS_TW_CHECKSUM_MAX = 480

EXPECTED_BLOBS = {
    "PIN-R4-bip-impl:impl/shrincs.py": "414ed01cf03ab909cc4c3e1e248b890a33d9b04b",
    "PIN-R4-net-node:src/crypto/shrincs.cpp": "74d6838f409dd5d9856c448f94de7663683cc78b",
    "PIN-R4-net-node:src/crypto/shrincs.h": "16941605aee7d1070b8108bc58901f2144aadc83",
    "PIN-R4-net-node:src/crypto/sha256.cpp": "54bd9a59f9ef06fc5593708310c6bdbb8d4d3182",
    "PIN-R4-net-wallet:crates/shrincs/Cargo.toml": "3fa0ed93b4472eebaf529f2714be66d28b17f9d1",
    "PIN-R4-net-wallet:crates/shrincs/src/lib.rs": "c5267090cc03f4cbd3c64c1db4fcd3c5fb138258",
    "PIN-R4-net-wallet:crates/shrincs/src/wots.rs": "3b0d213eefd015cb38d0e433f6d4969aacf0a25b",
    "PIN-R4-net-wallet:crates/shrincs/src/hash.rs": "12023b83558dad81d2de04f46b3ab829cfb35bd2",
}

CONTROL_CHECKSUMS = (0, 15, 16, 255, 256, 480)


def git_blob_sha1(path: Path) -> str:
    data = path.read_bytes()
    header = f"blob {len(data)}\0".encode("ascii")
    return hashlib.sha1(header + data).hexdigest()


def pack_nibbles(nibbles: list[int]) -> bytes:
    assert len(nibbles) == 32
    out = bytearray(16)
    for i in range(16):
        hi, lo = nibbles[2 * i], nibbles[2 * i + 1]
        assert 0 <= hi <= 15 and 0 <= lo <= 15
        out[i] = (hi << 4) | lo
    return bytes(out)


def spec_adrs(height: int, index: int, adrs_type: int, w1: int = 0, w2: int = 0, w3: int = 0) -> bytes:
    return (
        height.to_bytes(1, "big")
        + index.to_bytes(8, "big")
        + adrs_type.to_bytes(1, "big")
        + w1.to_bytes(4, "big")
        + w2.to_bytes(4, "big")
        + w3.to_bytes(4, "big")
    )


def spec_thash(pk_seed: bytes, adrs: bytes, payload: bytes) -> bytes:
    return hashlib.sha256(pk_seed + bytes(48) + adrs + payload).digest()[:16]


def spec_wots_tw_map(msg: bytes) -> tuple[int, int, list[int]]:
    assert len(msg) == 16
    digits: list[int] = []
    for b in msg:
        digits.append(b >> 4)
        digits.append(b & 0x0F)
    digit_sum = sum(digits)
    checksum = WOTS_TW_CHECKSUM_MAX - digit_sum
    csum_digits = [(checksum >> 8) & 0x0F, (checksum >> 4) & 0x0F, checksum & 0x0F]
    return digit_sum, checksum, digits + csum_digits


def spec_wots_tw_pubkey_from_sig(sig: bytes, indexes: list[int]) -> bytes:
    assert len(sig) == 560 and len(indexes) == 35
    tips = bytearray(560)
    for chain_idx in range(35):
        node = sig[chain_idx * 16 : (chain_idx + 1) * 16]
        for step in range(indexes[chain_idx], 15):
            adrs = spec_adrs(LAYER, TREE_ADDRESS, SL_WOTS_TW_HASH, KEYPAIR_INDEX, chain_idx, step)
            node = spec_thash(PK_SEED, adrs, node)
        tips[chain_idx * 16 : (chain_idx + 1) * 16] = node
    pk_adrs = spec_adrs(LAYER, TREE_ADDRESS, SL_WOTS_TW_PK, KEYPAIR_INDEX, 0, 0)
    return spec_thash(PK_SEED, pk_adrs, bytes(tips))


def build_message_for_checksum(csum: int) -> bytes:
    """Deterministically build a 16-byte message whose 32 nibbles sum to 480 - csum.

    - csum == 0   -> all 32 nibbles are 15 (0xff * 16).
    - csum == 480 -> all 32 nibbles are 0  (0x00 * 16).
    - 1 <= csum <= 479: balanced base q = S // 32 with r = S % 32 increments
      placed starting at (csum * 7) % 32, so all 481 sweep messages are distinct
      from each other and from the 64 single-nibble isolation messages.
    """
    target_sum = WOTS_TW_CHECKSUM_MAX - csum
    q, r = divmod(target_sum, 32)
    nibbles = [q] * 32
    start = (csum * 7) % 32
    for k in range(r):
        nibbles[(start + k) % 32] = q + 1
    assert sum(nibbles) == target_sum
    return pack_nibbles(nibbles)


def classify_sweep(csum: int) -> str:
    if csum == 0:
        return "boundary-all-ff"
    if csum == 480:
        return "boundary-all-zero"
    if csum in (15, 16):
        return "checksum-carry-15-16"
    if csum in (255, 256):
        return "checksum-carry-255-256"
    return "checksum-sweep"


def build_base_rows() -> tuple[
    dict[str, Any],
    list[dict[str, Any]],
    list[dict[str, Any]],
    list[dict[str, Any]],
    list[dict[str, Any]],
]:
    key_row = {
        "format": FORMAT,
        "kind": "key",
        "key": "tvs77-wots-tw-ctx-0",
        "pubkey": PK_SEED.hex(),
        "layer": LAYER,
        "tree_address": TREE_ADDRESS,
        "keypair_index": KEYPAIR_INDEX,
        "fixed_sig": FIXED_SIG.hex(),
        "note": "Fixed WOTS+TW verification context: pk_seed (pubkey), reachable layer-0 ADRS (layer, tree_address, keypair_index), and deterministic 560-byte fixed_sig.",
    }

    def make_row(vid: str, row_class: str, msg: bytes, extra_meta: dict[str, Any] | None = None) -> dict[str, Any]:
        digit_sum, csum, indexes = spec_wots_tw_map(msg)
        wots_pk = spec_wots_tw_pubkey_from_sig(FIXED_SIG, indexes)
        row: dict[str, Any] = {
            "format": FORMAT,
            "id": vid,
            "op": "wots_tw_message_to_indexes",
            "class": row_class,
            "input": {
                "key": "tvs77-wots-tw-ctx-0",
                "message": msg.hex(),
                "pk_seed": PK_SEED.hex(),
                "layer": LAYER,
                "tree_address": TREE_ADDRESS,
                "keypair_index": KEYPAIR_INDEX,
            },
            "expected": {
                "digit_sum": digit_sum,
                "checksum": csum,
                "indexes": indexes,
                "wots_pk": wots_pk.hex(),
            },
        }
        if extra_meta:
            row["meta"] = extra_meta
        return row

    shard_lo: list[dict[str, Any]] = []
    shard_mid: list[dict[str, Any]] = []
    shard_hi: list[dict[str, Any]] = []
    for csum in range(481):
        msg = build_message_for_checksum(csum)
        vid = f"{TVS_ID}/csum-{csum:03d}"
        row = make_row(vid, classify_sweep(csum), msg)
        if csum <= 160:
            shard_lo.append(row)
        elif csum <= 320:
            shard_mid.append(row)
        else:
            shard_hi.append(row)

    shard_nib: list[dict[str, Any]] = []
    for pos in range(32):
        nibs_zero = [15] * 32
        nibs_zero[pos] = 0
        shard_nib.append(
            make_row(
                f"{TVS_ID}/nib-p{pos:02d}-v00",
                "nibble-zero",
                pack_nibbles(nibs_zero),
                {"isolated_nibble_pos": pos, "isolated_nibble_val": 0},
            )
        )
        nibs_max = [0] * 32
        nibs_max[pos] = 15
        shard_nib.append(
            make_row(
                f"{TVS_ID}/nib-p{pos:02d}-v15",
                "nibble-max",
                pack_nibbles(nibs_max),
                {"isolated_nibble_pos": pos, "isolated_nibble_val": 15},
            )
        )

    all_msgs = [r["input"]["message"] for r in shard_lo + shard_mid + shard_hi + shard_nib]
    assert len(all_msgs) == 545 and len(set(all_msgs)) == 545, "Expected 545 unique messages"
    return key_row, shard_lo, shard_mid, shard_hi, shard_nib


def build_protocol_stream(all_rows: list[dict[str, Any]]) -> str:
    lines = [f"CTX {PK_SEED.hex()} {LAYER} {TREE_ADDRESS} {KEYPAIR_INDEX} {FIXED_SIG.hex()}"]
    for row in all_rows:
        lines.append(f"ROW {row['id']} {row['input']['message']}")
    by_csum = {
        row["expected"]["checksum"]: row
        for row in all_rows
        if row["id"].startswith(f"{TVS_ID}/csum-")
    }
    for csum in CONTROL_CHECKSUMS:
        row = by_csum[csum]
        for chain_idx in range(35):
            lines.append(f"CTRL_SIGBIT {row['id']} {row['input']['message']} {chain_idx}")
    return "\n".join(lines) + "\n"


def maybe_wrap_sandbox(cmd: list[str], use_sandbox: bool) -> list[str]:
    if use_sandbox and sys.platform == "darwin" and Path("/usr/bin/sandbox-exec").is_file():
        return ["/usr/bin/sandbox-exec", "-p", "(version 1)(allow default)(deny network*)", *cmd]
    return cmd


def run_process(cmd: list[str], stdin_text: str | None = None, cwd: Path | None = None, use_sandbox: bool = False) -> str:
    full_cmd = maybe_wrap_sandbox(cmd, use_sandbox)
    proc = subprocess.run(
        full_cmd,
        input=stdin_text,
        cwd=str(cwd) if cwd else None,
        text=True,
        capture_output=True,
    )
    if proc.returncode != 0:
        raise RuntimeError(
            f"Command failed (rc={proc.returncode}): {' '.join(full_cmd)}\n"
            f"STDOUT:\n{proc.stdout[:1000]}\nSTDERR:\n{proc.stderr[:2000]}"
        )
    return proc.stdout


def parse_jsonl_output(raw: str) -> tuple[dict[str, dict[str, Any]], dict[tuple[str, int], dict[str, Any]]]:
    rows: dict[str, dict[str, Any]] = {}
    ctrls: dict[tuple[str, int], dict[str, Any]] = {}
    for line in raw.splitlines():
        line = line.strip()
        if not line:
            continue
        obj = json.loads(line)
        if obj["cmd"] == "ROW":
            rows[obj["id"]] = obj
        elif obj["cmd"] == "CTRL_SIGBIT":
            ctrls[(obj["id"], int(obj["chain"]))] = obj
        else:
            raise ValueError(f"Unexpected cmd: {obj}")
    return rows, ctrls


def tool_version(cmd: list[str]) -> str:
    proc = subprocess.run(cmd, text=True, capture_output=True)
    out = (proc.stdout or proc.stderr).strip().splitlines()
    return out[0] if out else "unknown"


def parse_cargo_lock_packages(lock_path: Path) -> list[str]:
    pkgs: list[str] = []
    if not lock_path.is_file():
        return pkgs
    text = lock_path.read_text(encoding="utf-8")
    for block in text.split("[[package]]")[1:]:
        nm = re.search(r'^name\s*=\s*"([^"]+)"', block, re.M)
        ver = re.search(r'^version\s*=\s*"([^"]+)"', block, re.M)
        if nm and ver:
            pkgs.append(f"{nm.group(1)} {ver.group(1)}")
    return sorted(pkgs)


def run_four_lanes(
    here: Path,
    bip_impl_path: Path,
    bitcoin_dev_dir: Path,
    bdk_shrincs_dir: Path,
    all_rows: list[dict[str, Any]],
    build_dir: Path,
    use_sandbox: bool,
) -> dict[str, Any]:
    checked_files = {
        "PIN-R4-bip-impl:impl/shrincs.py": bip_impl_path,
        "PIN-R4-net-node:src/crypto/shrincs.cpp": bitcoin_dev_dir / "src/crypto/shrincs.cpp",
        "PIN-R4-net-node:src/crypto/shrincs.h": bitcoin_dev_dir / "src/crypto/shrincs.h",
        "PIN-R4-net-node:src/crypto/sha256.cpp": bitcoin_dev_dir / "src/crypto/sha256.cpp",
        "PIN-R4-net-wallet:crates/shrincs/Cargo.toml": bdk_shrincs_dir / "Cargo.toml",
        "PIN-R4-net-wallet:crates/shrincs/src/lib.rs": bdk_shrincs_dir / "src/lib.rs",
        "PIN-R4-net-wallet:crates/shrincs/src/wots.rs": bdk_shrincs_dir / "src/wots.rs",
        "PIN-R4-net-wallet:crates/shrincs/src/hash.rs": bdk_shrincs_dir / "src/hash.rs",
    }
    blob_hashes: dict[str, str] = {}
    for label, path in checked_files.items():
        got = git_blob_sha1(path)
        exp = EXPECTED_BLOBS[label]
        if got != exp:
            raise SystemExit(f"Pinned blob mismatch for {label} ({path}): got {got}, expected {exp}")
        blob_hashes[label] = got

    build_dir.mkdir(parents=True, exist_ok=True)
    stream = build_protocol_stream(all_rows)

    # 1. PIN-R4-bip-impl plain variant (-I -B prevents writing __pycache__ into pinned tree).
    plain_raw = run_process(
        [
            sys.executable,
            "-I",
            "-B",
            str(here / "harness_bip_impl.py"),
            "--bip-impl",
            str(bip_impl_path),
            "--variant",
            "plain",
        ],
        stdin_text=stream,
        use_sandbox=use_sandbox,
    )
    plain_rows, plain_ctrls = parse_jsonl_output(plain_raw)

    # 2. PIN-R4-bip-impl alt variant.
    alt_raw = run_process(
        [
            sys.executable,
            "-I",
            "-B",
            str(here / "harness_bip_impl.py"),
            "--bip-impl",
            str(bip_impl_path),
            "--variant",
            "alt",
        ],
        stdin_text=stream,
        use_sandbox=use_sandbox,
    )
    alt_rows, alt_ctrls = parse_jsonl_output(alt_raw)

    # 3. PIN-R4-net-node (unmodified src/crypto/shrincs.cpp + portable sha256.cpp).
    node_bin = build_dir / "harness_node"
    run_process(
        [
            "g++",
            "-std=c++20",
            "-O2",
            "-Wall",
            "-Wextra",
            f"-I{bitcoin_dev_dir / 'src'}",
            "-DDISABLE_OPTIMIZED_SHA256",
            str(here / "harness_node.cpp"),
            str(bitcoin_dev_dir / "src/crypto/sha256.cpp"),
            "-o",
            str(node_bin),
        ],
        use_sandbox=use_sandbox,
    )
    node_raw = run_process([str(node_bin)], stdin_text=stream, use_sandbox=use_sandbox)
    node_rows, node_ctrls = parse_jsonl_output(node_raw)

    # 4. PIN-R4-net-wallet (unmodified crates/shrincs, resolved offline from local Cargo cache).
    wallet_dir = build_dir / "wallet_harness"
    (wallet_dir / "src").mkdir(parents=True, exist_ok=True)
    (wallet_dir / "Cargo.toml").write_text(
        "[package]\n"
        'name = "tvs77_wallet_harness"\n'
        'version = "0.1.0"\n'
        'edition = "2021"\n\n'
        "[dependencies]\n"
        f'bdk_shrincs = {{ path = "{bdk_shrincs_dir.resolve()}" }}\n',
        encoding="utf-8",
    )
    (wallet_dir / "src/main.rs").write_text((here / "harness_wallet.rs").read_text(encoding="utf-8"), encoding="utf-8")

    run_process(["cargo", "build", "--release", "--offline"], cwd=wallet_dir, use_sandbox=use_sandbox)
    resolved_crates = parse_cargo_lock_packages(wallet_dir / "Cargo.lock")
    wallet_bin = wallet_dir / "target/release/tvs77_wallet_harness"
    wallet_raw = run_process([str(wallet_bin)], stdin_text=stream, use_sandbox=use_sandbox)
    wallet_rows, wallet_ctrls = parse_jsonl_output(wallet_raw)

    # Cross-verify EVERY row across all 4 routines and attach verbatim observed outputs.
    disagreements: list[str] = []
    for row in all_rows:
        vid = row["id"]
        exp_idx = row["expected"]["indexes"]
        exp_pk = row["expected"]["wots_pk"]

        p_rec = plain_rows[vid]
        a_rec = alt_rows[vid]
        n_rec = node_rows[vid]
        w_rec = wallet_rows[vid]

        if p_rec["indexes"] != exp_idx or p_rec["wots_pk"] != exp_pk:
            disagreements.append(f"{vid}: bip_impl_plain mismatch")
        if a_rec["indexes"] != exp_idx or a_rec["wots_pk"] != exp_pk:
            disagreements.append(f"{vid}: bip_impl_alt mismatch")
        if n_rec["msg_nibbles"] != exp_idx[:32] or n_rec["wots_pk"] != exp_pk:
            disagreements.append(f"{vid}: net_node mismatch")
        if w_rec["indexes"] != exp_idx or w_rec["wots_pk"] != exp_pk:
            disagreements.append(f"{vid}: net_wallet mismatch")

        row["observed"] = {
            "bip_impl_plain": {
                "indexes": p_rec["indexes"],
                "wots_pk": p_rec["wots_pk"],
            },
            "bip_impl_alt": {
                "indexes": a_rec["indexes"],
                "wots_pk": a_rec["wots_pk"],
            },
            "net_node": {
                "msg_nibbles": n_rec["msg_nibbles"],
                "wots_pk": n_rec["wots_pk"],
            },
            "net_wallet": {
                "indexes": w_rec["indexes"],
                "wots_pk": w_rec["wots_pk"],
            },
        }

    if disagreements:
        raise RuntimeError(f"Cross-lane disagreements detected: {disagreements[:10]}")

    # Matched controls: 1-bit flip in sig[chain * 16] for every chain 0..34
    # on each of the 6 carry/boundary rows must alter wots_pk AND agree across all 4 routines.
    by_id = {row["id"]: row for row in all_rows}
    ctrl_total = 0
    ctrl_changed = 0
    ctrl_all_four_agree = 0
    for csum in CONTROL_CHECKSUMS:
        vid = f"{TVS_ID}/csum-{csum:03d}"
        base_pk = by_id[vid]["expected"]["wots_pk"]
        for chain_idx in range(35):
            ctrl_total += 1
            pks = {
                plain_ctrls[(vid, chain_idx)]["wots_pk"],
                alt_ctrls[(vid, chain_idx)]["wots_pk"],
                node_ctrls[(vid, chain_idx)]["wots_pk"],
                wallet_ctrls[(vid, chain_idx)]["wots_pk"],
            }
            if len(pks) != 1:
                raise RuntimeError(f"Control mismatch on {vid} chain {chain_idx}: {pks}")
            ctrl_all_four_agree += 1
            if next(iter(pks)) == base_pk:
                raise RuntimeError(f"Control failed to alter wots_pk on {vid} chain {chain_idx}")
            ctrl_changed += 1

    return {
        "schema": "tvs77-provenance/1",
        "tvs_id": TVS_ID,
        "task_id": "TASK-045390",
        "baseline": "R4",
        "isolation_mode": (
            "macos-sandbox-exec-deny-network"
            if (use_sandbox and sys.platform == "darwin" and Path("/usr/bin/sandbox-exec").is_file())
            else "offline-local"
        ),
        "platform": platform.platform(),
        "toolchains": {
            "python": sys.version.split()[0],
            "cxx": tool_version(["g++", "--version"]),
            "cxx_flags": "-std=c++20 -O2 -Wall -Wextra -DDISABLE_OPTIMIZED_SHA256",
            "rustc": tool_version(["rustc", "--version"]),
            "cargo": tool_version(["cargo", "--version"]),
        },
        "resolved_rust_dependencies": resolved_crates,
        "pinned_blobs": blob_hashes,
        "vector_count": len(all_rows),
        "routines": {
            "bip_impl_plain": {
                "pin": "PIN-R4-bip-impl",
                "commit": "aba7b302fbd97059a52f06c3feb2acde9d3f56e0",
                "entry_points": ["wots_tw_message_to_indexes", "wots_tw_pubkey_from_sig"],
                "indexes_matched": len(all_rows),
                "wots_pk_matched": len(all_rows),
                "raw_output_sha256": hashlib.sha256(plain_raw.encode("utf-8")).hexdigest(),
                "raw_output_bytes": len(plain_raw.encode("utf-8")),
            },
            "bip_impl_alt": {
                "pin": "PIN-R4-bip-impl",
                "commit": "aba7b302fbd97059a52f06c3feb2acde9d3f56e0",
                "entry_points": ["wots_tw_message_to_indexes_alt", "wots_tw_chain_iter", "T_sl", "WotsTwPk"],
                "indexes_matched": len(all_rows),
                "wots_pk_matched": len(all_rows),
                "raw_output_sha256": hashlib.sha256(alt_raw.encode("utf-8")).hexdigest(),
                "raw_output_bytes": len(alt_raw.encode("utf-8")),
            },
            "net_node": {
                "pin": "PIN-R4-net-node",
                "commit": "d8b78453361927175ce9c3c4465bd9294659f26a",
                "entry_points": [
                    "shrincs::Nibbles<32>",
                    "shrincs::wots_tw_pubkey_from_sig (inlines wots_tw_message_to_indexes L177-188)",
                ],
                "msg_nibbles_matched": len(all_rows),
                "wots_pk_matched": len(all_rows),
                "raw_output_sha256": hashlib.sha256(node_raw.encode("utf-8")).hexdigest(),
                "raw_output_bytes": len(node_raw.encode("utf-8")),
            },
            "net_wallet": {
                "pin": "PIN-R4-net-wallet",
                "commit": "88a2202a87c4cce92db474c5c0c4997ada2d4cab",
                "entry_points": [
                    "bdk_shrincs::internals::wots_tw_message_to_indexes",
                    "bdk_shrincs::internals::wots_tw_pubkey_from_sig",
                ],
                "indexes_matched": len(all_rows),
                "wots_pk_matched": len(all_rows),
                "raw_output_sha256": hashlib.sha256(wallet_raw.encode("utf-8")).hexdigest(),
                "raw_output_bytes": len(wallet_raw.encode("utf-8")),
            },
        },
        "matched_controls": {
            "description": "1-bit XOR perturbation of sig[chain_idx * 16] for every chain 0..34 on checksums {0, 15, 16, 255, 256, 480}",
            "total_perturbations": ctrl_total,
            "altered_wots_pk": ctrl_changed,
            "all_four_routines_agree": ctrl_all_four_agree,
        },
        "disagreements": 0,
    }


def write_jsonl(path: Path, rows: list[dict[str, Any]]) -> dict[str, Any]:
    text = "\n".join(json.dumps(r, separators=(",", ":"), sort_keys=True) for r in rows) + "\n"
    raw = text.encode("utf-8")
    if len(raw) > MAX_FILE_BYTES:
        raise RuntimeError(f"{path.name} exceeds {MAX_FILE_BYTES} bytes ({len(raw)} bytes)")
    path.write_bytes(raw)
    return {
        "file": path.name,
        "lines": len(rows),
        "bytes": len(raw),
        "sha256": hashlib.sha256(raw).hexdigest(),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="Generate and cross-verify TVS-000077 vectors.")
    ap.add_argument("-o", "--out-dir", required=True, help="Output directory")
    ap.add_argument("--bip-impl", help="Path to unmodified pinned impl/shrincs.py")
    ap.add_argument("--bitcoin-dev", help="Path to unmodified pinned bitcoin-dev checkout")
    ap.add_argument("--bdk-shrincs", help="Path to unmodified pinned bdk-dev/crates/shrincs")
    ap.add_argument("--spec-only", action="store_true", help="Write spec-only rows without observed lane outputs")
    ap.add_argument("--build-dir", help="Optional persistent build directory (default: temp dir)")
    ap.add_argument("--no-sandbox", action="store_true", help="Disable macOS sandbox-exec network-deny wrapper")
    args = ap.parse_args()

    here = Path(__file__).resolve().parent
    out_dir = Path(args.out_dir)

    has_any_pin = bool(args.bip_impl or args.bitcoin_dev or args.bdk_shrincs)
    if args.spec_only:
        if has_any_pin:
            raise SystemExit("Cannot combine --spec-only with pinned repo flags.")
        if (out_dir / "lane_provenance.json").exists():
            raise SystemExit(
                f"Refusing --spec-only into {out_dir}: lane_provenance.json exists (would strip observed outputs)."
            )
    else:
        if not (args.bip_impl and args.bitcoin_dev and args.bdk_shrincs):
            raise SystemExit(
                "Pass all three of --bip-impl, --bitcoin-dev, --bdk-shrincs (or --spec-only to a fresh directory)."
            )

    out_dir.mkdir(parents=True, exist_ok=True)

    key_row, shard_lo, shard_mid, shard_hi, shard_nib = build_base_rows()
    all_rows = shard_lo + shard_mid + shard_hi + shard_nib

    provenance: dict[str, Any] | None = None
    if not args.spec_only:
        if args.build_dir:
            provenance = run_four_lanes(
                here,
                Path(args.bip_impl),
                Path(args.bitcoin_dev),
                Path(args.bdk_shrincs),
                all_rows,
                Path(args.build_dir),
                use_sandbox=not args.no_sandbox,
            )
        else:
            with tempfile.TemporaryDirectory(prefix="tvs77_build_") as tmp:
                provenance = run_four_lanes(
                    here,
                    Path(args.bip_impl),
                    Path(args.bitcoin_dev),
                    Path(args.bdk_shrincs),
                    all_rows,
                    Path(tmp),
                    use_sandbox=not args.no_sandbox,
                )

    shards = [
        write_jsonl(out_dir / "vectors.jsonl", [key_row, *shard_lo]),
        write_jsonl(out_dir / "vectors-sweep-mid.jsonl", shard_mid),
        write_jsonl(out_dir / "vectors-sweep-hi.jsonl", shard_hi),
        write_jsonl(out_dir / "vectors-nibbles.jsonl", shard_nib),
    ]

    if provenance is not None:
        provenance["shards"] = shards
        (out_dir / "lane_provenance.json").write_text(
            json.dumps(provenance, indent=2, sort_keys=True) + "\n",
            encoding="utf-8",
        )

    summary = {
        "tvs_id": TVS_ID,
        "vector_count": len(all_rows),
        "shards": shards,
        "four_lane_verified": provenance is not None,
    }
    print(json.dumps(summary, indent=2, sort_keys=True))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
