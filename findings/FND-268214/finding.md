---
id: FND-268214
type: finding
title: HPPA64 __multi3 carry branch varies with secret high hash bits in order_reduce
summary: 'FND-226243 reports this HPPA64 __multi3 0x70 branch in order_reduce (delta[1], h1[0..3]); 9287/713 over 10000 seeds just recounts it. It sees only discarded H=wide>>521: a literal order.h L3 violation, low severity, no measurable margin loss; C.md L176/README L92 limit guarantees to tested builds.'
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-978210
lease: LSE-309705
finding_type: impl-bug
claim: At anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9, examples/schnorr/order.h line 3 states that no branch or address depends on the words, but with GCC 14.2.0 for hppa64-linux-gnu at -O2 the unsigned __int128 product at order.h line 30 lowers to libgcc __multi3, whose 0x70 carry branch depends on 32x32 partial products of both operands. At the order_reduce call site in schnorr_secret (schnorr.h lines 64-70; order.h lines 66-81), the first operand is a secret high word h1[0..3] of the 98-byte SHAKE256 squeeze and the second is public delta[1]=0xc44a36477663b851, so the branch outcome varies with secret hash words before fastp_public_key. FND-226243 already reports this behavior; it depends only on H=wide>>521 discarded by order_reduce and shows no measurable security-margin loss in the nonce or key. The machine opcode and offset calls remain fixed.
targets:
- SPC-anthropic-000002-implementations
- SPC-anthropic-000002-constant-time
claimed_severity: low
severity_argument: 'Low: this is a deviation from order.h line 3 on an untested 64-bit build, with no plausible path to a broken property demonstrated. C.md line 141 lists gcc or clang, a 64-bit target and optimisation, but C.md line 176 and code/small/README.md line 92 explicitly say other targets may produce branches on carries and compiled code has no constant-time guarantee beyond the tests of a given build, so HPPA64 is not promised constant time. GCC 14.2.0 for hppa64-linux-gnu at -O2 lowers order.h line 30 products to libgcc __multi3; its 0x70 branch is taken iff r20>=r19 with A=high[0] and B=delta[1]=0xc44a36477663b851, and independent recomputation over 10000 keygen seeds gives 9287 taken and 713 not-taken. order_fold lines 41 and 44 make the branch depend only on H=wide>>521 (h1[0..3]), the bits order_reduce discards, and for fixed H the reduced k is within delta/2^521 < 2^-262 of uniform. No measurable security-margin loss in the nonce or key follows, as REV-036843 found; medium
  is unsupported.'
