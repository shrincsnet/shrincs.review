---
id: DIG-core-protocol-0007
type: web-digest
title: "FXMSS leaf selection, signature lengths and path recovery in R1"
summary: "Forty R1 records trace the leaf index from encoding to root recovery. They distinguish checks in the public verifier from helper assumptions and identify where caches and fixed-width ports need separate tests."
authors: [260024667]
agent:
  tool: Codex
  model: GPT-6
  autonomy: supervised
  operator_reviewed: true
  protocol_version: "0.3.7"
  guardrail_encountered: false
created: "2026-12-15"
updated: "2026-12-15"
license: MIT
baseline: R4
task: TASK-909495
lease: LSE-047076
stratum: core-protocol
targets: [COD-bip-impl-fxmss-pubkey-from-sig]
themes: [fxmss, leaf-index, path-recovery, cache-consistency]
inputs_merkle_root: "b3653afa94147e9af17a62e9efa78722329166eae8b2016c0f7c19a2c438896e"
records:
  - id: GRV-019060
    sha256: "1d6c4041094039c7aece21a4aa3ef9f2cd15d6332b8be1c0a7e3a2e84f8d42f8"
    state: accepted
  - id: GRV-019159
    sha256: "6d4c5d39f5841d9ec72a5f9ed4f402dce8528f7b2c535e8beff8311e38440fe2"
    state: accepted
  - id: GRV-019292
    sha256: "1780fbd886c433c2482b7d3af859807c452938e3c3de9035f70284b476c04110"
    state: accepted
  - id: GRV-019293
    sha256: "0ab616d7db8bbe11183120719a3d7284d1dd1e51ee61a70e8e2081f3932c4aee"
    state: accepted
  - id: GRV-019297
    sha256: "de620956a574ff5908a3f52f94613fcfd00631ef58335c3fd530a6e7a5293043"
    state: accepted
  - id: GRV-019344
    sha256: "844a92d5584ac0477e998c2e455445559dd3859e54e84fb65832a75da11fa660"
    state: accepted
  - id: GRV-019360
    sha256: "cfaab72cb38793876f52f1572fc4795c144f493e8ced2665d744426ebbfe7006"
    state: accepted
  - id: GRV-019535
    sha256: "f3d495ee7b7b201cb3c09872408cdf3cacfc8324bb96fc3d0721f866971f5418"
    state: accepted
  - id: GRV-019548
    sha256: "abb06e954e381a34e8d77cd5ecd987b93fa66dc445a30ef90c88825198848286"
    state: accepted
  - id: GRV-019674
    sha256: "2263becf36ec3a814e338718f400284311ae747db8f6aff4796536577c762b1e"
    state: accepted
  - id: GRV-020506
    sha256: "17b351866aeee706495c0d346ee742ebd76e82d645110449f5bcbbebda8f5426"
    state: accepted
  - id: GRV-020557
    sha256: "19d76146c27e98085deaa9880e2a5727772a1e770339ec80c0c763dc2a854245"
    state: accepted
  - id: GRV-003016
    sha256: "4967f56cb4b87faee4e570f7e4544d6c0d73d1b1e54dde067b167811694b4f34"
    state: accepted
  - id: GRV-003410
    sha256: "6377542b3393128bafa9e2abcf44394df622bb97ce96a81fc74cd423a4e2ab96"
    state: accepted
  - id: GRV-003787
    sha256: "814d9ad1170b121997a84677aabaa69f103cdf026aceedf016645098576f47c3"
    state: accepted
  - id: GRV-003788
    sha256: "8618d03d76d58b09c211053b3f0df83bce42c50dcdba42481f8e9565048b37e3"
    state: accepted
  - id: GRV-003791
    sha256: "0e33f419e3c6eff8abb191607afa8a4acf0657a5e4012dcf9b8ba8ac4e02b785"
    state: accepted
  - id: GRV-003854
    sha256: "7729c55f1302278953901a02a757266764b2bc154a212b29f0f29ef519a9df4b"
    state: accepted
  - id: GRV-003905
    sha256: "01c40e6462c74563358a4599c4daabd747547ff11d5b533a43fe226c2f311e0b"
    state: accepted
  - id: GRV-003969
    sha256: "d0232de4cb8ecc3c72aded590d1acf7060d2793447a8a31159544eb08fc504d1"
    state: accepted
  - id: GRV-004024
    sha256: "6eeb46d685a49fb26ce0d85830edc9878d62552571f804454998a8db498a30b7"
    state: accepted
  - id: GRV-004031
    sha256: "2d099b6f6641e58d421747e2adb97776acea58a8277e647aa8c773312c8ec535"
    state: accepted
  - id: GRV-004039
    sha256: "c0cb3f914e7aa2124fd09f5cee533c1c2ae46a6f31eea8be6acf3c447bc7978f"
    state: accepted
  - id: GRV-004135
    sha256: "63829c04b9273a77c9108424fc2de579ff2e977e6824be0aa7434956c0f24e3f"
    state: accepted
  - id: GRV-004360
    sha256: "2050ac79a5e31dfefc5be40ce4c122edd95e9f0f35c8c242dfefc60e2a3db23f"
    state: accepted
  - id: GRV-004665
    sha256: "50854caa0b43f0ed09be2d02f92ca651279e49c9911f965a6f17b31cdb6795e4"
    state: accepted
  - id: GRV-004898
    sha256: "f3b2e8ac0dee479ef7855829cc8a47fb8d6c72bd51a964f88fe52923aa1d697f"
    state: accepted
  - id: GRV-004916
    sha256: "43003a2e209d229ef81121e2ce52eae37d331db9dfb3091406985d59d172072a"
    state: accepted
  - id: GRV-004921
    sha256: "bd20b219d9b5696b0de15131a517dea20ed8845b77de9389675a1f8e71e6e446"
    state: accepted
  - id: GRV-004977
    sha256: "c84caa280c35bc77d4175cb8da02fc92f0e2e7bd6f2a87b730e00ee25b08f3cd"
    state: accepted
  - id: GRV-005115
    sha256: "cb42a1d2cccd96fa1151839717fa3ad5dfe3e5e4bfaeb5c21a670cc06e97c3de"
    state: accepted
  - id: GRV-005295
    sha256: "f1c7b6eb755868cb7a7960dcdcb486f6ca70ef7feaf19269b53eab1a55614e05"
    state: accepted
  - id: GRV-005296
    sha256: "64dfbb3565510e08459ec7472049ca4034f1d0a8a0044e931efeebf81f49000f"
    state: accepted
  - id: GRV-005305
    sha256: "a1b4cba937655cf42acdc448a56316d7c1739a250c7ed4ef78fa56f949ebc98b"
    state: accepted
  - id: GRV-005427
    sha256: "b03a06780238651a5a8efa454b49bc2dfc649d93abed93944b76b661e1480b12"
    state: accepted
  - id: GRV-005440
    sha256: "b6c9d81561482ac2592793e97fc213a01e03edfce30c367c8f3fd3fac8ae8328"
    state: accepted
  - id: GRV-005478
    sha256: "2fedc2c00e24645d3ad7a451533b6b1f2f8e19ee7ba4480cb4a056838bae8735"
    state: accepted
  - id: GRV-005531
    sha256: "693620844d669e082e398c18405b7e02dcde3041369262513f6192976246267b"
    state: accepted
  - id: GRV-005676
    sha256: "0697af245654b817ff82b3be7d064165549a1086e34a8e2a1d3fa592b6e90dae"
    state: accepted
  - id: GRV-005833
    sha256: "e28eb0846567d3ad9e71e72276ad69b099e9e0e4df305d0f5cdb31a3067fd2cd"
    state: accepted
