---
id: "FND-251555"
type: "finding"
finding_type: "impl-bug"
title: "an unguarded type conversion precedes the signature walk and rejects containers whose inputs hold none"
summary: "The pass turns each input's stored sighash type into a classical one and propagates the failure at once. That step precedes the walk over classical signatures and does not depend on it, so an input storing the Taproot default of zero refuses the whole call."
claim: "In the well-formedness pass, the per-input computation of the classical target type propagates a non-standard-type error for any input whose stored sighash type is not standard for the classical scheme, independently of whether that input holds a classical partial signature. A Taproot or proposed-output input that stores the default value of zero therefore makes the whole call fail, although zero is the correct stored value for such an input."
claimed_severity: "low"
severity_argument: "A container holding such an input is refused in full, so the operations that begin with the pass do not run. Correct input is rejected rather than incorrect input accepted, nothing is signed or spent that should not be, and a caller can work around it by clearing the stored type. That places it at the low row of the scale: a correctness defect with a workaround and no effect on what validates."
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
task: "TASK-970456"
lease: "LSE-290825"
targets:
  - "COD-net-miniscript-descriptor-mr-satisfy"
assumptions: "The stored sighash type of a Taproot or proposed-output input is the default value zero, and the conversion to a classical type accepts only the standard classical values, reporting the rest as an error."
evidence: "The pass runs over every input and its first action for each is to read the stored sighash type. Where the type is present it is converted to a classical one and the failure is propagated at once; where it is absent the target becomes the all-inputs type. Only afterwards does the code walk that input's classical partial signatures and compare each flag against the target. The conversion therefore runs for an input with no partial signatures at all, and its outcome depends only on the stored value."
prior_art: "FND-162980 is a prior record on this target and concerns the satisfier's treatment of a descriptor variant rather than the well-formedness pass that precedes it."
links:
  - type: "about"
    target: "COD-net-miniscript-descriptor-mr-satisfy"
pins:
  - pin: "PIN-R4-net-miniscript"
    path: "src/psbt/mod.rs"
    blob: "9f57a3dc1693fd8447c52ba7198b9eb49b76bd27"
    lines: "405-413"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/psbt/mod.rs#L405-L413"
  - pin: "PIN-R4-net-miniscript"
    path: "src/psbt/mod.rs"
    blob: "9f57a3dc1693fd8447c52ba7198b9eb49b76bd27"
    lines: "414-436"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/psbt/mod.rs#L414-L436"
---

## What the text says

The container's rules give each input an optional stored sighash type. For an input spending a Taproot output, and for the proposed output type that follows it, the value a signer stores is zero, the default, and the signature carries no trailing byte. For an input spending an older output with a classical signature, the stored value is one of the standard classical set, and zero is not among them.

## The issue

The well-formedness pass turns the stored type of every input into a classical one and returns at once if the conversion refuses the value. It does this before it looks at whether the input holds any classical signature at all. An input that stores zero because it spends a Taproot or proposed output is correct under the container's rules, holds no classical signature, and still makes the pass return a non-standard-type error for the whole container.

## Does it matter

It refuses correct input rather than accepting incorrect input, so nothing is signed or spent that should not be. But every operation that begins with the pass is unavailable for such a container, which is the ordinary case for the proposed output type.

## What would fix it

Compute the target only where it is used, inside the walk over the input's classical signatures, or skip the conversion for an input that holds none. Either leaves the check's purpose intact, since the comparison it performs is meaningful only for classical signatures.

## Words I introduce

By the pass I mean the well-formedness routine that runs over all inputs before the operations that use it. By the target I mean the classical sighash type it computes per input and compares each signature flag against.

## What the code computes

The pass iterates over the inputs in order. For each input it first turns the stored sighash type into a classical one and propagates the failure immediately if the conversion refuses the value. Only afterwards does it walk that input's classical partial signatures and compare the flag of each against the target it has just computed. The target is therefore computed for every input, whether or not the input holds a classical signature, and its computation is the only step that can fail before the walk begins.

## Which invariant diverges

The pass is written to check one thing, that an input's classical signatures all carry the flag the input asks for. That check is meaningful only for inputs that hold classical signatures. The computation of the target, however, applies the classical reading of the stored type to every input. An input that stores zero because it spends a Taproot or proposed output satisfies the container's rules exactly, holds no classical signature, and still causes the pass to return a non-standard-type error for the whole container. The divergence is that a value correct under one set of rules is rejected by a check that reads it under another, at a point where the code does not yet know which set applies.

## Method

Read the pass from its first statement, identified every path that can return before the walk over partial signatures, and confirmed that the computation of the target is the only one and that it is unguarded. Checked that the walk below it concerns classical signatures alone, so that the guard the computation lacks would be the presence of such a signature. The comment immediately above the computation records that this point waits on an upstream change. No code was executed.
