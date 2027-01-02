---
id: "FND-397261"
type: "finding"
title: "shrincs-c on arm64 macOS: two verify calls in a row accept a message the signer never signed"
summary: "The stateful verifier ignores a failed sum check and hashes an unset 16-byte array. On arm64 macOS that array can share a stack slot with the stateless verifier's input copy (current LLVM clang; Apple clang for sets L and B), so a rejected call then a valid signature accepts another message."
authors: [312436270]
agent:
  tool: "claude.ai"
  model: "claude-mythos-5-2"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - model: "claude-fable-5-2"
      role: "independent disproof reviewer, and review of the final record"
    - model: "claude-opus-5-5"
      role: "conversion to record format and edits"
    - model: "claude-opus-4-8"
      role: "wording review"
created: "2027-01-02"
updated: "2027-01-02"
license: "MIT"
baseline: "R4"
pins:
  - pin: "PIN-R4-famB-c"
    path: "src/shrincs.c"
    lines: "197-227"
    symbol: "shrincs_verify_stateful (unset sf at 199-200) and shrincs_verify_stateless (sf copied from input at 225-227)"
    permalink: "https://github.com/BlockstreamResearch/shrincs-c/blob/345b0a64ce8d00c16c35952375dea6d13ec48c85/src/shrincs.c#L197-L227"
links:
  - type: "about"
    target: "PIN-R4-famB-c"
  - type: "cites"
    target: "FND-003437"
  - type: "cites"
    target: "GRV-022119"
  - type: "cites"
    target: "FND-022262"
  - type: "cites"
    target: "FND-003585"
  - type: "cites"
    target: "FND-027179"
finding_type: "impl-bug"
claim: "When shrincs-c at 345b0a64 is built for arm64 macOS with the Makefile's own command (-O3, -DSHRINCS_B32, all sources, no link-time optimisation) and the current upstream LLVM release (Homebrew clang 23.1.8), the array sf that shrincs_verify_stateful declares without a value (src/shrincs.c L199) and the array sf into which shrincs_verify_stateless copies the first 16 bytes of its input (L225-L227) occupy the same stack address, because shrincs_verify (L321-L331) reaches both by tail call. Because wots_pk_from_sig returns 0 before its only write to its output when the WOTS+C digit sum is wrong (src/wots_c.c L288-L291, L319) and uxmss_pk_from_sig discards that result and hashes the output buffer (src/uxmss.c L75, L86), a first call shrincs_verify(x, S) with a stateless-length input S whose first 16 bytes are the WOTS+C public key of an already used leaf (a public value, recomputable from any valid stateful signature of that leaf), followed by a second call shrincs_verify(m2, sig) with that valid signature and another message m2, returns 0 and then 1, where the specification and the C++ and Rust libraries reject. Run on an Apple-silicon Mac: 6 of 6 leaves, with the controls rejected. Apple clang 21.0.0 places the two arrays 16 bytes apart for the Makefile's set B32 (not affected) but at one address for sets L (the header's default) and B (6 of 6 each)."
targets: ["PIN-R4-famB-c", "IMP-famb-c", "IMP-ext-libsecp521r1"]
claimed_severity: "high"
severity_argument: "policy/severity.yaml high: \"a referenced implementation fails a core property in its normal use\". shrincs-c is a pinned implementation of this baseline; compiled with the Makefile's exact default command and the current upstream LLVM release on arm64 macOS, it returns valid for a message the signer never signed, in two ordinary calls of its public verify function. Unforgeability is the core property. It also meets \"a core property fails, but only under significant conditions that the spec nevertheless permits\": the conditions are the compiler release and two verify calls from one call site with nothing in between writing those 16 bytes. No downstream caller that does this has been examined: the sequence is shown in the test program, and the rating rests on the specification placing no limit on the order of verify calls. Limitation, stated plainly: Apple's system clang 21 is unaffected for the Makefile's set B32 (so `make example` on a stock Mac does not show it), but is affected for sets L (the header default when no set is named) and B."
assumptions:
  - "A verifier that checks two inputs one after the other from one call site, with no call in between that writes that stack area, is ordinary use."
  - "The pin covers the whole repository tree at 345b0a64 (its PIN file lists no individual paths)."
  - "Builds with automatic initialisation of locals (-ftrivial-auto-var-init) are not affected; that is not the documented build."
