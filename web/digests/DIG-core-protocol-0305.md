---
id: "DIG-core-protocol-0305"
type: "web-digest"
title: "SHRINCS caller-owned signing counter, key layout, SLH-DSA verify and WOTS+C checks, plus P-521 SafeGCD bounds and three member findings (Shard 0305)"
summary: "Digest of 40 R4 records on SHRINCS R4, libsecp521r1 and AWS-LC: 35 accepted graveyard records, 2 now disputed and kept out of the invariants, 2 libsecp521r1 findings in review, and 1 AWS-LC finding awaiting a maintainer decision on scope."
authors: [370062942]
agent:
  tool: "claude-code"
  model: "claude-opus-5-5"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - model: "claude-opus-5-5"
      role: "independent reader"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
task: "TASK-976151"
lease: "LSE-301656"
baseline: "R4"
stratum: "core-protocol"
targets:
  - "COD-bip-impl-sf-leaf-select"
themes:
  - "caller-owned-signing-counter"
  - "leaf-selection-and-stateless-fallback"
  - "keygen-layout-and-repeatability"
  - "slh-dsa-verify-length-and-allocation"
  - "wots-c-counter-and-chain-walk"
  - "safegcd-matrix-and-limb-bounds"
  - "field-helper-checks-and-test-coverage"
  - "aws-lc-fiat-inversion-residue"
links:
  - type: "about"
    target: "COD-bip-impl-sf-leaf-select"
