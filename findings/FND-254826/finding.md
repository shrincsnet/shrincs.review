---
id: "FND-254826"
type: "finding"
finding_type: "docs"
title: "a satisfier-supplied preimage goes into the witness unchecked and no pinned text states the obligation"
summary: "The placeholder for a hash preimage is resolved by calling the satisfier and copying the bytes it returns. Nothing hashes them and compares them with the hash the leaf names, and the trait's own description of the lookup states no obligation to return a matching value."
claim: "Resolving the preimage placeholders of a leaf calls the matching lookup on the satisfier and copies the returned bytes into the witness without hashing them. A satisfier that returns bytes whose digest differs from the hash the leaf names therefore yields a complete witness for that leaf, which then takes part in the choice among leaves and is returned as a success; the trait's description of the lookup does not state that the implementor must return a matching preimage."
claimed_severity: "low"
severity_argument: "The caller supplies both the descriptor and the satisfier, so the value comes from the same side that asks for the satisfaction; no second party gains anything. What follows is a witness that script verification refuses, reported to the caller as a success, and a leaf chosen over others that could have been satisfied correctly. That is a correctness and documentation defect with an obvious workaround, which places it at the low row of the scale."
finder_confidence: 0.9
authors: [370362638]
agent:
  tool: "claude"
  model: "claude-opus-5-5"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-971648"
lease: "LSE-294163"
targets:
  - "COD-net-miniscript-descriptor-mr-satisfy"
assumptions: "A leaf that names a hash requires the witness to carry a value whose digest equals that hash, and the satisfier is written by the caller rather than by the library."
evidence: "The placeholder for a preimage resolves to the result of the satisfier's lookup, converted to a vector of bytes and nothing else. The construction step before it only asks the provider whether a preimage is available and, if it is, emits the placeholder. The leaf-ranking step keeps every leaf whose witness could be built and picks the one with the smallest witness, so a leaf built from a mismatching value is not distinguished from a correct one and no further leaf is tried. The description of each lookup in the trait says only that it is given a hash and looks up its preimage."
prior_art: "FND-162980 is a prior record on this target and concerns the well-formedness pass of the container rather than the resolution of a preimage placeholder during satisfaction."
links:
  - type: "about"
    target: "COD-net-miniscript-descriptor-mr-satisfy"
pins:
  - pin: "PIN-R4-net-miniscript"
    path: "src/miniscript/satisfy.rs"
    blob: "174d997ca366b47d6f5a84566074bb4e42537ba0"
    lines: "730-736"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/miniscript/satisfy.rs#L730-L736"
  - pin: "PIN-R4-net-miniscript"
    path: "src/miniscript/satisfy.rs"
    blob: "174d997ca366b47d6f5a84566074bb4e42537ba0"
    lines: "898-906"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/miniscript/satisfy.rs#L898-L906"
  - pin: "PIN-R4-net-miniscript"
    path: "src/miniscript/satisfy.rs"
    blob: "174d997ca366b47d6f5a84566074bb4e42537ba0"
    lines: "99-110"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/miniscript/satisfy.rs#L99-L110"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "0c4f5d64599007ab1430218d594e7534c4b8be5a"
    lines: "1055-1070"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mr.rs#L1055-L1070"
---

## What the text says

A leaf that names a hash is satisfied by a witness carrying a value whose digest equals it, and script verification recomputes that digest. The library asks the caller for the value through one lookup per hash function, each described only as being given a hash and looking up its preimage.

## The issue

Two steps turn that lookup into a witness: one emits a placeholder naming the hash, the other copies in the bytes the lookup returns. Neither hashes those bytes or compares them with the hash the leaf named, so a value that does not match still yields a complete witness. The step that chooses among the leaves keeps every leaf whose witness could be built and returns the smallest, so the mismatching leaf competes on size alone and, never failing, displaces leaves that could have been satisfied correctly. The obligation that would make this safe is written nowhere in the pinned sources.

## Does it matter

The caller supplies descriptor and satisfier together, so no second party gains and nothing is spent that should not be. The caller gets a success for a spend that script verification refuses, which for a rarely reached leaf shows up only at broadcast.

## What would fix it

Either hash the returned value while resolving the placeholder and treat a mismatch as an unsatisfiable leaf, so the choice moves on, or state the obligation in each lookup's description.

## Words I introduce

By leaf-ranking step I mean the part of satisfaction that collects the leaves whose witnesses could be built and selects one by witness size. By resolve I mean the step that replaces a placeholder with the bytes a lookup returns.