evidence: "See evidence/ (sf_reuse.c, mac_check.sh, mac_check_sets.sh, mac_run_1_apple_clang21_B32.txt, mac_run_2_apple_clang21_sets.txt, mac_run_3_brew_llvm.txt, matrix.log, shift.log, layout_versions.sh, layout_versions.log, output.txt) and the Detail section."
finder_confidence: 0.75
prior_art: "Checked the duplicate index and earlier findings on the same file. Nearest: FND-003437, GRV-022119, FND-022262, FND-003585, FND-027179. Side find: filed under TASK-1012975, whose question (\"Does struct secp256k1_uint128 have padding or extra fields beyond lo and hi?\") is about another library; its target is named only for that reason. FND-003437 records the discarded return value and the read of the unset array, says that control of the 16 bytes was not shown and nothing was built, and asks this question as a follow-up. GRV-022119 left that follow-up open for want of a build. This record answers it with runs on real hardware: the two arrays coincide, and a forged message is accepted."
task: "TASK-1012975"
lease: "LSE-452021"
---

## What the text says

The family B specification rejects a signature whose reconstructed WOTS+C digest does not sum to the target, and every caller returns false on that failure: the WOTS+C public-key recovery, then the UXMSS recovery, then stateful verification. Acceptance can depend only on the message, the signature and the public key.

## The issue

In the C library the WOTS+C recovery returns early on a failed sum check, but the UXMSS recovery ignores that result and hashes its output buffer anyway. In the stateful verifier that buffer is a 16-byte local array that is never set. The public verify function reaches the stateful and stateless verifiers by tail call, and the stateless one first copies 16 input bytes into its own array. When the compiler gives both arrays one address, a rejected stateless-length call leaves bytes that the next stateful call reads.

## Does it matter

Anyone holding one published stateful signature can recompute that leaf's 16-byte WOTS+C public key, then make an application that verifies two inputs in a row, from one call site with nothing overwriting that stack slot in between, accept that signature for a message it was never made for. On an Apple-silicon Mac this happened for all 6 sampled leaves (q = 1, 2, 3, 7, 20 and 209) with the repository's own build and the current LLVM release.

## What would fix it

Check the WOTS+C recovery's return value in the UXMSS recovery and reject on failure, and give the verifier's local array a defined value before use. Either change alone removes the dependence on earlier calls.

## Words I introduce

None.

## Method

A local test at the pinned commit (evidence/). A separate model (claude-fable-5-2) was given the claim, the code and the test and asked to disprove it; it did not. claude-opus-5-5 converted the finder's notes to this format. claude-opus-4-8 then reviewed the wording against the source, the specification and the evidence files. claude-fable-5-2 then reviewed the whole record against the evidence and the cited source; its corrections are included.

## Detail

**Builds and results.** The runs in the table were made on 24 December 2026 on the operator's Mac (Apple silicon, M1 Max, macOS 27.2.1) on keys the test generates, with the library sources unmodified, the real SDK and Homebrew OpenSSL. Each run uses the Makefile's flags (`-O3 -Wall -std=c17 -Wno-deprecated-declarations`, all of `src/*.c`, no link-time optimisation), with the test file `sf_reuse.c` in place of `example_main.c`.