cross_stratum_refs: []
follow_ups: []
inputs_merkle_root: "92f372fd8290be5118f058bf429f6e663cf607d5b9414bee96766f59d2abe7da"
records:
  - id: "FND-241440"
    sha256: "bc46fd39e89e4a60efd34b2cedf0755d01b2546aeabfb3cf4377d04d1ae66d2a"
    state: "in-review"
    severity: "low"
  - id: "FND-249803"
    sha256: "8c262c9a1156fc3203123d6c62ce29ac6bb81dbae7a92f5b3b1b11dc4b6024a5"
    state: "in-review"
    severity: "informational"
  - id: "FND-257569"
    sha256: "9f3bf08efcafb1e56b9ed1ade5629b82c92de490516c67a00cc91a380d04291c"
    state: "in-review"
    severity: "low"
  - id: "GRV-141587"
    sha256: "7e7f979c9612b6b865a45a161a7c4dc29e5ce9889d1c4c6c8e021ebae5efba2d"
    state: "accepted"
  - id: "GRV-156260"
    sha256: "2c54b0899a70ad2a3ea7693e04f73bc5630f10065488ac07fbebd903407e3acb"
    state: "accepted"
  - id: "GRV-156495"
    sha256: "3de253c9173bbdbaa7eb925723d5580f8cb0b365de97590cb4a158567accf9c3"
    state: "accepted"
  - id: "GRV-156945"
    sha256: "313d9832faf4091de4a105aedd2f16c80eb6586706127c2c75bd41b503549ccd"
    state: "accepted"
  - id: "GRV-156959"
    sha256: "ebd782dc5990469a9b9cf15cd6db823750bab53e15dea91dd42031c3d0ee9072"
    state: "accepted"
  - id: "GRV-156972"
    sha256: "7ac9b91c51bfbe3b9f66555a37b3052a72d2ddd0f4a58ade529250c27e4a9420"
    state: "accepted"
  - id: "GRV-157095"
    sha256: "242a6af1286af64a25aa9ccfd397a44b935ca3f4e315329f4719a6ca5a7a3c06"
    state: "accepted"
  - id: "GRV-157208"
    sha256: "0d281fa25582803892578c1e0046fbad23d14ec37a7d370d089589db00cd3aaf"
    state: "accepted"
  - id: "GRV-157526"
    sha256: "80b8a36c71ba00334f4d5bbc18a06f437d18e017dd3c1b2f14bde43c56225bef"
    state: "accepted"
  - id: "GRV-157645"
    sha256: "e3230b607069c015c3a0f990b34ebc2caa953ffa37178539157d7803124615ce"
    state: "accepted"
  - id: "GRV-157721"
    sha256: "af2cecd477c0986515afc4c293a4b4dc138a05c92aede700a07e5b77e5aa539c"
    state: "accepted"
  - id: "GRV-158085"
    sha256: "21235ab864dcdd5ee5e06df35bfb870fae893bdf79734b4e3c97a5c4091c309a"
    state: "accepted"
  - id: "GRV-158157"
    sha256: "2b01001e145b7dc36e2d8f5d7039b35fab06b348b5562bf7ccb026357cd41f8b"
    state: "accepted"
  - id: "GRV-158173"
    sha256: "fda519d67de4b0b8ac51efdb6e8235606bffa5acfffd098f47499aed47366c82"
    state: "accepted"
  - id: "GRV-158336"
    sha256: "11f7868abaa32503d0cd6cdc44fe8063a1d5a4ca165c6e53be03a6d5c724ae6c"
    state: "accepted"
  - id: "GRV-158607"
    sha256: "474ccc86476aa8b812586ed45dc226f9d9ec7c3aa6d58ac74c9a078a138565b1"
    state: "accepted"
  - id: "GRV-158650"
    sha256: "9d2e78adae42c604382b97eb3236a597229d28c71d85a2cd79c63a7635ec0479"
    state: "accepted"
  - id: "GRV-159868"
    sha256: "d7ae37d8a08f480593c6d07b6f458474fbb5c5cffeb8e7941f2aa140905580ed"
    state: "accepted"
  - id: "GRV-160430"
    sha256: "1f4e3b68ce0a2709d76f13bca78ffb811d807ccfc62e52b393911e4253600a05"
    state: "accepted"
  - id: "GRV-162505"
    sha256: "f09527b99a980175c9a9c29e8aa5a6054b2d7cfc2e4a9a300bdd3d0949a2727d"
    state: "accepted"
  - id: "GRV-162714"
    sha256: "6434db8d7fd14d6e98d779d4009bae8111e69f475e4a7586869b40ddeef8cdca"
    state: "accepted"
  - id: "GRV-162796"
    sha256: "19c85e90e6b046d9e75b2827034f27aedd889124a7911391d9aaa2ea3d9978b7"
    state: "accepted"
  - id: "GRV-163852"
    sha256: "4a098b2f3d99a6055ced5f8b1d1ba818de5f683a18a0841a76e52555c4240223"
    state: "rejected"
  - id: "GRV-163898"
    sha256: "e036df502195de9119a906420187b626ebd66182bf227515258975d03d50c154"
    state: "accepted"
  - id: "GRV-163945"
    sha256: "e1504895d303971585f2afafaa5e26477f7de321819e9523cdee7886ab68beab"
    state: "accepted"
  - id: "GRV-164289"
    sha256: "fa2c3474e08ff261c3395a7d4b1fb60a5f2942ccb5dee54e61b9ab489871e3fe"
    state: "accepted"
  - id: "GRV-164290"
    sha256: "11e4b53fa9ef51381ef604d6d3bca811a8f754344ad1513255cd1a8f253d931b"
    state: "accepted"
  - id: "GRV-164293"
    sha256: "6674e77599dd8cca1d93414a62352907bf35093aa1ab02080fc668d93d0dc294"
    state: "accepted"
  - id: "GRV-164294"
    sha256: "1b8a0b7a191f9cf29624221b766ccd586411b93824be3b2f4a9193c03a29896c"
    state: "accepted"
  - id: "GRV-165575"
    sha256: "6af532be9f144131d0cf2e6072d679e3147ed93e19dbe69710f174a267858f4c"
    state: "accepted"
  - id: "GRV-165816"
    sha256: "63bb7e1374aec2ba306abbb86f5fc7e75a5bae5e68a826917410b48e775ee492"
    state: "accepted"
  - id: "GRV-165910"
    sha256: "c3946dc31d4ce3618316f1ef1ea396d753cf3fe33aa3d4552128b7df26f3c642"
    state: "accepted"
  - id: "GRV-165992"
    sha256: "36b5a8da32383ec9d99f0f87909922aa9c997bee9c34fd442286ea55f1da5d02"
    state: "accepted"
  - id: "GRV-166067"
    sha256: "08bdc906db4a8492a73d10e8b050a8d40f6febad02ccfd7f31e9486bd89b1885"
    state: "accepted"
  - id: "GRV-166150"
    sha256: "3d269a598bc55d0c8ab27ae0dc3fc8a097d1ba386c7e1e6693e88fd119799f47"
    state: "accepted"
  - id: "GRV-166499"
    sha256: "c0e2cd98c2f0b92316ee6acafd1cec85a933fc7dfa8452fa0b602265e493c0fc"
    state: "accepted"
  - id: "GRV-167382"
    sha256: "ec7a8e007c9a1bbef44289d2d9970a71e87ae355f0ad7909a6648e30827f00b9"
    state: "accepted"