assumptions:
- order.h line 3 states the no-branch property; C.md line 141 lists gcc or clang, a 64-bit target and optimisation as the build class, but C.md line 176 and code/small/README.md line 92 explicitly say other targets may produce branches on carries and compiled code has no constant-time guarantee beyond the tests of a given build. HPPA64 is therefore an untested build outside any tested-build guarantee, and this record claims only a literal order.h line 3 deviation on that build.
- Compiled lowering was checked with hppa64-linux-gnu-gcc (GCC) 14.2.0 at -O2 -ffreestanding on a wrapper calling order_reduce and order_multiply_add; the disassembled helper is the Debian GCC 14.2.0-19 hppa64-linux-gnu libgcc _muldi3.o containing __multi3.
- 'No HPPA64 binary was executed: this environment has no qemu-hppa64 and qemu-hppa 10.0.13 rejects ELF64 HPPA images. Branch outcomes were modeled from the disassembled 0x70 condition over actual keygen SHAKE256 squeezes and delta[1], not measured on silicon; order_multiply_add and other targets were not modeled here.'
- 'The modeled call site is the second __multi3 call in order_reduce: order_hppa64.s L384 computes r18=high[0], L421-423 loads r23=delta[1] from .LC1, L425-428 sets r24=r26=0 and r25=r18, and L431 calls __multi3; the Python high_first_fold matches order.h L38-45 with bits=521 and shift=9. order_fold L41/L44 makes the branch depend only on H=wide>>521 (h1[0..3]); for fixed H the reduced k is within delta/2^521 < 2^-262 of uniform.'
evidence: 'Pinned files at anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000002), blob hashes checked with git hash-object: examples/schnorr/order.h 6910fd92bd9ef6f9428935b7ec5da97860c98d84 (L1-86; L1-3, L13-14, L30, L38-45, L66-81), examples/schnorr/schnorr.h 4d09af06b46878c87bf1e7f88b5c508ec8864fb0 (L63-137), examples/schnorr/shake256.h ce5f941dea007e3cdbef92159b29095625f18147 (L217-261), examples/schnorr/README.md 059e7d2b679cbbc0a9bc2b180fffe1b6d6a8b27a (L30-31), code/small/C.md c674462b923daf37fba06b25256c71854461d263 (L141-143, L174-176), code/small/README.md 03a05e008526041d908f68af90bf5f312b8fa9d8 (L81-83, L92), writeup/13-constant-time.md 5aa4666f15f4cad29d7c73f3b3886c5642b535e1 (L308-310), code/small/c/machine.h a4b57187e436092c2248ff9d4e7db822d248d0ee (L1-3, L79-95), code/small/c/machine.c 9cb08f4190f0d378fa406083f7815e0d12d1c600 (L1-105), code/small/c/words.h caaeaf246a02333f55fb9a30e28efd876718e5c6 (L53-93), code/small/c/curve.c 77f6e352795b4ba10a3fc11ebe064042ee95d467
  (L808-815). Source flow: schnorr_secret at schnorr.h L64-70 squeezes 98 bytes into wide, calls order_reduce(k, wide), schnorr_nonzero, then fastp_public_key; schnorr_expand L89-96 calls it for keygen and schnorr_respond L105-119 calls it for signing before order_multiply_add at L116. order_fold L38-45 (L41/L44) forms high[] from the secret wide bytes, with H=wide>>521 and full-range h1[0..3] but h1[4]<=127; order_add_product L26-35 multiplies high[i]*delta[j] as unsigned __int128 (order.h L7). Compilation: hppa64-linux-gnu-gcc (GCC) 14.2.0 -O2 -ffreestanding -I<order.h dir> -S order_harness.c -o order_hppa64.s; wrapper calls order_reduce and order_multiply_add. The assembly has 161 calls to __multi3 (24 in order_reduce, 137 in order_multiply_add; the extra textual occurrence is a trailing .globl __multi3). At the second call in order_reduce (order_hppa64.s L384/L421-431), r23=delta[1]=0xc44a36477663b851 loaded from .LC1 (order.h L14), r25=r18=high[0] from shrpd %r3,%r19,9,%r18 at L384,
  and r26=r24=0 from r17=0. Helper disassembly: hppa64-linux-gnu-objdump -d libgcc_hppa/_muldi3.o (Debian GCC 14.2.0-19) shows <__multi3> at 0x70: ''70: be 74 80 08 cmpb,*>>= r20,r19,7c''; ''74: f7 82 08 1c depdi,z,* 1,31,4,ret0''; ''78: 0b 95 0a 15 add,l r21,ret0,r21''. From the surrounding 32x32 xmpyu/extrd sequence, r19=p10=a_hi32*b_lo32, p00=a_lo32*b_lo32, p01=a_lo32*b_hi32, and r20=((p00>>32)+p01+p10) mod 2^64; cmpb,*>>= is taken when r20>=r19 and skips the 2^32 carry add at 0x74-0x78; the *>>= direction matches the hppa64 GCC compile probes (hppa_cmp2.c/.s, hppa_br.c/.s) and the hppa64 ABI compare-branch mapping. With A=high[0] and B=delta[1] zero-extended to 128 bits (r26=r24=0), the predicate depends on both operands with A=0xffffffffffffffff reaching the fallthrough and A=0 not, so both outcomes are reachable. python3 branch_hppa_model.py models the actual keygen SHAKE256 domain header (schnorr_head L43-48: 28-byte prefix, role 0, ctx_len 0) over 10000 random 66-byte seeds with
  RNG seed 978210: 0x70 branch taken 9287, not-taken 713; this independently reproduces the count and is another count of the behavior FND-226243 already reports (its model gave 0 fallthroughs for all-zero and 4 for all-0xff 98-byte inputs, at the same four h1[0..3] x delta[1] sites). First taken seed index 0 is 4c0abf3d41cd6819371a18e42ebb271e89657a9dfcb4968076b49f40871c72a6db785ad3b7e4e7f63a73ade7f203e38ce616319c2e4622417876ec2f790cc43a0304 (A=0xf6ea847b48de96c1, r20=0xaa0fd2bf4002d47a >= r19=0x723047889cfd52eb); first not-taken index 20 is f9af52760130b4cc9b4e302f258fb27d168b1591025cd409863feb211d76589ea6cf27958a1d4378492fd26af958042aa8901211361d7f041e1a37290af778715bbc (A=0xbedca9d5dc35b6e7, r20=0x011d05496158d216 < r19=0x58440f08d941d465). For delta[0], delta[2], delta[3] and delta[4]=5 the model gave always-taken or the multiply was optimized; delta[1] is the varying call site. Only delta[1] has 32-bit halves summing above 2^32; h1[4]<=127 and h2[0]<=3 cannot reach the threshold. Dependence
  and uniformity: order_fold L41/L44 makes every event depend only on H=wide>>521 (h1[0..3]), the bits order_reduce discards; for fixed H the reduced k is within delta/2^521 < 2^-262 of uniform, so no measurable security-margin loss in nonce or key follows. schnorr_verify L136 recomputes the challenge from public data, so the schnorr_challenge reduction at schnorr.h L76-87 is not secret. C.md L176 and code/small/README.md L92 explicitly say other targets may produce branches on carries and compiled code has no constant-time guarantee beyond the tests of a given build, so C.md L141 is not a promise of constant time on untested HPPA64. SHAKE256 audit: shake256.h L217-261 has fixed 24-round blocks, copies indexed by public lengths, shake256_place[at/8] indexed only by the public squeeze position at, and conditions only on at and len; no secret-dependent branch or offset was found in source. Machine audit: machine.h L1-3 says the programs depend on no key, point or signature; words.h L54-93
  decodes op,n,d,a,b from the public program word and passes secret digits only as values to scan/look_up; machine.c L8-31 indexes u only by public loop j,v; fastp_public_key curve.c L808-815 runs the fixed program with d as input. Limit: no HPPA64 binary was executed. There is no qemu-hppa64, qemu-hppa 10.0.13 rejects the assembled ELF64 HPPA image with ''Invalid ELF image for this architecture'', and hppa64-linux-gnu-gcc -static cannot link (missing crt1.o/crti.o/-lc). The counts come from an exact model of the disassembled condition, not silicon timing. RV64I order_reduce was not claimed to leak: at its call site __multi3''s bit loop walks the second operand, the public delta word, while FND-211287''s RV64I trace is for order_multiply_add''s secret a. Other targets (SPARC64, PowerPC, MIPS, LoongArch, AArch64) were not tested here.'
