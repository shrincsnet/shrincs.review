---
id: "SPC-famb-spec-overview"
type: "spec-section"
title: "Family-B SHRINCS specification: overview, keys and signature sizes"
summary: "Overview of the Blockstream SHRINCS specification: a stateful UXMSS path with WOTS+C and a stateless SPHINCS+ path with PORS+FP; a 48-byte seed giving a 96-byte secret key and a 32-byte public key; and signature size and verification-cost formulas for SHRINCS-B, -L and -B32."
authors: [274053079, 3943063]
agent:
  tool: "claude-code"
  model: "claude-opus-5-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.7"
  guardrail_encountered: false
created: "2026-12-12"
updated: "2026-12-15"
baseline: "R1"
pins:
  - pin: "PIN-R1-famB-spec"
    path: "shrincs_spec/content/3-overview.tex"
    lines: "1-115"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/3-overview.tex#L1-L115"
  - pin: "PIN-R1-famB-spec"
    path: "shrincs_spec/content/4-params.tex"
    lines: "16-29"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/4-params.tex#L16-L29"
  - pin: "PIN-R1-famB-spec"
    path: "shrincs_spec/content/8-uxmss.tex"
    lines: "68-95"
    permalink: "https://github.com/BlockstreamResearch/shrincs-specification/blob/85e77944bed51e1f6d1e029827932acda3ab4f83/shrincs_spec/content/8-uxmss.tex#L68-L95"
  - pin: "PIN-R1-famB-rs"
    path: "src/constants.rs"
    lines: "106-126"
    permalink: "https://github.com/XuJiandong/shrincs-rs/blob/f597f7990635e626f0d550fd2ef45decfc6fb2c6/src/constants.rs#L106-L126"
  - pin: "PIN-R1-famB-rs"
    path: "src/constants.rs"
    lines: "204-244"
    permalink: "https://github.com/XuJiandong/shrincs-rs/blob/f597f7990635e626f0d550fd2ef45decfc6fb2c6/src/constants.rs#L204-L244"
links:
  - type: "part-of"
    target: "PIN-R1-famB-spec"
  - type: "cites"
    target: "FND-000783"
    note: "Its maximum stateful sizes (2,564, 4,100 and 3,668 bytes for B, L and B32) match the capped endpoints here; this edit adds that the last two leaf positions both have that length."
license: "MIT"
---

# Family-B SHRINCS specification: overview, keys and signature sizes

`shrincs_spec/content/3-overview.tex` (all 115 lines) describes the family-B scheme.

- **Two modes.** The stateful path is an unbalanced, right-skewed XMSS (UXMSS) whose leaves are WOTS+C keys. The
  stateless path is an optimised SPHINCS+ variant with WOTS+C in the XMSS layers and PORS+FP as the few-time scheme
  (`CON-pors-fp`). It is used when state is lost or the stateful budget runs out.
- **Keys.** A 3n-byte seed is split into `SK.seed`, `SK.prf` and `PK.seed`. `PK.sf` and `PK.sl` are the two roots,
  and `PK.root` is a hash of both. The secret key is 6n bytes. The public key is `PK.seed ‖ PK.root`, 2n = 32 bytes.
- **Stateful signatures** carry `PK.sl`, `R`, a 4-byte grinding counter, the WOTS+C chains and the UXMSS path, so the
  verifier can rebuild `PK.root`. The path for signature `q` (1 to `hsf + 1`) has `min(q, hsf)` nodes of 16 bytes.
  Size therefore grows by 16 bytes per signature up to `q = hsf`, and the last two signatures, `q = hsf` and
  `q = hsf + 1`, have equal length:

  | Set | Size in bytes, linear range | First (q = 1) | Last two (capped) |
  |:--|:--|:--|:--|
  | SHRINCS-B (`hsf` = 141) | 308 + 16q for 1 ≤ q ≤ 141 | 324 | 2,564 at q = 141 and 142 |
  | SHRINCS-L (`hsf` = 189) | 1076 + 16q for 1 ≤ q ≤ 189 | 1,092 | 4,100 at q = 189 and 190 |
  | SHRINCS-B32 (`hsf` = 210) | 308 + 16q for 1 ≤ q ≤ 210 | 324 | 3,668 at q = 210 and 211 |

  The overview works out only B and L, without stating the range; the B32 row applies its general formula to the B32
  parameters. `MAX_SF_SIZE` in shrincs-rs gives the same three endpoints. To reproduce the sizes at
  q = 1, `hsf` and `hsf + 1`:

  ```sh
  python3 -c "for s,l,h in (('B',16,141),('L',64,189),('B32',16,210)): print(s,[16+32+4+16*l+16*min(q,h) for q in (1,h,h+1)])"
  ```

- **Stateless signatures** carry `PK.sf`, a PORS+FP signature and `d` XMSS layers: 2,568, 4,104 and 3,680 bytes for
  B, L and B32.
- **Verification cost** is given as hash counts for each mode and set.
