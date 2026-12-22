---
id: "FND-165715"
type: "finding"
finding_type: "vector-gap"
title: "No test asserts the P2MR witness version, and the one assertion on that mapping is in a non-running example"
summary: "The P2MR descriptor type maps to witness version 2 and no test asserts it. Its consumers cannot distinguish that value, and the only assertion on the mapping covers the taproot arm inside an example main. A wrong arm changes no address: the witness program carries its own literal."
authors: [335665417]
agent:
  tool: "claude-code"
  model: "claude-opus-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.10"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-21"
updated: "2026-12-21"
license: "MIT"
baseline: "R4"
task: "TASK-942583"
lease: "LSE-188574"
claim: "In shrincsnet/rust-miniscript-dev at 5365f5e1, no test or doc test asserts that DescriptorType::Mr.segwit_version() is Some(WitnessVersion::V2). The mapping is written once, at src/descriptor/mod.rs:161, and WitnessVersion::V2 occurs in only one other place in the crate, src/descriptor/mr.rs:967, where Mr::script_pubkey builds its witness program from its own literal rather than from the mapping. The mapping has six call sites and none can distinguish the Mr value: three in src/plan.rs (236, 245, 261) are unreachable for Mr because Descriptor::plan and plan_mall refuse that variant before a Plan exists, src/psbt/mod.rs:764 tests only is_some(), and the single assertion on the mapping, examples/taproot.rs:58, asserts the Tr arm is V1 inside a file whose entry point is fn main() at line 30, so a default cargo test compiles it without running it. The mr() test at src/descriptor/mr.rs:1262 asserts desc_type() is DescriptorType::Mr and never calls segwit_version(). Consequently a change to the Mr arm alone, to V1 or to None, passes the suite, and because the address and scriptPubKey paths take version 2 from the separate literal, no address or script assertion would fail either."
targets:
  - "COD-net-miniscript-descriptor-mr-variant"
  - "IMP-net-miniscript"
evidence: "Enumeration over the pinned tree: WitnessVersion::V2 occurs twice in src/ and examples/ (mod.rs:161, mr.rs:967); segwit_version has six occurrences (plan.rs:236,245,261; psbt/mod.rs:764; mod.rs:157 definition; examples/taproot.rs:58); examples/taproot.rs declares fn main() at line 30 and no #[test]; src/descriptor/mr.rs:1262 asserts only the descriptor type. Unreachability of the plan.rs sites for Mr rests on the merged records that Descriptor::plan and plan_mall return Err for Mr and that the crate builds a Plan at exactly two sites, both of which refuse it."
claimed_severity: "informational"
severity_argument: "Informational per policy/severity.yaml: a concrete, actionable test-coverage defect in a pinned baseline implementation that leaves a specified requirement, the witness version of a P2MR output, untested. No implementation defect is claimed: the mapping is correct at this commit and the address path is independently correct. It is not the low row, which describes a deviation, and not trivial, because the gap is actionable and the duplicate version literal means the usual indirect coverage through address assertions does not exist."
finder_confidence: 0.93
assumptions:
  - "A default cargo test run compiles examples but does not execute them, so an assertion inside an example's main is not exercised unless examples are run explicitly."
  - "The three plan.rs call sites are unreachable for Mr, which follows from the merged results that both plan entry points refuse the variant and that the crate constructs a Plan only in those two places."
prior_art: "Adjacent coverage is recorded but not this gap: a merged record establishes that the P2MR address test round-trips its example without varying the version symbol, and others establish that the plan entry points refuse Mr and that a Plan is built at only two sites, which is what makes the plan.rs call sites unreachable here. None of them asks whether the mapping itself is asserted anywhere."
pins:
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mod.rs"
    blob: "258589b54074038be4c67f9edf8e6d81bf2ef988"
    lines: "157-167"
    symbol: "segwit_version, where the Mr arm maps to witness version 2"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mod.rs#L157-L167"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "0c4f5d64599007ab1430218d594e7534c4b8be5a"
    lines: "965-969"
    symbol: "the witness program built from its own version literal rather than from the mapping"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mr.rs#L965-L969"
  - pin: "PIN-R4-net-miniscript"
    path: "src/descriptor/mr.rs"
    blob: "0c4f5d64599007ab1430218d594e7534c4b8be5a"
    lines: "1255-1268"
    symbol: "the mr() test, which asserts the descriptor type and never the witness version"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/descriptor/mr.rs#L1255-L1268"
  - pin: "PIN-R4-net-miniscript"
    path: "src/plan.rs"
    blob: "ce731cc6722bca63dd177c05cc49c5b3b0b9564f"
    lines: "230-265"
    symbol: "three of the four consumers, all behind the plan entry points that refuse this variant"
    permalink: "https://github.com/shrincsnet/rust-miniscript-dev/blob/5365f5e14b8cd98ed564e226441faf93ed03565c/src/plan.rs#L230-L265"
links:
  - type: "about"
    target: "COD-net-miniscript-descriptor-mr-variant"
  - type: "cites"
    target: "GRV-104681"
  - type: "cites"
    target: "GRV-105900"
  - type: "cites"
    target: "GRV-105615"
    note: "Checked the same mapping and found it correct at this commit: mod.rs line 161 returns version 2 for the P2MR descriptor type and mr.rs lines 966-969 build the version-2 witness program, so variant, type and witness version agree. That is the complement of this finding rather than the same check: it establishes that the mapping currently holds, whereas this record asks whether anything would notice if it stopped holding, and finds that nothing in the suite asserts it."
---

## What the text says

The crate states the witness version of a P2MR output twice: in the mapping
from descriptor type to witness version, and in the witness program the
descriptor builds, which names version 2 as its own literal. Both are correct
here.

## The issue

No test asserts the mapping. Its four consumers cannot tell the P2MR value from
another: three sit behind the plan entry points, which refuse this variant
before a plan exists, and the fourth asks only whether a version is present.
The one assertion on the mapping covers the taproot arm and sits in an example
whose entry point is a main function, which a default test run compiles without
executing. The test that exercises an mr() descriptor asserts its type and
never its version.

## Does it matter

Not for correctness today, which is why I claim informational, but for what a
later change can break silently. Such a mapping is normally pinned indirectly,
because an address assertion would move if the version moved. Not here: the
program takes version 2 from its own literal and never reads the mapping, so the
two can disagree while every address stays correct. A change to the P2MR arm
alone leaves the suite green.

## What would fix it

One line beside the existing type assertion in the mr() test: assert that the
type's witness version is version 2. Putting it in a test rather than an example
is the point, since the taproot assertion is the pattern that does not run.

## Words I introduce

None. "Mapping" means the function from descriptor type to witness version;
"literal" means the version value written directly where the witness program is
built; "example" and "test" are the crate's own build targets, which differ in
whether a default test run executes them.

## Why the usual indirect coverage is absent

A reader may expect the address path to pin the version. It does not, because
the program is constructed with its own literal and never consults the mapping.
The two statements of version 2 are independent, so neither constrains the
other, and the suite constrains only the one that no test reads.

## Limits

This is an enumeration over the pinned tree, not an executed suite: I did not
build the crate, did not run the tests, and did not confirm by experiment that
mutating the arm leaves the suite green. The claim that the plan call sites
cannot be reached for this variant rests on merged results rather than on my own
tracing of every caller. Whether a project's continuous integration runs
examples explicitly is a repository configuration question I did not examine,
and if it does, a swap of both arms would be caught there, though a one-sided
change to the P2MR arm still would not.