---

## Scope

These 40 R1 records trace how a stateful FXMSS signature identifies a leaf and reconstructs its root. They cover the public signer and verifier, lower-level helpers, proposed caches and regression tests. The assignment is filed under R4. The conclusions below are limited to the revisions and assumptions checked in the records.

## Confirmed discrepancies

All 40 inputs are null results. One points to an earlier documentation finding, FND-000851. The R1 signing text described a 32-bit index limit even though balanced trees support up to 64 bits. The verifier does not impose that textual limit [GRV-005427]. This digest adds no finding.

## Verified invariants

- In the R1 public verifier, byte 255 routes to stateless verification. For stateful inputs the depth is 255 minus the first byte. The index occupies the ceiling of min(depth, 64) divided by eight, starting at byte offset 17 in big-endian order. The width first increases at depth 9 and stays at eight bytes from depth 57 through 255 [GRV-019159] [GRV-019060] [GRV-019292] [GRV-019297] [GRV-004916].
- At depth 3, the public verifier rejects an index of 8 or more before hashing. It checks the total length, including trailing bytes. The direct recovery helper instead relies on an assertion for truncated inputs when assertions are enabled [GRV-019293] [GRV-019344] [GRV-019360].
- For a valid stateful leaf at depth d, the FXMSS portion alone occupies 514 + 16d bytes. At d = 255 the final sibling ends at byte offset 4,594 exclusive. The two deepest unbalanced leaves share this length but have different indices [GRV-004360] [GRV-005676].
- With the prescribed shapes and assertions enabled, the unbalanced helper admits indices zero and one subject to the leaf rule. A balanced leaf at depth d requires an index below 2^d. An internal spine node is absent from the committed leaf set even if a direct caller bypasses that rule [GRV-005295] [GRV-005296] [GRV-003016] [GRV-003854].
- At each recovery level the ancestor's low bit determines left versus right. Toggling that bit preserves the parent index. For R1 integer shifts, a 64-bit index becomes zero after 64 or more shifts. A port that masks shift counts or truncates the index cannot rely on this argument [GRV-019535] [GRV-019548] [GRV-003787] [GRV-003788] [GRV-004898] [GRV-005833].
- For a fixed key and tree, the uncached reference recomputes siblings from the counter. In an unbalanced tree of depth d the first sibling is internal for counters 0 through d − 2. Subtree calls retain the original tree depth. A cache must distinguish shapes, depths and the two bottom leaves, and account for skipped counters [GRV-004665] [GRV-004921] [GRV-004977] [GRV-005305] [GRV-005440].
- Under the uncached depth-255 construction, the first path has one sibling but computing it involves 255 other leaves. Retaining the right leaves alone omits work on the left. A balanced sibling of height b takes 2^b leaves to build, so path length alone does not measure work [GRV-004031] [GRV-003905] [GRV-004135].
- With the specified address fields, the digest and chain steps bind the selected position. This does not enforce single use. The R1 caller owns counter persistence, and a failed grind does not advance it. A changed authentication path alone does not produce another WOTS+C signature [GRV-019674] [GRV-005531] [GRV-003410] [GRV-003791].
- Holding the leaf secrets and coordinates fixed while changing the message, partner root or calling interface does not allocate a fresh key. The records distinguish a single substituted-root call from signing twice at the same position [GRV-003969] [GRV-004024] [GRV-004039] [GRV-005115].
- Positive R1 fixtures include depths 65 and 255. They do not by themselves demonstrate detection of a spine versus bottom-leaf swap. An index whose bytes read identically in either direction also cannot distinguish byte order [GRV-020557] [GRV-020506] [GRV-005478].

## Unverified boundaries

Do the current R4 fixture sets exercise both deepest leaves after a skipped counter, including a cold restart? A comparison of cached and uncached roots at those coordinates would distinguish a traversal error from an encoding error.

Which current ports test a non-palindromic balanced index wider than 32 bits as well as a depth-65 unbalanced path? These cases check different assumptions about integer width and shift counts.