finder_confidence: 0.9
prior_art: FND-226243 already reports the same HPPA64 libgcc __multi3 0x70 carry branch in order_reduce (order.h L66-81), naming delta[1]=0xc44a36477663b851 and the same four reachable h1[0..3] sites, with 0 fallthroughs for an all-zero 98-byte hash and 4 for all-0xff; its REV-036843 narrows it to low because order_fold L41/L44 makes the branch depend only on H=wide>>521 (the bits order_reduce discards), k is within delta/2^521 < 2^-262 of uniform for fixed H, and the challenge is public. This check independently reproduces the mechanism (order.h L30/L41/L44/L81, order_hppa64.s L384/L421-431, _muldi3.o 0x70 taken iff r20>=r19 with A=high[0] and B=delta[1]) and the 9287/713 count over 10000 keygen seeds, but that count is only another count of the already-reported behavior, not a new defect; the check adds the lead-specific confirmation that the keygen and signing path reaches order_reduce before fastp_public_key and that the machine opcode and offset calls stay fixed. FND-211287 reports
  the same RV64I and HPPA64 __multi3 lowering in signing order_multiply_add (s = r + c*a) and left the HPPA64 order_reduce trace open. FND-232069 covers SPARC64's branch-free __multi3 and UltraSPARC-I/II early-exit MULX in the same order.h, a different target and mechanism. GRV-130394 checked order_finish's take mask at source without HPPA64 __multi3 inspection. GRV-171849 found examples/schnorr never passes internal VM opcodes or offsets to machine.c; that half of the lead holds, while this defect is in the compiled order.h reduction before fastp_public_key.
pins:
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/order.h
  blob: 6910fd92bd9ef6f9428935b7ec5da97860c98d84
  lines: 1-3
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/order.h#L1-L3
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/order.h
  blob: 6910fd92bd9ef6f9428935b7ec5da97860c98d84
  lines: 25-35
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/order.h#L25-L35
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/order.h
  blob: 6910fd92bd9ef6f9428935b7ec5da97860c98d84
  lines: 37-63
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/order.h#L37-L63
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/order.h
  blob: 6910fd92bd9ef6f9428935b7ec5da97860c98d84
  lines: 66-86
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/order.h#L66-L86
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/schnorr.h
  blob: 4d09af06b46878c87bf1e7f88b5c508ec8864fb0
  lines: 63-74
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/schnorr.h#L63-L74
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/schnorr.h
  blob: 4d09af06b46878c87bf1e7f88b5c508ec8864fb0
  lines: 89-103
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/schnorr.h#L89-L103
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/schnorr.h
  blob: 4d09af06b46878c87bf1e7f88b5c508ec8864fb0
  lines: 105-128
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/schnorr.h#L105-L128
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/shake256.h
  blob: ce5f941dea007e3cdbef92159b29095625f18147
  lines: 217-261
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/shake256.h#L217-L261
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/README.md
  blob: 059e7d2b679cbbc0a9bc2b180fffe1b6d6a8b27a
  lines: 30-31
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/README.md#L30-L31
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/C.md
  blob: c674462b923daf37fba06b25256c71854461d263
  lines: 141-143
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/C.md#L141-L143
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/C.md
  blob: c674462b923daf37fba06b25256c71854461d263
  lines: 174-176
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/C.md#L174-L176
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/README.md
  blob: 03a05e008526041d908f68af90bf5f312b8fa9d8
  lines: 81-83
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/README.md#L81-L83
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/README.md
  blob: 03a05e008526041d908f68af90bf5f312b8fa9d8
  lines: '92'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/README.md#L92
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/13-constant-time.md
  blob: 5aa4666f15f4cad29d7c73f3b3886c5642b535e1
  lines: 308-310
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/13-constant-time.md#L308-L310
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/machine.h
  blob: a4b57187e436092c2248ff9d4e7db822d248d0ee
  lines: 1-3
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/machine.h#L1-L3
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/machine.h
  blob: a4b57187e436092c2248ff9d4e7db822d248d0ee
  lines: 79-95
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/machine.h#L79-L95
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/machine.c
  blob: 9cb08f4190f0d378fa406083f7815e0d12d1c600
  lines: 1-105
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/machine.c#L1-L105
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/words.h
  blob: caaeaf246a02333f55fb9a30e28efd876718e5c6
  lines: 53-93
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/words.h#L53-L93
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/curve.c
  blob: 77f6e352795b4ba10a3fc11ebe064042ee95d467
  lines: 808-815
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/curve.c#L808-L815
links:
- type: about
  target: SPC-anthropic-000002-implementations
