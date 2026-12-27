#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Thin harness for PIN-R4-bip-impl (SHRINCS/shrincs-bip@aba7b302, impl/shrincs.py).

Calls the pinned reference file unmodified for either WOTS+TW message-to-index map:
  --variant plain : wots_tw_message_to_indexes     + wots_tw_pubkey_from_sig
  --variant alt   : wots_tw_message_to_indexes_alt + wots_tw_chain_iter / T_sl / WotsTwPk

Line protocol on stdin:
  CTX <pk_seed_hex:32> <layer:u8> <tree_address:u64> <keypair_index:u32> <sig_hex:1120>
  ROW <id> <message_hex:32>
  CTRL_SIGBIT <id> <message_hex:32> <chain_idx:0..34>
"""
from __future__ import annotations

import argparse
import hashlib
import importlib.util
import json
import sys
from pathlib import Path

sys.dont_write_bytecode = True

EXPECTED_BLOB = "414ed01cf03ab909cc4c3e1e248b890a33d9b04b"


def git_blob_sha1(path: Path) -> str:
    data = path.read_bytes()
    header = f"blob {len(data)}\0".encode("ascii")
    return hashlib.sha1(header + data).hexdigest()


def load_pinned_module(path: Path):
    spec = importlib.util.spec_from_file_location("shrincs_bip_r4_pinned", str(path))
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Failed to load {path}")
    mod = importlib.util.module_from_spec(spec)
    sys.modules["shrincs_bip_r4_pinned"] = mod
    spec.loader.exec_module(mod)
    return mod


def pubkey_from_sig_with_alt(mod, sig: bytes, msg: bytes, pk_seed: bytes, layer: int, tree_address: int, keypair_index: int):
    indexes = mod.wots_tw_message_to_indexes_alt(msg)
    chain_max = (1 << mod.WOTS_TW_CHAIN_BITS) - 1
    wots_pk = [b""] * mod.WOTS_TW_CHAIN_COUNT
    for i in range(mod.WOTS_TW_CHAIN_COUNT):
        wots_pk[i] = mod.wots_tw_chain_iter(
            sig[i * 16 : (i + 1) * 16],
            indexes[i],
            chain_max,
            pk_seed,
            layer,
            tree_address,
            keypair_index,
            i,
        )
    pk = mod.T_sl(pk_seed, mod.WotsTwPk(layer, tree_address, keypair_index), mod.concat(wots_pk))
    return [int(x) for x in indexes], pk


def main() -> int:
    ap = argparse.ArgumentParser(description="Run PIN-R4-bip-impl WOTS+TW harness over line protocol.")
    ap.add_argument("--bip-impl", required=True, help="Path to unmodified pinned impl/shrincs.py")
    ap.add_argument("--variant", choices=("plain", "alt"), required=True, help="Reference map variant to invoke")
    ap.add_argument("--skip-blob-check", action="store_true", help="Skip git blob SHA-1 check")
    args = ap.parse_args()

    bip_path = Path(args.bip_impl)
    blob = git_blob_sha1(bip_path)
    if not args.skip_blob_check and blob != EXPECTED_BLOB:
        raise SystemExit(f"Blob mismatch for {bip_path}: got {blob}, expected {EXPECTED_BLOB}")

    mod = load_pinned_module(bip_path)

    pk_seed = b""
    layer = 0
    tree_address = 0
    keypair_index = 0
    fixed_sig = b""

    for raw in sys.stdin:
        line = raw.strip()
        if not line:
            continue
        parts = line.split()
        cmd = parts[0]
        if cmd == "CTX":
            pk_seed = bytes.fromhex(parts[1])
            layer = int(parts[2])
            tree_address = int(parts[3])
            keypair_index = int(parts[4])
            fixed_sig = bytes.fromhex(parts[5])
            if len(pk_seed) != 16 or len(fixed_sig) != 560:
                raise SystemExit("Invalid CTX lengths")
        elif cmd == "ROW":
            vid = parts[1]
            msg = bytes.fromhex(parts[2])
            if args.variant == "plain":
                idx = [int(x) for x in mod.wots_tw_message_to_indexes(msg)]
                pk = mod.wots_tw_pubkey_from_sig(
                    fixed_sig, msg, pk_seed, layer, tree_address, keypair_index
                )
            else:
                idx, pk = pubkey_from_sig_with_alt(
                    mod, fixed_sig, msg, pk_seed, layer, tree_address, keypair_index
                )
            rec = {"cmd": "ROW", "id": vid, "indexes": idx, "wots_pk": pk.hex()}
            sys.stdout.write(json.dumps(rec, separators=(",", ":"), sort_keys=True) + "\n")
        elif cmd == "CTRL_SIGBIT":
            vid = parts[1]
            msg = bytes.fromhex(parts[2])
            chain_idx = int(parts[3])
            mut_sig = bytearray(fixed_sig)
            mut_sig[chain_idx * 16] ^= 0x01
            if args.variant == "plain":
                pk = mod.wots_tw_pubkey_from_sig(
                    bytes(mut_sig), msg, pk_seed, layer, tree_address, keypair_index
                )
            else:
                _, pk = pubkey_from_sig_with_alt(
                    mod, bytes(mut_sig), msg, pk_seed, layer, tree_address, keypair_index
                )
            rec = {"cmd": "CTRL_SIGBIT", "id": vid, "chain": chain_idx, "wots_pk": pk.hex()}
            sys.stdout.write(json.dumps(rec, separators=(",", ":"), sort_keys=True) + "\n")
        else:
            raise SystemExit(f"Unknown command: {cmd}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