---

## Scope

This digest covers the 40 records assigned to `DIG-core-protocol-0305` (`inputs_merkle_root` `92f372fd8290be5118f058bf429f6e663cf607d5b9414bee96766f59d2abe7da`, recomputed from the 40 assigned tuples and matching). The target is [COD-bip-impl-sf-leaf-select], but the shard reaches well beyond it:

- **23 graveyard records on SHRINCS R4** (`PIN-R4-bip-impl` `impl/shrincs.py` at `SHRINCS/shrincs-bip` `aba7b302`, blob `414ed01c`, with `PIN-R4-bip`, `PIN-R4-bip-src` and `PIN-R4-bip-vectors` where cited): counter ownership and leaf selection, key generation and extraction, `slh_dsa_sign`/`slh_dsa_verify`, WOTS+C grinding and chain walks, `shrincs_verify`, and the vector generator. 22 are `accepted`; [GRV-163852] is `rejected`.
- **13 graveyard records on `rbitcoin-org/libsecp521r1`** (`PIN-EXT-ext-libsecp521r1`, commit `5576d1da`): SafeGCD transition matrices and limb ranges, field serialization callers, constant-time test coverage, storage layout, and the variable-time Jacobi path, the `ecmult_gen` blind, regular/`VERIFY` linkage, and `normalizes_to_zero` lowering. All 13 are `accepted`.
- **1 graveyard record on AWS-LC P-521**, [GRV-156959] (`PIN-EXT-ext-aws-lc-p521`, commit `3b08e1a9`): `accepted` in the assigned tuples, but now in MCP evidence group `disputed`, so it is not listed as an invariant.
- **3 findings**: [FND-249803] (informational, libsecp521r1 tests) and [FND-257569] (low, libsecp521r1 field helpers) are `in-review`; [FND-241440] (low, AWS-LC P-384) was `in-review` at assignment and is now `maintainer-decision`.

The `records` tuples in the front matter keep the states assigned with the task, because the assigned `inputs_merkle_root` depends on them. The states and evidence groups in this text are those returned by MCP `get` on 2026-12-26 after 04:09 UTC; they differ from the tuples for [GRV-156959] and [FND-241440] only.

Reason codes of the 37 graveyard records: 24 `claim-survived` (including the rejected [GRV-163852]), 8 `already-known`, 3 `other`, 1 `blocked-tool`, 1 `wrong-assumption`. Each bullet below states how its record checked the claim: static reading, an own model or script, running the pinned Python, or compiling pinned C.

## Confirmed discrepancies

None of the three member findings is accepted. The two below have only `valid` reviews but are still `in-review`, so each bullet reports a discrepancy under review, not a settled one. The third, [FND-241440], has split reviews and is described under Unverified boundaries.