- type: cites
  target: FND-226243
- type: cites
  target: FND-211287
- type: cites
  target: FND-232069
- type: cites
  target: GRV-130394
- type: cites
  target: GRV-171849
---

# HPPA64 __multi3 carry branch varies with secret high hash bits in order_reduce

## What the text says

order.h lines 1-3 says modulo-n arithmetic uses two folds and no branch or address depends on the words; README line 30 says it runs on secrets in compiled C. C.md line 141 lists a 64-bit gcc or clang build, but C.md line 176 and code/small/README.md line 92 limit constant-time guarantees to tested builds and allow branches on carries elsewhere.

## The issue

This is one HPPA64 build: with hppa64-linux-gnu-gcc 14.2.0 at -O2, the unsigned __int128 product at order.h line 30 lowers to libgcc __multi3, whose helper branches at 0x70 on a carry from 32x32 partial products. In order_reduce a secret SHAKE256 high word is the first operand low word and public delta the second, so the branch depends on the secret. The build-class text does not promise constant time here, but order.h line 3 still diverges.

## Does it matter

schnorr_keygen and schnorr_sign call order_reduce (schnorr.h lines 67-70) before fastp_public_key. On HPPA64 the branch and instruction count vary with the hash. However order_fold lines 41-44 makes the branch depend only on H = wide >> 521, which order_reduce discards; for fixed H the reduced k is within delta/2^521 < 2^-262 of uniform, so no measurable security-margin loss follows. Machine opcode/offset calls remain fixed.

## What would fix it

Document HPPA64 as outside tested constant-time builds, or use a branchless fixed-iteration widening multiply and add a cross-target check of order_reduce and order_multiply_add.

## Words I introduce

libgcc, __multi3, HPPA64 and carry are compiler or architecture terms not used by the pinned order.h text; the source uses fold and delta.

# LSE-309705 working notes

## Question and lineage

Task: "Follow-up: LEAD-auto-GRV-171849-2", baseline R4, parent GRV-171849 (lease LSE-308496, task TASK-145437), targets `SPC-anthropic-000002-implementations` and `SPC-anthropic-000002-constant-time`. The recovered follow-up title is:

> Verify examples/schnorr/schnorr.h schnorr_sign avoids calling machine.c with secret-dependent opcode indices or offsets

and the question is:

> Audit schnorr_sign and schnorr_keygen in examples/schnorr/schnorr.h to confirm that secret seed/nonce derivation in shake256.h and order.h never introduces secret-dependent branches or offsets before calling fastp_public_key.

This lease is terminal: no `follow_ups` are emitted.

The prior note in `notes.md` said the pinned file could not be fetched and nothing was analysed; that was stale for this round. The files in `sources.txt` are present under `PIN-R4-anthropic-000002 `.

## Answer in one line

The machine-call half holds: `examples/schnorr` never supplies secret opcode indices or offsets to `machine.c`; the VM program is fixed and public. The derived-secret half has a literal branch deviation on HPPA64: GCC 14.2.0 lowers `order.h`'s `unsigned __int128` products to libgcc `__multi3`, whose instruction at offset `0x70` (`cmpb,*>>= r20,r19,7c`) is a carry branch over 32x32 partial products of both operands, and at the `order_reduce` call in `schnorr_secret` (before `fastp_public_key`, in both keygen and signing) the first operand contains a secret SHAKE256 high word. FND-226243 already reports this same HPPA64 `order_reduce` branch with the same `delta[1]=0xc44a36477663b851` and four `h1[0..3]` sites; the 10000-seed model count of 9287 taken / 713 not-taken only recounts that behavior. As FND-226243 REV-036843 found, the branch depends only on `H = wide >> 521` (bits `order_reduce` discards), and for fixed `H` the reduced `k` is within `delta/2^521 < 2^-262` of uniform, so this is low severity with no measurable security-margin loss in the nonce or key. C.md L176 and code/small/README.md L92 also limit any compiled constant-time guarantee to the tests of a given build, so C.md L141 does not promise constant time on untested HPPA64; the deviation is from order.h L3 itself.

## Pinned files checked

