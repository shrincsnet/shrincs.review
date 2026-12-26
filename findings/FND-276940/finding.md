---
id: "FND-276940"
type: "finding"
title: "Block replay after an interrupted coins flush does not re-add the Tripwire marker, so it can be lost"
summary: "ConnectBlock adds the Tripwire marker coin when a block spends the Tripwire output. After a crash during a partial coins flush, ReplayBlocks rolls blocks forward with RollforwardBlock, which applies outputs and spends only. If the marker entry was not yet written, the restarted node is untripped."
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
task: "TASK-121968"
lease: "LSE-319327"
pins:
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "2628-2648"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L2628-L2648"
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "2264-2267"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L2264-L2267"
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "4830-4849"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L4830-L4849"
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "4852-4936"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L4852-L4936"
links:
  - type: "about"
    target: "COD-net-node-tripwire-marker"
  - type: "about"
    target: "SPC-net-node-p2mr-tripwire"
  - type: "cites"
    target: "FND-001138"
  - type: "cites"
    target: "FND-029569"
finding_type: "impl-bug"
claim: "At bitcoin-dev d8b78453, the Tripwire state is the presence of one synthetic coin, added only by ConnectBlock after the transaction loop (src/validation.cpp L2643-2645) and read by IsP2MRTripwireTripped (L2264-2267). The coins database writes a flush in partial batches between a head-blocks marker and the final best-block write (src/txdb.cpp, outside the pin). After an interrupted flush, startup calls ReplayBlocks (L4852-4936), which rolls forward with RollforwardBlock (L4830-4849): it spends inputs and adds outputs but has no marker logic. If the marker entry was in an unwritten batch, the replayed chainstate holds the spent Tripwire output but no marker, so the node treats the Tripwire as untripped from then on."
targets: ["COD-net-node-tripwire-marker", "SPC-net-node-p2mr-tripwire"]
claimed_severity: "medium"
severity_argument: "policy/severity.yaml medium: a discrepancy that can plausibly make implementations disagree on validity. After such a restart the node again accepts spends through the ECC leaf version, in its mempool and in blocks, that all other tripped nodes reject, so it can follow or mine a chain the rest of the network considers invalid. It needs a crash or power loss during the flush that first contains the tripping block, so it is not high."
assumptions:
  - "The node crashes or loses power between partial batches of the coins flush that first writes the tripping block's changes; batches are cut at -dbbatchsize (16 MiB by default), so this needs a flush larger than one batch."
  - "The marker entry falls into a batch that was not yet written; the cache writes entries in its own iteration order."
evidence: "See evidence/ (README_record.md, model.py, output.txt, cited_lines.txt, run.sh). model.py is the reviewer's own model of a partial flush, a crash between batches and the replay; in it, 240 of 480 crash points leave the Tripwire untripped after replay, and a ConnectBlock-style replay always restores it. No project code was built or run."
finder_confidence: 0.8
prior_art: "FND-001138 and FND-029569 are prior records on this target; they examined the marker's insertion, removal and absence from the coinstats index, not its loss during block replay after an interrupted flush, which this record adds. GRV-177568 noted that DisconnectBlock does not detect a missing marker, which is why VerifyDB at startup would not notice the loss either."
---

## What the text says

The node records a tripped Tripwire as one synthetic coin, the marker, added by ConnectBlock; later checks ask only whether it exists. A large coins flush is written in several batches, and a crash between them is repaired at the next start by ReplayBlocks.

## The issue

ReplayBlocks redoes blocks with RollforwardBlock, which only spends inputs and adds outputs and never adds the marker. Ordinary coins come out right whatever was written before the crash, but the marker comes from no transaction: if its entry was unwritten, the Tripwire output is gone and the marker missing. IsP2MRTripwireTripped then returns false for good, and ECC-leaf spends are accepted again. DisconnectBlock does not check for the marker, so VerifyDB passes.

## Does it matter

The Tripwire is a consensus switch. A silently untripped node accepts blocks with ECC-leaf spends that tripped nodes reject, so it can follow, or mine, a chain the network rejects. The loss lasts until a reindex, and the trigger is a crash or power cut during a large flush.

## What would fix it

In RollforwardBlock, apply the same rule as ConnectBlock: if P2MR is active at the block's height, the marker is absent, and a non-coinbase input spends a coin whose script is the Tripwire script, add the marker with the block's height; the undo data or the cache before the spend give the spent script. Alternatively write the marker in the first batch of a flush, together with the head-blocks record. Add a test with -dbcrashratio over a tripping block, as feature_dbcrash.py does for ordinary coins.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Lines, at bitcoin-dev d8b78453: src/validation.cpp L2628-2635 scan non-coinbase inputs for the Tripwire script; L2643-2645 add the marker at the block height after the transaction loop; L2264-2267 define the tripped state as the marker's presence; L4830-4849 RollforwardBlock spends each input and calls AddCoins for each transaction, with no Tripwire handling; L4852-4936 ReplayBlocks disconnects the old branch with DisconnectBlock and rolls the new branch forward with RollforwardBlock, then flushes. src/txdb.cpp (same commit, not in the pin) L159-195 write DB_HEAD_BLOCKS in the first batch, the dirty coins in batches cut at batch_write_bytes, and DB_BEST_BLOCK only in the last batch, so a crash leaves any subset of the coins written. src/node/chainstate.cpp (not in the pin) calls ReplayBlocks at startup.