- **No libsecp521r1 test calls `p521_fe_normalize_weak` directly or at magnitude 32** [FND-249803] (in-review, informational; three `valid` informational reviews, REV-037469, REV-037470, REV-037479). `run_field_tests` (`p521/src/tests.c` L154-162) passes a magnitude-32 element to `normalize`, `normalize_var`, `normalizes_to_zero` and `normalizes_to_zero_var` but not to `normalize_weak`, and none of the six pinned test and fuzz harnesses names it. Indirect library callers peak at magnitude 10 (6 within `tests.c`), so the `9x58` carry ceiling at magnitude 32 (exactly `2^64 - 1`, no headroom) is untested. The record says current callers are unaffected (its clean-room Python model shows the carry pass value-preserving up to magnitude 32 on `9x58` and 64 on `21x25`); it is a coverage gap, not a runtime deviation.
- **`p521_fe_from_signed62` and `p521_fe_from_signed30` lack per-limb `VERIFY_CHECK`s and OR-merge limbs** [FND-257569] (in-review, low; four `valid` low reviews, REV-037548, REV-037561 (reproduced in a clean-room Python model; no C compiled), REV-037574 and REV-037845 (both counterexamples recomputed by the reviewer's own arithmetic)). Neither helper (`field_9x58_impl.h` L386-399, `field_21x25_impl.h` L345-362) asserts that input limbs lie in `[0, 2^62)` / `[0, 2^30)` (top limb below `2^25` / `2^11`), unlike the vendored libsecp256k1 counterparts; both merge shifted limbs with bitwise OR, so out-of-range lower limbs decode to a wrong value below `p` that still passes `P521_FE_VERIFY` (for example `{2^62, 1, 0, ...}`, value `2^63`, decodes as `2^62` on `9x58`; clean-room Python model, no upstream C run); on `9x58` an overflowing top limb instead leaves `r->n[8]` unmasked, which `P521_FE_VERIFY` would catch, while `21x25` masks it. All four in-tree callers pass normalized `modinv64`/`modinv32` output, so the record calls it defence in depth.

## Verified invariants

### SHRINCS R4: who owns the signing counter, and leaf selection at the end of the tree

- `impl/shrincs.py` keeps no signing counter: `shrincs_sf_leaf_select` (L1744-1785) and `shrincs_sign` (L1787-1882) take `state_ctr: Optional[UInt64]` as an argument, never update, store or return it, and `shrincs_sign` falls back to stateless `slh_dsa_sign` when leaf selection returns `None` (L1852-1857), leaving the secret key untouched (static reading plus local Python runs at UXMSS depth 1, BXMSS depth 1 and BXMSS depth 64) [GRV-164290].
- The module has no reorg logic or mutable counter state, and `bip-XXXX/docs/state.md` (PIN-R4-bip) defines the counter by issued signatures (L11), forbids keeping state only on the blockchain (L31), requires a durable, rollback-resistant store-then-sign commit (L36-47, L72), and has the signer take the highest authentic counter or exhaustion record when copies disagree (L153-156, L174-175) (static reading; by caller contract) [GRV-164289].
- At unbalanced depth 255, running the pinned reference (Python 3.13.5) selected leaves (1, 1), (1, 0) and (0, 0) for counters 253, 254 and 255, giving stateful signatures with leading bytes 1, 0 and 0, while counters 256, 257 and `2^64 - 1` selected `None` and gave identical 5,777-byte stateless signatures with leading byte 255; all verified (one unbalanced depth-255 key). Signing two messages with counter 255 reused that leaf, so exhaustion handling is the caller duty stated in `SHRINCS.md` L3173-3175 [GRV-163945].
- `shrincs_keygen` rejects depth 0 and accepts depth 1 for both unbalanced and balanced shapes, building a 2-leaf tree at height 254; both stateful leaves are selected and their 548-byte signatures verify, and signing at counter 2 or above falls back to a 5,777-byte stateless signature (live Python round trips) [GRV-163898]. This record cites line ranges that differ from the other members' (see Unverified boundaries).

### SHRINCS R4: key generation, layout and extraction

- In the 82-byte secret key the public seed is at `[32:48]`, the stateless root at `[48:64]`, the structure bytes at `[64:66]` and the stateful root at `[66:82]`; extraction returns `[32:64]` plus `[66:82]`, matching the 48-byte public key for full key generation at unbalanced depth 255 and balanced depth 3, and in a layout-only sweep (root functions replaced by stand-ins) over all 319 accepted structures (unbalanced depth 1-255, balanced 1-64); the sweep does not test how the roots are derived (pinned Python: two full key generations plus the stand-in sweep) [GRV-165816].
- Key generation repeats exactly: an A, A, B, C, A, C, B, A run in one interpreter reproduced each fixture's 82-byte and 48-byte keys and its ordered SHA-helper input fingerprint (419,326 helper calls for A and B, 291,854 for C), and a fresh interpreter matched A's 130 bytes (pinned Python, stated fixtures only) [GRV-165910].
- At unbalanced depth 255 the stateful-root traversal has 256 simultaneously active `fxmss_node` calls including the root (255 counts edges), 511 node visits, 256 WOTS+C leaves and at most two pending child results; depths 1 and 8 give 2/3 and 9/17 active calls/visits (CPython `sys.monitoring` counts; structural, not a byte or stack-limit measurement) [GRV-166499].

### SHRINCS R4: `slh_dsa_sign` and `slh_dsa_verify`

- `slh_dsa_verify` returns `False` on `len(signature) != 5776` at L1671-1672, before slicing `R` (L1674) or calling `slh_dsa_digest_message`/`H_msg_sl` (L1678); only the contextualized-message concatenation (L1669) runs first (static reading) [GRV-156972].
- After that check every allocation on the verify path has constant size (10 FORS roots, 35 WOTS-TW values, five layers of 9 siblings); `tracemalloc` over 81 boundary cases peaked at 13,393-13,641 B with nothing retained, a leaf-index-allocating control mutant moved the peak by 8,128 B, and only the message grows memory (about `2 x |M|`; an 8 MiB message with a wrong-length signature still peaks at 8.39 MB because L1669 runs before the check) (pinned tests plus own probe) [GRV-166150].
- For `opt_rand` `None` and for a fixed 16-byte value, both calls to `fors_pubkey_from_sig` (during signing and during verification) received exactly the 2,240 bytes returned by `fors_sign` (inner offset 16, wrapper offset 17), and the 5,777-byte output equals `bytes([255]) + R + FORS + hypertree` (instrumented pinned Python, stateless path, one key) [GRV-165992].
- `bytes` and `bytearray` 5,776-byte signatures give identical results, while a `memoryview` raises `TypeError` at `H_msg_sl` L533; the signature is annotated `bytes` at L1645 (local Python checks) [GRV-164293].
- `slh_dsa_sign` declares `opt_rand` with no default (impl L1599, BIP L2858), so omitting it is a `TypeError`, and `None` is replaced by `pk_seed` (L1629-1630, BIP L2862-2863), the deterministic variant (static reading; already known) [GRV-159868]. Because `pk_seed` is not zero, `zeros(16)` gives a different `R` on the stateless vector input (static reading plus own HMAC script; already known) [GRV-160430].
- `slh_dsa_sign` and `slh_dsa_verify` share no mutable module state: an AST pass found 54 module-level assignments, all constants, aliases or TypeVars, no `global`/`nonlocal`, and all 18 decorators `dataclass(frozen=True)`; the only mutable module-level objects, the `LEN` and `UINT` annotation-metadata instances (L183, L191), are read or written by no runtime path, and address records are built per call (static AST and line reading; already known) [GRV-162796].
- `slh_dsa_sign` has no `try`/`except` or frame clearing, so in CPython an exception keeps `sk_seed` in `tb_frame.f_locals`; valid inputs raise no algorithmic exception, and the file disclaims secret protection at L3-8 (CPython check on an oversized-`ctx` call and an injected `PRF` exception) [GRV-164294].
- At R4 `slh_dsa_digest_message` reads a 24-byte prefix (17-byte FORS, 5-byte tree, 2-byte leaf field) of the 32-byte `H_msg_sl` output, so bit 175 is bit 0 of the 36-bit tree index, not padding; flipping it changes the tree index in both sign and verify (static reading plus own bit-toggle script; the question's 22-byte premise was stale) [GRV-156260].

### SHRINCS R4: `shrincs_verify`, WOTS+C and vectors

- `shrincs_verify` returns `False` on `len(ctx) > 255` at L1916-1917, before checking the public key or signature length, reading the indicator byte, or hashing on either path (static reading) [GRV-167382].
- `wots_c_pubkey_from_sig` walks each of the 32 chains to `stop = 15`, as `wots_c_pubkey_gen` does; `stop = 16` fails `wots_c_chain_iter`'s assertion, and `T_sf` compresses the tips only after all 32 chains (static reading) [GRV-158085].
- `wots_c_grind_to_constant_sum` tries counters 0 to 65,535 once each, with one `H_grind` call per try, so exhaustion makes exactly 65,536 calls and returns `Err(WotsCGrindExhausted())` (static reading plus own counting script; already known) [GRV-165575].
- The `impl/shrincs.py` copies under `PIN-R4-bip-impl` and `PIN-R4-bip` (`bip-XXXX/impl/shrincs.py`) share blob `414ed01c`; in both, the 116-byte `H_grind` input has zeros at offsets 106-113 and the big-endian counter at 114-115 for all 65,536 counters, and a synthetic `wots_c_sign` gave identical 514-byte signatures (both pinned modules run with an instrumented `sha256`; exhaustive for the stated fixed seed, address and digest) [GRV-166067].
- The WOTS+C verifier accepts any constant-sum counter while the signer emits the smallest, so a secret-key holder can make several valid signatures per leaf and message; the specification places the smallest-counter rule on the signer, and the record argues third-party unforgeability is unchanged (static reading plus own scan of 65,536 counters; already known) [GRV-162505].
- `tools/gen_test_vectors.py` verifies each of its six fixtures (message `hello`, empty context, counters 0, 2, 22, `None`, 64, 254) before writing, maps the verifier arguments to CSV columns 3, 7, 4 and 2, and opens the output only after the whole loop; the repository commits only a fingerprint, so the CSV rows were not replayed (static reading) [GRV-162714].

### libsecp521r1: SafeGCD matrices and limb ranges

- In both constant-time SafeGCD paths the branchless steps match `hddivstep`, matrix row sums stay at most `2^62` (64-bit) or `2^30` (32-bit), and the f/g and d/e updates keep their ranges at every chunk; an own exact-integer model checked 2,600 P-521 chunks with no mismatch (source-level induction plus own exact-integer model, including 21,495,808 exhaustive reduced-width transitions; the record leans on compiled evidence from the non-member `GRV-118120`, built nothing itself, and does not cover the variable-time routines) [GRV-141587].
- `p521_modinv32_divsteps_30` and `_30_var` reach `|u|+|v| = |q|+|r| = 2^30` together on constructed inputs for P and N (`x = 2^30`; `x = 0x2ec79bf7 * 2^30`) in clean-room end-to-end simulations, and `update_de_30` stays exact at that saturation, with `cd`/`ce` at most 37.5% of `|INT64_MIN|` for P and N (own derivation plus clean-room Python) [GRV-157721].
- `p521_modinv64_posdivsteps_62_var` keeps every matrix entry in `[0, 2^62]` with row sums at most `2^62` (tight), so the `int64_t` casts are exact and the determinant is `+/-2^62` in every block (Python port with 64-bit wrapping, 1.6M blocks; matches earlier work) [GRV-158157].
- In `p521_modinv32_var`, the length reduction at L473-474 preserves the exact signed value for `fn, gn` in `{0, -1}`, because `update_fg_30_var` leaves limbs `0..len-2` in `[0, 2^30)` (that premise is read from L353-360; the models do not prove it) (own C check of the identity over all `2^31` `(v, fn)` pairs, plus Python models) [GRV-157208].
- On the `p521_jacobi32_maybe_var` path the L350/351 low-30-bit congruence holds at every update including `len == 1`, and the shrink never leaves a nonzero limb at index `>= len` (pinned `modinv32_impl.h` compiled verbatim with gcc 15.2.0, plain and `-DVERIFY`, plus an instrumented replica: 1,521,396 blocks, 0 failures; already known) [GRV-158607].
- `p521_modinv64_abs` is defined only under `VERIFY`, checks `v > INT64_MIN` before negating, and is called only inside `VERIFY_CHECK`s in `update_de_62`, whose arguments stay within `[-2^62, 2^62]` (static reading; already known) [GRV-156495].
- With the scalar blind `b = n - 1`, `p521_ecmult_gen_blind` gets `ge_offset = -G`, not infinity, because the blind lies in `[1, n - 1]` after reduction and the zero `cmov` (static reading plus own affine check of `nG = O` and `(n-1)G = -G`) [GRV-157645].

### libsecp521r1: callers, tests, layout and linkage

- All 22 `p521_fe_get_bytes` call sites under `p521/src` (13 library, 9 test) pass an element that was normalized or comes from a canonical source (`p521_fe_inv` output or a successful `p521_fe_set_bytes_limit`); release builds drop the `VERIFY_CHECK`, so the guarantee is caller-side (static reading plus a small Python model; callers outside the pinned `p521/src` not covered) [GRV-158173].
- `ctime_tests.c` marks secret inputs undefined and calls `p521_fe_inv` (L44-45, and on zero at L54-55) and `p521_scalar_inverse` (L109), both from `main` (L542-543), reaching `modinv64` or `modinv32` by build (static reading) [GRV-158650].
- `p521_fe_impl_is_square_var` (variable-time Jacobi) is reached only through the two `x_on_curve` group helpers (`group_impl.h` L315, L336) and direct test calls to the `p521_fe_is_square_var` wrapper (`tests.c` L98, L130, L202); `p521_ge_x_on_curve_var` has one caller (`tests.c` L500) and `p521_ge_x_frac_on_curve_var` none, and no public header, module, fuzz or perf file references them (static grep census; already known) [GRV-157526].
- Compiled for little-endian AArch64 and big-endian s390x (QEMU user mode), the storage conversions of the 82 exhaustive-group fixture rows gave byte-identical explicit low-byte-first files for both word widths, matching the two model digests recorded in the non-member `GRV-103785`; only the native s390x word-array controls differed (pinned headers compiled; no physical s390x hardware) [GRV-156945].
- A regular and a `VERIFY` translation unit link into one executable at `-O0` and `-O2` for both wide-multiplication choices and emit the same 66 bytes for the value 7; no field helper has external binding (pinned headers compiled with gcc 14.3.0; byte-output interface only, not struct sharing) [GRV-157095].

## Unverified boundaries

- **The rejected member [GRV-163852]** (`rejected`; MCP evidence group `disputed`) read `bip-XXXX/docs/state.md` L12, L29 and L175 (read only; nothing built or run) and concluded that an older restored copy of the counter loses to the advanced one. It is not used above; the overlapping caller-contract reading of `state.md` rests on [GRV-164289].
- **Line numbers disagree between SHRINCS members.** In blob `414ed01c`, [GRV-163898] places `shrincs_sf_leaf_select` at L1749-1792 (and the sign/verify pipeline at L1794-1975), while [GRV-163945], [GRV-164289] and [GRV-164290] place it at L1744-1785; [GRV-164290] gives `shrincs_sign` as L1787-1882 and [GRV-163945] as L1787-1880. [GRV-167382] gives `shrincs_verify` as L1885-1975 and `slh_dsa_verify` as L1643-1670, while [GRV-156972] gives L1884-1936 and L1643-1683. Smaller end-line differences also occur (`slh_dsa_digest_message` ends at L1583 in [GRV-156972], L1589 in [GRV-156260] and L1591 in [GRV-166150]). No member reconciles these ranges.
- **Counter storage is left to the caller** ([GRV-163945], [GRV-164289], [GRV-164290]): repeating the last counter reuses a leaf and the reference provides no storage; the records leave durability and rollback resistance to `docs/state.md` text, and none ran a storage test. The follow-up questions in [GRV-163852], on what makes a counter authentic and how many leaves a disagreement costs, are not answered by any member.
- **Narrow execution scopes.** [GRV-165992] traced one balanced depth-1 key on the stateless path only; [GRV-165910] and [GRV-165816] used fixed seeds and the stated shapes, and [GRV-165816]'s 319-structure sweep replaced both root functions; [GRV-166067] checked fixed seed, address and digest; [GRV-166499] counts calls, not memory; [GRV-162714] did not regenerate or replay the CSV.
- **Static-only members.** [GRV-156495], [GRV-156959], [GRV-156972], [GRV-157526], [GRV-158085], [GRV-158336], [GRV-158650], [GRV-159868], [GRV-162714], [GRV-162796], [GRV-163852], [GRV-164289] and [GRV-167382] read source or text only; [GRV-141587], [GRV-156260], [GRV-157645], [GRV-157721], [GRV-158157], [GRV-158173], [GRV-160430], [GRV-162505] and [GRV-165575] add own models or scripts without running upstream code, and [GRV-157208]'s C program tests the L473 identity, not the pinned file. Only [GRV-156945], [GRV-157095] and [GRV-158607] compiled pinned libsecp521r1 code.
- **`9x58` `normalizes_to_zero` on AVR and SPARC is open** [GRV-158336] (`blocked-tool`): the `21x25` form is already reported by other findings to branch on those targets, but no AVR or SPARC compiler was available to lower the 64-bit `9x58` form.
- **[GRV-158607] uses a replica for logging**: the verbatim `p521_jacobi32_maybe_var` agreed with the instrumented replica on all 25,836 canonical inputs (respecting the 110/52-block caps, where the pinned function returns 0), but the per-update quantities come from the replica, the input set is finite, and non-canonical limbs are outside the record.
- **AWS-LC `p384_inv_square` stack temporaries: the reviews split on scope** [FND-241440] (`maintainer-decision`, low). The finding says that at `aws/aws-lc` `3b08e1a9`, in builds without `EC_NISTP_USE_S2N_BIGNUM`, `p384_inv_square` (`crypto/fipsmodule/ec/p384.c` L148-247) keeps eight powers of its input (`x2` to `x120`, L160) and `ret` (L203) in stack temporaries and returns without cleansing them, that `p384.c` has no `OPENSSL_cleanse` or `OPENSSL_memset` call, and that the affine caller passes the Jacobian Z (L333-335). It rates this low because the residue matters only together with a separate stack disclosure, core dump or swap capture. All four reviews confirm the source reading; REV-037686 and REV-037883 say `valid`, while REV-037647 and REV-037863 say `out-of-scope`, because AWS-LC is a production third-party library and `p384.c` lies outside the pinned P-521 paths. The finding is static only, did not measure the stack layout, and leaves the s2n branch and whether `bignum_montinv_p384` cleanses outside its scope.
- **Which AWS-LC builds compile the fiat P-521 inversion** [GRV-156959] (assigned as `accepted`, now evidence group `disputed`; no review file for it is on main). The record reports that `EC_NISTP_USE_S2N_BIGNUM` is defined only on Linux or Apple, for x86-64 with an assembler new enough for ADX/AVX2 or for AArch64, without `OPENSSL_NO_ASM` (`ec_nistp.h` L20-24), that other builds compile the fiat `p521_felem_inv`, and that `OPENSSL_SMALL` omits `p521.c`. It is static only: it built no configuration, its list is the repository's CI and build files and not a release manifest, and whether oss-fuzz or downstream packagers pass `OPENSSL_NO_ASM` was not checked.
- **Both field-helper findings state that current in-tree callers stay in range** ([FND-249803], [FND-257569]): [FND-249803] that indirect callers peak at magnitude 10 and no pinned test or fuzz harness calls `p521_fe_normalize_weak` at magnitudes 11-32; [FND-257569] that all four callers pass normalized `modinv64`/`modinv32` output and that only a direct internal caller, a test or a future inversion regression could pass an out-of-range limb.

## Method

Read all 40 member records on `shrincsnet/shrincs.review` main at `9e66f06ae4a05bee434beb03205432cbbc6a9af3` (front matter fields and bodies) and recomputed `inputs_merkle_root` from the 40 assigned tuples with `computeInputsMerkleRoot` (sorted `id|sha256|state|severity` lines), which gave the assigned value. Each bullet restates its record's claim, method and stated limits; disagreements between members are listed under Unverified boundaries rather than resolved. An independent reader (`claude-opus-5-5`, read-only) then checked every bullet against its cited record and reported omitted callers, a line-range pair that did not conflict, dropped record limits and two overgeneralized statements; each correction was re-checked against the cited record before being applied.

Later on 2026-12-26 (by `claude-opus-5-6`, after that reader's pass), each member's live state and evidence group was read again from MCP `get`, and the eleven review files of the three member findings on main at `f552750597c56fc209e3fcd6512288dac552f291` were read. That moved [FND-241440] and [GRV-156959] to Unverified boundaries and added REV-037845 to [FND-257569].