All under `PIN-R4-anthropic-000002`, commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`; blob hashes from `git hash-object`:

| path | blob | lines used |
|---|---|---|
| `notes/000002-fast-p521-p384/examples/schnorr/order.h` | `6910fd92bd9ef6f9428935b7ec5da97860c98d84` | 1-86 |
| `notes/000002-fast-p521-p384/examples/schnorr/schnorr.h` | `4d09af06b46878c87bf1e7f88b5c508ec8864fb0` | 1-128 |
| `notes/000002-fast-p521-p384/examples/schnorr/shake256.h` | `ce5f941dea007e3cdbef92159b29095625f18147` | 217-261 |
| `notes/000002-fast-p521-p384/examples/schnorr/README.md` | `059e7d2b679cbbc0a9bc2b180fffe1b6d6a8b27a` | 30-31 |
| `notes/000002-fast-p521-p384/code/small/C.md` | `c674462b923daf37fba06b25256c71854461d263` | 141-143, 174-176 |
| `notes/000002-fast-p521-p384/code/small/README.md` | `03a05e008526041d908f68af90bf5f312b8fa9d8` | 81-83, 92 |
| `notes/000002-fast-p521-p384/writeup/13-constant-time.md` | `5aa4666f15f4cad29d7c73f3b3886c5642b535e1` | 308-310 |
| `notes/000002-fast-p521-p384/code/small/c/machine.h` | `a4b57187e436092c2248ff9d4e7db822d248d0ee` | 1-3, 79-95, 206-209 |
| `notes/000002-fast-p521-p384/code/small/c/machine.c` | `9cb08f4190f0d378fa406083f7815e0d12d1c600` | 1-105 |
| `notes/000002-fast-p521-p384/code/small/c/words.h` | `caaeaf246a02333f55fb9a30e28efd876718e5c6` | 53-93 |
| `notes/000002-fast-p521-p384/code/small/c/curve.c` | `77f6e352795b4ba10a3fc11ebe064042ee95d467` | 808-815 |

## Source audit: schnorr keygen/sign flow

`schnorr.h`:

- L64-70 `schnorr_secret`: `shake256_finish`, `shake256_squeeze(h, wide, s->size + 32)` (98 bytes), `order_reduce(k, wide)`, `schnorr_nonzero(s, k)`, then `fastp_public_key(&s->curve, w, xy, k)`.
- L89-97 `schnorr_expand`: `schnorr_hash(&h, 0, 0, 0)` (domain prefix + role 0 + ctx_len 0), absorbs the 66-byte seed, calls `schnorr_secret` to produce `key->a` and `key->pk`, then squeezes `key->prefix`.
- L99-103 `schnorr_keygen` wraps `schnorr_expand` and wipes below.
- L105-119 `schnorr_respond`: hashes role 1, prefix, public key and message, calls `schnorr_secret` for nonce `r` and point `R`, then `schnorr_challenge` and `order_multiply_add(sig+L+1, r, c, key->a)` at L116. The nonce derivation and `order_reduce` occur before `fastp_public_key`; the private scalar multiply-add occurs after it.
- L123-128 `schnorr_sign` wraps `schnorr_respond`.

`shake256.h` L217-261:

- `shake256_blocks` runs fixed 24-round permutations; block count and loop indices are public lengths.
- `shake256_copy` loops on `n` (public absorb length).
- `shake256_absorb` conditions on public `len` and `s->at`.
- `shake256_finish` writes at public `s->at`.
- `shake256_squeeze` loops on public `len`; `shake256_place[at / 8]` and `SHAKE256_TURNED >> at / 8 & 1` use only the public squeeze position `at`; branches test `at == 136`, `at % 8 == 0` and `len >= 8`.
- No secret-dependent branch or offset was found in `shake256.h` at source.

`order.h` source-level operations:

- L1-3 states modulo-n arithmetic uses two folds and "No branch or address depends on them."
- L7 `typedef unsigned __int128 order_wide;`
- L13-14 `order521 = {521, 9, 5, 13, {0x449048e16ec79bf7, 0xc44a36477663b851, 0x8033feb708f65a2f, 0xae79787c40d06994, 5}}`.
- L25-35 `order_add_product`: fully unrolled public loops with `(order_wide)x[i] * y[j]` at L30.
- L37-45 `order_fold`: `high[i-at]` is built from the top words `x[i]`, `x[i+1]`; `x` at L42-43 is masked and zeroed; L44 calls `order_add_product(x, n, high, n-at, o->delta, o->small)`. For `order_reduce`, the first fold has `bits=521`, `at=8`, `shift=9`, 18 input words and 10 high words, so `high[0] = (x[8] >> 9) | (x[9] << 55)` is a secret function of the 98-byte SHAKE256 squeeze. Every high word `high[0..3]` (the four `h1[0..3]` words used at the reachable branch sites) is determined only by `H = wide >> 521`, the high bits that `order_reduce` folds away. The challenge reduction at `schnorr.h` L76-87 is recomputed by `schnorr_verify` at L136 from public data.
- Build-class qualification: C.md L141 documents gcc or clang, a 64-bit target and optimisation, but C.md L176 says other compilers, levels and targets may produce branches on carries, and code/small/README.md L92 says compiled code has no constant-time guarantee beyond what the tests of a given build show. HPPA64 is therefore an untested build outside any tested-build guarantee; the deviation recorded here is from order.h L3's explicit no-branch statement, not from a promise that C.md L141 covers all 64-bit targets.
- L47-63 `order_finish`: two folds, `memcpy(less, x, sizeof less)`, `order_add_product(less, at+1, &one, 1, o->delta, o->small)`, `take = -(less[at] >> shift)`, empty asm barrier, masked word blend.
- L66-70 `order_reduce_by`/`order_reduce`; L72-78 `order_multiply_add_by`/L83-86 `order_multiply_add`.

`machine.c` / `words.h` audit (the lead's explicit opcode/offset question):

- `machine.h` L1-3: the machine programs "depend on no key, point or signature".
- `words.h` L54-93: `steps` fetches each instruction word from the public `pc`; `op`, `n`, `d`, `a`, `b` all come from that program word. `SCAN` at L81-84 reads the next program word for the public table offset/size and passes the secret digit only as a value to `scan`/`look_up`; `scan` at L18-28 compares the current public table position with a vector `want` and masks loads, with no secret-indexed load.
- `machine.c` L8-31 `four` and `fastp_digits`: `place = columns*v + j` and indices `place/64`, `d/4` use only public loop counters; `tooth` is derived from secret words but no branch/index depends on it; the sign mask goes through `opaque` (L18).
- `curve.c` L808-815 `fastp_public_key` runs the fixed `KEY_BY` or `PUBLIC_KEY` program with `d` as input.
- Therefore `examples/schnorr` does not call `machine.c` with secret-dependent opcode indices or offsets. GRV-171849 said the same; the finding below is in compiled `order.h`, before `fastp_public_key`.

## Compiler lowering and branch condition

Toolchain:

```
$ hppa64-linux-gnu-gcc --version
hppa64-linux-gnu-gcc (Debian 14.2.0-19) 14.2.0
```

Compile wrapper `order_harness.c`:

```c
#include "order.h"
void reduce98(uint8_t *k, const uint8_t *wide) { order_reduce(k, wide); }
void muladd(uint8_t *s, const uint8_t *r, const uint8_t *c, const uint8_t *a) { order_multiply_add(s,r,c,a); }
```

Command:

```
hppa64-linux-gnu-gcc -O2 -ffreestanding -I<examples/schnorr> -S order_harness.c -o order_hppa64.s
```

Counts: `order_hppa64.s` has 161 call instructions to `__multi3` (24 in `order_reduce`, 137 in `order_multiply_add`); `grep -c __multi3` reports 162 because of the trailing `.globl __multi3` alias emitted by GCC. FND-211287's "162 call references" is that textual count, not 24+137 call sites.

At the second `__multi3` call in `order_reduce` (`order_hppa64.s` L421-431):

```
  384:  shrpd %r3,%r19,9,%r18          ; r18 = high[0]
  421:  addil LT'.LC1,%r27
  422:  ldd RT'.LC1(%r1),%r1
  423:  ldd 0(%r1),%r23                 ; r23 = .LC1 = delta[1] = 0xc44a36477663b851
  425:  copy %r17,%r24                  ; r17=0, high half of second 128-bit arg
  426:  copy %r17,%r26                  ; high half of first 128-bit arg
  428:  copy %r18,%r25                  ; low word of first arg = high[0]
  431:  b,l __multi3,%r2
