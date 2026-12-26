---
id: "FND-273985"
type: "finding"
title: "The coinstats index omits the Tripwire marker, so gettxoutsetinfo muhash differs with and without the index"
summary: "ConnectBlock adds the Tripwire marker with view.AddCoin, outside any transaction. ComputeUTXOStats walks the coins database and counts it; CoinStatsIndex adds only transaction outputs. From the trigger block on, gettxoutsetinfo muhash and txouts differ between use_index true and false."
authors: [370362638]
agent:
  tool: "claude"
  model: "claude-opus-5-5"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-127147"
lease: "LSE-315901"
pins:
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "2643-2645"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L2643-L2645"
  - pin: "PIN-R4-net-node"
    path: "src/rpc/blockchain.cpp"
    blob: "4a38e20869ca21293f7144323812c437bd57dd5d"
    lines: "1033-1050"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/rpc/blockchain.cpp#L1033-L1050"
  - pin: "PIN-R4-net-node"
    path: "src/script/p2mr.cpp"
    blob: "278cd0967b1820b5cfd21f2438c3ae7f04743952"
    lines: "34-43"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/p2mr.cpp#L34-L43"
links:
  - type: "about"
    target: "COD-net-node-tripwire-marker"
  - type: "cites"
    target: "FND-001138"
  - type: "cites"
    target: "GRV-106803"
finding_type: "impl-bug"
claim: "At bitcoin-dev d8b78453, ConnectBlock adds the marker coin at GetP2MRTripwireMarker() with view.AddCoin when a block spends the Tripwire script (src/validation.cpp L2643-2645); the outpoint is a tagged hash, not a transaction's (src/script/p2mr.cpp L34-43). gettxoutsetinfo answers muhash and none queries from CoinStatsIndex::LookUpStats when the index is enabled and use_index is true, its default, and otherwise from ComputeUTXOStats (src/rpc/blockchain.cpp L1033-1050). ComputeUTXOStats iterates every coin in the database, the marker included (src/kernel/coinstats.cpp L114-142, same commit). CoinStatsIndex::CustomAppend adds the outputs of the block's transactions only (src/index/coinstatsindex.cpp L122-145, same commit) and has no Tripwire handling. So at the trigger tip and after, the index's muhash and txouts exclude the marker while the database walk includes it."
targets: ["COD-net-node-tripwire-marker"]
claimed_severity: "low"
severity_argument: "policy/severity.yaml low: a concrete defect with limited impact. Consensus and the marker itself are unaffected; the defect makes a node's reported UTXO statistics depend on whether -coinstatsindex is enabled once the Tripwire has tripped, so operators comparing muhash values across nodes, or with snapshots, see mismatches that do not reflect a real difference. No funds or validation decision depend on these RPC values, which is why this claims low."
assumptions:
  - "The node runs with -coinstatsindex and the RPC is called with use_index left at its default."
  - "The Tripwire has been tripped on the active chain, so the marker coin exists."
evidence: "See evidence/ (README_record.md, model.py, output.txt, cited_lines.txt, run.sh) and the Detail section. model.py is the reviewer's own model of the two accountings; no project code was built or run."
finder_confidence: 0.85
prior_art: "FND-001138 and GRV-106803 are prior records on this target; they examined the marker's addition, removal and persistence in the chainstate, not its absence from the coinstats index, which this record adds."
---

## What the text says

The Tripwire marker is a coin that ConnectBlock writes into the UTXO set under a fixed synthetic outpoint when a block spends the Tripwire output. gettxoutsetinfo computes UTXO statistics either by walking the coins database or, for muhash and none, from the coinstats index.

## The issue

The two sources disagree about the marker. The database walk sees it, because it is an ordinary coin in the database. The index is built from the outputs of each block's transactions and their undo data, and the marker is neither, so the index never adds it. From the trigger height on, txouts from the index is one lower and the muhash differs.

## Does it matter

Operators and tools use gettxoutsetinfo muhash to compare UTXO sets between nodes and against snapshots. After the Tripwire trips, a node with the index and one without report different muhash values for the same chain, and the index's figure does not describe the node's actual UTXO set.

## What would fix it

Have CoinStatsIndex add the marker coin when it processes a block that tripped the Tripwire and remove it on rewind, or exclude the marker from ComputeUTXOStats consistently, and add a functional test comparing use_index true and false after a trip.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Lines, at bitcoin-dev d8b78453: src/validation.cpp L2643-2645 call view.AddCoin with the marker outpoint, a zero-value OP_FALSE output and the block height, after the transaction loop. src/script/p2mr.cpp L34-43 derive the outpoint from SHA-256 of the tag P2MR/Tripwire/tripped, index 0. src/rpc/blockchain.cpp L1033-1050 route muhash and none to the index when it exists and is requested and otherwise call ComputeUTXOStats. Outside the pin, at the same commit: src/kernel/coinstats.cpp L114-142 walk a cursor over the coins view and hash every coin; src/index/coinstatsindex.cpp L122-145 loop over block.data->vtx outputs and call ApplyCoinHash for each, with no reference to the marker anywhere in the file. evidence/output.txt shows the two counts agree before the trigger block and differ by one coin from it on.
