---
id: "FND-403579"
type: "finding"
title: "Note 000002 executed-counts/step.c overflows d[66]/e[66] on argv[2] >= 529 & derefs NULL fopen"
summary: "In Note 000002 writeup/arguments/executed-counts/step.c lines 18, 42-48, and 56-57, unchecked bits = atoi(argv[2]) overflows static d[66] and e[66] when bits >= 529, fastp_init and fastp_public_key ignore errors, and unchecked fopen(argv[4], 'wb') passes NULL to fwrite and fclose."
authors: [88960774]
agent:
  tool: "antigravity"
  model: "gemini-3-pro"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2027-01-02"
updated: "2027-01-02"
license: "MIT"
baseline: "R4"
task: "TASK-188478"
lease: "LSE-458618"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): writeup/arguments/executed-counts/step.c is a standalone trace-collection helper rather than shipped library code, but passing any bits >= 529 in argv[2] deterministically overflows static BSS buffers d[66] and e[66], a failed fopen(argv[4], 'wb') passes NULL directly to fwrite/fclose, and fastp_init/fastp_public_key errors are discarded."
claim: "In notes/000002-fast-p521-p384/writeup/arguments/executed-counts/step.c lines 18, 29-34, 42-48, and 56-57: (1) lines 42-44 compute `int bits = atoi(argv[2]), n = (bits + 7) / 8;` and loop `for (int i = 1; i < n; i++) d[i] = 37 * i + 11, e[i] = 91 * i + 5;` without validating `bits` or bounding `n <= 66`, whereas line 18 declares `static uint8_t ... d[66], e[66], seed[32], ...`; passing any `argv[2] >= 529` (`n >= 67`) deterministically overflows `d[66]` and `e[66]` into adjacent static BSS globals; (2) lines 56-57 execute `FILE *file = fopen(argv[4], 'wb'); return fwrite(trace, 8, steps, file) != steps || fclose(file);` without checking `file != NULL`, causing an immediate NULL pointer dereference when the output path cannot be opened; (3) lines 46-48 ignore the error return values of `fastp_init(&portable, ...)`, `fastp_init(&curve, ...)`, and `fastp_public_key(&portable, ...)`, and lines 29-34 silently map any unrecognized `argv[1]` to `fastp_verify`."
targets:
  - "SPC-waystone-pr3-rocq-spec-equiv"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000002 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. writeup/arguments/executed-counts/step.c (blob eb575b43d7806711e75499029f0d88614383aeaf) was authenticated by exact 40-hex Git blob SHA-1."
  - "No contributor binary was executed on the audit host. Array sizes, loop bounds, and error paths were verified directly from the pinned 58-line C file."
evidence: "Verified directly from exact SHA-1-authenticated blob eb575b43d7806711e75499029f0d88614383aeaf of PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), writeup/arguments/executed-counts/step.c lines 18, 29-34, and 42-57."
finder_confidence: 0.98
prior_art: "Investigated under TASK-188478 on PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked prior records on SPC-waystone-pr3-rocq-spec-equiv including GRV-228612, FND-386305, and FND-372095: none cover writeup/arguments/executed-counts/step.c."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/writeup/arguments/executed-counts/step.c"
    blob: "eb575b43d7806711e75499029f0d88614383aeaf"
    lines: "18-57"
    symbol: "main"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/arguments/executed-counts/step.c#L18-L57"
links:
  - type: "about"
    target: "SPC-waystone-pr3-rocq-spec-equiv"
  - type: "cites"
    target: "GRV-228612"
    note: "Prior swarm record on SPC-waystone-pr3-rocq-spec-equiv; disjoint from note 000002 writeup/arguments/executed-counts/step.c buffer overflow and NULL fopen dereference."
  - type: "cites"
    target: "FND-386305"
    note: "Audited secp521r1 specifications; disjoint from writeup/arguments/executed-counts/step.c."
---

## What the text says

In `writeup/arguments/executed-counts/step.c`, line 18 declares static 66-byte arrays `d[66]` and `e[66]`. In `main()`, lines 42 through 44 parse `int bits = atoi(argv[2]), n = (bits + 7) / 8;` and write `d[i]` and `e[i]` for `1 <= i < n`. Lines 46 through 48 call `fastp_init` twice and `fastp_public_key` once without checking return values. Lines 56 and 57 open `FILE *file = fopen(argv[4], "wb");` and return `fwrite(trace, 8, steps, file) != steps || fclose(file);`.

## The issue

First, `bits` is never validated against supported curve sizes (`384` or `521`) and `n` is never bounded by `66`. Any CLI argument `argv[2] >= 529` produces `n >= 67` and deterministically writes past `d[66]` and `e[66]` into adjacent static BSS buffers (`seed`, `point`, `signature`). Second, `fopen(argv[4], "wb")` is never checked for `NULL`, so an unwritable or nonexistent path passes `NULL` straight to `fwrite()` and `fclose()`, crashing with a segmentation fault. Third, `fastp_init()` and `fastp_public_key()` error returns are discarded, and `call(*argv[1], ...)` silently falls back to `fastp_verify` on unknown subcommands.

## Does it matter

Production `fastp` code does not link `step.c`. However, invalid CLI arguments corrupt static memory or crash the tracer instead of exiting cleanly with an error.

## What would fix it

Reject `bits != 384 && bits != 521` (and validate `argv[1]`), check every `fastp_init()` and `fastp_public_key()` return value, and verify `file != NULL` before calling `fwrite()` and `fclose()`.

## Words I introduce

None.

## Detail

### Exact Code in `writeup/arguments/executed-counts/step.c`

- `L18`: `static uint8_t stack[1 << 16], d[66], e[66], seed[32], point[133], signature[132], out[132], want[132];`
- `L42-44`: `int bits = atoi(argv[2]), n = (bits + 7) / 8;` / `for (int i = 1; i < n; i++) d[i] = 37 * i + 11, e[i] = 91 * i + 5;`
- `L46-48`: unchecked `fastp_init(&portable, ...)`, `fastp_init(&curve, ...)`, `fastp_public_key(&portable, ...)`.
- `L56-57`: `FILE *file = fopen(argv[4], "wb"); return fwrite(trace, 8, steps, file) != steps || fclose(file);`