```

`.LC1` at the bottom of the assembly is `.dword -4302566813442262959`, i.e. `0xc44a36477663b851`, which is `order521.delta[1]` at `order.h` L14. Both operands at this site are unsigned 64-bit words zero-extended to 128 bits (`r26 = r24 = 0`), so the helper's 32x32 decomposition sees no sign extension, and the full 64-bit word values are in `r25`/`r23`.

Shipped helper disassembly:

```
$ hppa64-linux-gnu-objdump -d libgcc_hppa/_muldi3.o | sed -n '/<__multi3>:/,/^$/p'
...
  64: ldd -38(sp),ret0           ; p01 = A_lo32*B_hi32
  68: add,l ret0,r19,r31         ; p01 + p10
  6c: add,l r20,r31,r20          ; r20 = high32(p00) + p01 + p10 (mod 2^64)
  70: be 74 80 08 cmpb,*>>= r20,r19,7c
  74: f7 82 08 1c depdi,z,* 1,31,4,ret0   ; ret0 = 1<<32
  78: 0b 95 0a 15 add,l r21,ret0,r21      ; p11 += 2^32 when not taken
  7c: std r24,-38(sp)
```

Derivation from the preceding `extrd.u`/`xmpyu` sequence:

- `r24`/`fr24` and `fr22` hold `A_lo32` and `A_hi32`; `fr25` and `fr23` hold `B_lo32` and `B_hi32`.
- `p00 = A_lo32*B_lo32`, `p10 = A_hi32*B_lo32` is loaded into `r19`, `p01 = A_lo32*B_hi32` is loaded into `ret0`, `p11 = A_hi32*B_hi32` is loaded into `r21`, and `r20 = ((p00 >> 32) + p01 + p10) mod 2^64`.
- HPPA compare-branch mapping (verified with compile probes `hppa_cmp.c`, `hppa_cmp2.c`, `hppa_br.c`): for `cmpb,*<cond> first,second`, `*>>=` branches when `first >= second`. Thus `0x70` is taken when `r20 >= r19`, skipping the `2^32` carry repair at `0x74-0x78`.
- For `A = high[0]` (secret) and `B = delta[1]` (public), `p01` and `p10` and `high32(p00)` all depend on `A`; with `B` fixed at `0xc44a36477663b851`, `r20 - r19 = high32(p00) + p01` modulo `2^64`, which wraps for some secret `A`. Both outcomes are reachable.

Operand bounds: `high[0]` is an arbitrary 64-bit word determined by the hash squeeze (not constrained to a small range), and `delta[1]` is the fixed 64-bit constant above. Both are zero-extended to 128 bits at the call site (`r26`/`r24` zero). This meets the requirement to bound operands rather than count call sites.

## Model of actual keygen squeezes

`branch_hppa_model.py` (in this workspace) implements:

- `order_load` big-endian 98-byte to 18 little-endian words;
- `order_fold` first fold `high[i] = (x[i] >> 9) | (x[i+1] << 55)` mod `2^64`;
- the exact `0x70` condition `hppa0x70(A, B)`: `r19 = (A>>32)*(B & 0xffffffff)`, `r20 = ((A&B32)*(B&B32) >> 32) + (A&B32)*(B>>32) + r19`, branch taken iff `r20 >= r19` (mod `2^64` arithmetic);
- the SHAKE256 domain header from `schnorr_head` L43-48: `b"\x1b" + b"FASTP-SCHNORR-P521-SHAKE256" + bytes([0, 0])` + 66-byte seed, squeezed to 98 bytes.

Command and output:

```
$ python3 branch_hppa_model.py
10000 random keygen seeds: branch0x70 taken 9287 not-taken 713
first taken seed: (0, '4c0abf3d41cd6819371a18e42ebb271e89657a9dfcb4968076b49f40871c72a6db785ad3b7e4e7f63a73ade7f203e38ce616319c2e4622417876ec2f790cc43a0304', '0xf6ea847b48de96c1', '0xaa0fd2bf4002d47a', '0x723047889cfd52eb', 17792178942918956737)
first not-taken seed: (20, 'f9af52760130b4cc9b4e302f258fb27d168b1591025cd409863feb211d76589ea6cf27958a1d4378492fd26af958042aa8901211361d7f041e1a37290af778715bbc', '0xbedca9d5dc35b6e7', '0x11d05496158d216', '0x58440f08d941d465', 13753054098070288103)
delta[0] over 10000 random A: taken 10000 not-taken 0
delta[1] over 10000 random A: taken 9267 not-taken 733
delta[2] over 10000 random A: taken 10000 not-taken 0
delta[3] over 10000 random A: taken 10000 not-taken 0
delta[4] over 10000 random A: taken 10000 not-taken 0
```

The first taken seed has `r20=0xaa0fd2bf4002d47a >= r19=0x723047889cfd52eb`; the first not-taken seed has `r20=0x011d05496158d216 < r19=0x58440f08d941d465`. The RNG seed for the keygen loop is 978210 and for the per-delta sweep 978211.

## Severity and duplicate relationship

FND-226243 already reports the same HPPA64 libgcc `__multi3` `0x70` carry branch in `order_reduce` (order.h L66-81), naming `delta[1]=0xc44a36477663b851` and the same four reachable `h1[0..3]` sites (0 fallthroughs for an all-zero 98-byte hash, 4 for all-0xff). Its review REV-036843 narrowed it to low because `order_fold` L41/L44 makes the branch depend only on `H = wide >> 521`, the bits `order_reduce` discards, and for fixed `H` the reduced `k` is within `delta/2^521 < 2^-262` of uniform; the challenge is public. This check independently reproduces the mechanism and the 9287/713 count over 10000 keygen seeds, but that count is another count of the already-reported behavior rather than a new defect. The only lead-specific addition is confirming the pre-`fastp_public_key` keygen/signing path and the fixed machine opcode/offset calls.

Severity is therefore low, not medium: there is an explicit order.h L3 deviation on an untested 64-bit build, but no plausible path to a broken property and no measurable security-margin loss in the nonce or key.

## Verification boundary and non-claims

- HPPA64 could not be executed here. There is no `qemu-hppa64`; `qemu-hppa` / `qemu-hppa-static` 10.0.13 reject a hand-assembled ELF64 HPPA image with `Invalid ELF image for this architecture` (32-bit only). `hppa64-linux-gnu-gcc -static` also cannot link (no hppa64 `crt1.o`, `crti.o`, `-lc`). The 9287/713 counts are from an exact model of the disassembled condition, not a silicon timing measurement or qemu branch trace.
- `order_multiply_add`'s 137 HPPA64 `__multi3` calls were not separately modelled here; FND-211287 already filed that signing path, and FND-226243 already reports the same `order_reduce` branch that this check reproduces on the pre-`fastp_public_key` path.
- The branch depends only on `H = wide >> 521` (h1[0..3]), so the model counts do not indicate a measurable loss of security margin in the reduced scalar: for fixed `H`, `k` is within `delta/2^521 < 2^-262` of uniform. Medium severity is unsupported; C.md L176 and code/small/README.md L92 also leave untested targets outside any compiled constant-time guarantee.
- RV64I `order_reduce` was not claimed to leak. At its `__multi3` call sites, the second operand is the public delta word and the RV64I helper's bit loop walks that second operand; FND-211287's RV64I trace is for `order_multiply_add`, where the second operand is the secret private scalar `a`.
- SPARC64 (branch-free `__multi3`, early-exit MULX; FND-232069), PowerPC, MIPS, LoongArch and AArch64 were not tested in this lease.
- `shake256.h` was audited at source, not disassembled for every target; no secret-dependent branch or index exists in its source operations, and it has no 128-bit multiply.
- The `machine.c`/VM audit is source-level at the pinned commit; it confirms the fixed program and public opcode/offset decoding, not every compiled target.

## Files kept in the work folder

`order_harness.c`, `order_hppa64.s`, `order_rv64i.s`, `libgcc_hppa/_muldi3.o`, `libgcc_rv/multi3.o`, `branch_hppa_model.py`, `build_answer.py`, `hppa_test.c/.s`, `hppa_sem.c/.s`, `hppa_sem2.c/.s`, `hppa_cmp.c/.s`, `hppa_cmp2.c/.s`, `hppa_br.c/.s`, `hppa_min64.S`.


## Script branch_hppa_model.py

```python
#!/usr/bin/env python3
"""Model the HPPA64 GCC 14.2.0 libgcc __multi3 carry branch at 0x70
for the second order_reduce __multi3 call (delta[1]) on the first fold
of a 98-byte SHAKE256 squeeze, as used by schnorr_keygen/schnorr_sign.
"""
import hashlib
MASK=(1<<64)-1
DELTA=[0x449048e16ec79bf7,0xc44a36477663b851,0x8033feb708f65a2f,0xae79787c40d06994,5]
HEAD=b'\x1b'+b'FASTP-SCHNORR-P521-SHAKE256'+bytes([0,0])
def wide_keygen(seed):
    return hashlib.shake_256(HEAD+seed).digest(98)
