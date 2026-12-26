#!/usr/bin/env python3
"""Reviewer-side model of two ways the pinned node counts the UTXO set after a Tripwire block.

It transcribes, in a few lines, (a) ComputeUTXOStats, which walks every coin in the coins database,
and (b) CoinStatsIndex::CustomAppend, which adds the outputs of each block's transactions. The
Tripwire marker is added by ConnectBlock with view.AddCoin and belongs to no transaction. No
project code is built or run; the hash below is a stand-in multiset hash (sum of SHA-256 values
mod 2^256), used only to show whether the two sets are equal.
"""
import hashlib

def h(outpoint, value, script, height):
    return int.from_bytes(hashlib.sha256(repr((outpoint, value, script, height)).encode()).digest(), "big")

MARKER = (hashlib.sha256(b"P2MR/Tripwire/tripped").hexdigest(), 0)

def connect(utxo, block_txs, height, trips):
    for txid, spends, outs in block_txs:
        for op in spends:
            utxo.pop(op)
        for j, (value, script) in enumerate(outs):
            utxo[(txid, j)] = (value, script, height)
    if trips:  # validation.cpp: view.AddCoin(GetP2MRTripwireMarker(), Coin{CTxOut{0, OP_FALSE}, height})
        utxo[MARKER] = (0, "OP_FALSE", height)

def index_append(state, block_txs, height):
    for txid, spends, outs in block_txs:
        for op in spends:
            value, script, hgt = state["spent_lookup"].pop(op)
            state["muhash"] = (state["muhash"] - h(op, value, script, hgt)) % 2**256
            state["txouts"] -= 1
        for j, (value, script) in enumerate(outs):
            op = (txid, j)
            state["spent_lookup"][op] = (value, script, height)
            state["muhash"] = (state["muhash"] + h(op, value, script, height)) % 2**256
            state["txouts"] += 1

def scan(utxo):
    return sum(h(op, *v) for op, v in utxo.items()) % 2**256, len(utxo)

utxo, idx = {}, {"muhash": 0, "txouts": 0, "spent_lookup": {}}
blocks = [
    (1, [("cb1", [], [(50, "p2wpkh")]), ("fund", [], [(10, "tripwire"), (5, "p2mr")])], False),
    (2, [("cb2", [], [(50, "p2wpkh")]), ("trip", [("fund", 0)], [(9, "p2wpkh")])], True),
    (3, [("cb3", [], [(50, "p2wpkh")])], False),
]
for height, txs, trips in blocks:
    connect(utxo, txs, height, trips)
    index_append(idx, txs, height)
    m, n = scan(utxo)
    print(f"height {height}: scan txouts={n} index txouts={idx['txouts']} "
          f"muhash equal={m == idx['muhash']} marker_in_utxo={MARKER in utxo}")