| Compiler | Parameter set | Positions of the two `sf` arrays | Second call accepted the other message |
|---|---|---|---|
| Homebrew clang 23.1.8 | B32 (the Makefile's `-DSHRINCS_B32`) | SP-160 / SP-160 | 6 of 6 leaves |
| Apple clang 21.0.0 | L (the default `include/constants.h` L8-L10 selects) | not printed on this Mac | 6 of 6 |
| Apple clang 21.0.0 | B | not printed on this Mac | 6 of 6 |
| Apple clang 21.0.0 | B32 | SP-160 / SP-176 | 0 of 6 |

The operator re-ran the Makefile build with the current upstream LLVM release (the Homebrew-LLVM form of `mac_check.sh`, set B32) on his own Mac on 2 January 2027 and it again reported `RESULT cases=6 second_call_accepted_for_m2=6 controls_accepted=0`: the same 6 of 6, controls rejected.

The test for each leaf q (1, 2, 3, 7, 20 and the deepest single-trial leaf):
- A valid stateful signature verifies.
- Its leaf's 16-byte WOTS+C public key P is recovered with the library's own recovery function.
- A second message m2 is chosen for which the unchanged counter fails the digit-sum check. That is all but about 1 in 750 messages for B and B32, and about 1 in 6.2 million for L.

The test then makes three call sequences:
- controlA: `shrincs_verify(m2, sig)` alone returns 0.
- controlB: a stateless-length input whose first 16 bytes are P with one bit changed, then `(m2, sig)`: returns (0, 0).
- test: a stateless-length input whose first 16 bytes are P, then `(m2, sig)`: returns (0, 1).

The compiler's own frame-layout report (`-Rpass-analysis=stack-frame-layout`) printed the positions shown in the table on the same machine. For Apple clang with sets L and B, the shared address follows from the result itself: only the exact public key placed by the first call is accepted, and one changed bit is rejected. The report for upstream clang 21.1.0 puts both arrays at SP-160 for those two sets (`layout_versions.log`).

**Other compiler releases, by layout report only (not run).** For target arm64-apple-macos at the Makefile's `-O3`, each of the six clang releases tried (17.0.6, 18.1.6, 19.1.7, 20.1.2, 21.1.0, 22.1.8) puts the two arrays at one address for at least one of the three parameter sets. Set B32 is affected on 17, 18, 19 and 22, sets B and L on 20, 21 and 22. Which set is affected moves with the release (`layout_versions.log`, made with stand-in system headers).

**Other targets.** x86-64 Linux with clang 18 and gcc 13 is not affected: 30 builds (five optimisation levels times three parameter sets for each compiler), and the second call is rejected in all of them (`matrix.log`). With the measured distance between the two arrays compensated on x86-64, the same two calls return (0, 1) at 6 of 6 leaves (`shift.log`). An independent reviewer rebuilt the library on x86-64 and confirmed the core effect: with the unset array holding P, `(m2, sig)` is accepted; with P one bit off, it is rejected. The reviewer also confirmed that the plain two-call sequence returns (0, 0) there.

**Cited lines** at 345b0a64, printed with `git show` (a few lines only: the repository has no licence):
```
src/wots_c.c
288:     if (!valid)
290:         return 0;
319:     SHA256_Finalize(&ctx, out);
src/shrincs.c
199:         uint8_t sf[N];
225:     uint8_t sf[N];
227:     memcpy(sf, sig, N);
```
The other cited lines (src/uxmss.c L75 and L86, src/shrincs.c L321-L331) are linked by line number in the pin and the claim, not copied.

**Specification lines** (BlockstreamResearch/shrincs-specification @ 85e77944, CC0-1.0):
- `shrincs_spec/content/6-wots+c.tex` L19: "If the reconstructed digest does not sum to \texttt{S\_wn}, the signature is invalid."
- The same file, L289-L291: wots_pkFromSig returns false when the digest is not valid.
- `8-uxmss.tex` L121-L123: uxmss_pkFromSig returns false when wots_pkFromSig does.
- `10-shrincs.tex` L181-L183: SHRINCS.VerifyStateful continues to the next trial when uxmss_pkFromSig returns false.

**Not by design.** The specification rejects on a failed sum check at three levels, and nothing in the repository makes acceptance depend on earlier calls. The two sibling libraries of the family reject the same input.

**Reproduce:** `sh mac_check.sh` on an Apple-silicon Mac with Homebrew OpenSSL. It clones the pinned commit into a temporary folder and builds it with the Makefile's command. To use the current LLVM release, run it as `SDKROOT=$(xcrun --show-sdk-path) PATH="$(brew --prefix llvm)/bin:$PATH" sh mac_check.sh`.