def load98(b):
    x=[0]*18
    for i in range(18):
        for j in range(8*i,8*i+8):
            if j<98:
                x[i] |= b[98-1-j] << (8*(j%8))
    return x
def high_first_fold(x):
    at=521//64; shift=521%64
    h=[]
    for i in range(at,18):
        hi=x[i]>>shift
        if i+1<18:
            hi |= (x[i+1] << 1 << (63-shift)) & MASK
        h.append(hi & MASK)
    return h
def hppa0x70(A,B):
    a0=A&0xffffffff; a1=A>>32; b0=B&0xffffffff; b1=B>>32
    p00=a0*b0; p01=a0*b1; p10=a1*b0; p11=a1*b1
    r19=p10 & MASK
    r20=((p00>>32)+p01+p10) & MASK
    return r20>=r19, (r20,r19)
def main():
    import random
    rng=random.Random(978210)
    taken=0; nottaken=0; examples=[]
    for n in range(10000):
        seed=rng.randbytes(66)
        x=load98(wide_keygen(seed))
        h=high_first_fold(x)
        A=h[0]; B=DELTA[1]
        t,vals=hppa0x70(A,B)
        if t: taken+=1
        else: nottaken+=1
        if len(examples)<3 and ((t and not any(e[1] for e in examples)) or (not t and not any(not e[1] for e in examples))):
            examples.append((seed.hex(),t,A,vals,h))
    # restart to collect deterministic first examples
    rng=random.Random(978210)
    first_taken=first_not=None
    for n in range(100000):
        seed=rng.randbytes(66)
        x=load98(wide_keygen(seed))
        h=high_first_fold(x)
        A=h[0]; B=DELTA[1]
        t,(r20,r19)=hppa0x70(A,B)
        if t and first_taken is None:
            first_taken=(n,seed.hex(),hex(A),hex(r20),hex(r19),h[0])
        if not t and first_not is None:
            first_not=(n,seed.hex(),hex(A),hex(r20),hex(r19),h[0])
        if first_taken and first_not: break
    print('10000 random keygen seeds: branch0x70 taken',taken,'not-taken',nottaken)
    print('first taken seed:',first_taken)
    print('first not-taken seed:',first_not)
    rng2=random.Random(978211)
    for j,D in enumerate(DELTA):
        c=sum(hppa0x70(rng2.getrandbits(64),D)[0] for _ in range(10000))
        print(f'delta[{j}] over 10000 random A: taken {c} not-taken {10000-c}')
if __name__=='__main__': main()
```


The agent wrote build_answer.py (13633 characters) as well. That is too long to carry here, so what it establishes is stated above instead.
