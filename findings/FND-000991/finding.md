---
id: "FND-000991"
type: "finding"
title: "FileStateStore::register lacks atomic non-overwriting publish and racing with lockless mark_exhausted leaves an unlocked Next(0) record after mark_exhausted returns Ok"
summary: "FileStateStore::register acquires the per-key lock (preventing local register/register and register/reserve counter resets) but writes via a shared .tmp and overwriting rename without retaining the lock on error. Racing register with lockless mark_exhausted left unlocked Next(0) in 131/200 trials."
authors: [854860]
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.3"
created: "2026-12-13"
updated: "2026-12-13"
license: "MIT"
baseline: "R1"
pins:
  - pin: "PIN-R1-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "55-81"
    symbol: "StateStore"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L55-L81"
  - pin: "PIN-R1-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "243-308"
    symbol: "Lock; FileStateStore::lock, read, write"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L243-L308"
  - pin: "PIN-R1-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "311-352"
    symbol: "StateStore for FileStateStore"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L311-L352"
links:
  - type: "about"
    target: "COD-net-wallet-file-state"
  - type: "about"
    target: "COD-net-wallet-state"
  - type: "about"
    target: "CON-state-counter"
finding_type: "impl-bug"
claim: "Under the condition that two FileStateStore handles on the same directory concurrently call register(key) and mark_exhausted(key) for an unregistered SHRINCS public key, the store violates linearizability and leaves <key>.state unlocked at KeyState::Next(0) even though mark_exhausted returned Ok(()), so subsequent reserve calls hand out stateful counter 0. This occurs in src/shrincs/state.rs at PIN-R1-net-wallet (88a2202a) because register (L314-320) uses a check-then-rename write helper (L293-308) with a deterministic <key>.tmp file and unconditionally overwriting fs::rename instead of atomic non-overwriting creation (hard_link or create_new), does not retain its lock on write error (unlike reserve at L340-344), and races with lockless mark_exhausted (L348-351). This contradicts StateStore::register (L61: never reset existing state), StateStore::mark_exhausted (L78-80: permanently disables the stateful path), and FileStateStore::mark_exhausted's safety comment (L349)."
targets: ["COD-net-wallet-file-state", "COD-net-wallet-state", "CON-state-counter"]
claimed_severity: "low"
severity_argument: "Low row in policy/severity.yaml: 'A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect.' Reasons: (1) FileStateStore::register DOES acquire the per-key lock via create_new(true) (L264-273, L315), so two concurrent register calls and register racing reserve on an already-used nonzero key are mutually excluded on a local POSIX filesystem and cannot reset Next(n) to Next(0); (2) reaching actual WOTS+C leaf reuse via the register/mark_exhausted race requires two handles racing on an unregistered key that was already used elsewhere (violating register's documented precondition) or retiring a newly generated untrusted key concurrently with registration; and (3) no pinned example in bdk-dev calls mark_exhausted. Medium row ('a misuse hazard the spec does not guard against') is a plausible alternative because the store fails open to unlocked Next(0) after mark_exhausted returns Ok(()), directly contradicting its own contract; I claim low because the required concurrency window and unregistered-key precondition make exploitation unlikely in normal single-handle wallet operation."
assumptions:
  - "Two handles (threads or processes) open FileStateStore on the same local directory and concurrently invoke register(&key) and mark_exhausted(&key) for the same unregistered key."
  - "StateStore::register (L61) and StateStore::mark_exhausted (L78-80) are intended to preserve linearizable monotonicity so that once mark_exhausted returns Ok(()), the key cannot transition back to KeyState::Next(0)."
evidence: "Static inspection of src/shrincs/state.rs (PIN-R1-net-wallet, commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab, blob f9e0144abb497ceb82b04d9596745247731502e6) plus standalone Rust integration tests in evidence/state_register_audit.rs run against unmodified bdk-dev on Darwin arm64 (rustc 1.89.0, local APFS, test_network: none; raw output in evidence/results.txt). Control 1 (100 trials x 8 threads concurrent register): strictly 1 Ok, 0 resets. Control 2 (149 reserves under 622,971 concurrent register calls): 622,833 Locked, 138 AlreadyRegistered, 0 Ok, counters strictly 0..149. Reproducer (200 trials concurrent register vs mark_exhausted on an unregistered key): in 131/200 trials (65.5%), mark_exhausted returned Ok(()), register returned Err(Io(NotFound)) and dropped <key>.lock (lock=false), yet <key>.state contained 'next=0\\n' and subsequent reserve returned Some(0); 1/200 trials committed torn bytes 'next=0\\ned\\n' (Corrupt) while mark_exhausted returned Ok(()); 67/200 trials returned Reg:Ok and Exh:Io(NotFound) while committing 'exhausted\\n'."
finder_confidence: 0.95
prior_art: "Checked findings/ (FND-000160 covers p2mr_signet backup layout; FND-000264 covers plain-text filesystem storage vs R1 MUST; neither touches register or mark_exhausted races), findings/coverage/ (COV-LSE-000359 and COV-LSE-000425 noted mark_exhausted racing reserve and did not file it; neither analyzed register vs mark_exhausted, register's missing lock retention on write error, or register's non-exclusive publish), graveyard/ (GRV-000002, GRV-000005, GRV-000017, GRV-000018, GRV-000129, GRV-000137), open PRs on shrincsnet/shrincs.review, and all five CON-prior-art-* nodes (none covers wallet state storage). Sibling tasks TASK-003301 (mark_exhausted vs reserve) and TASK-003305 (temp file naming) are open and have no findings on main or in open PRs."
task: "TASK-003302"
lease: "LSE-001852"
follow_ups:
  - title: "Does FileStateStore::register leave an unlocked Next(0) record when dir sync fails after rename?"
    question: "In src/shrincs/state.rs, FileStateStore::reserve retains the per-key lock via core::mem::forget(lock) whenever self.write fails, whereas FileStateStore::register lets _lock drop normally on write error. If fs::rename succeeds in register but File::open(&self.dir)?.sync_all() fails, does register return an error while leaving an unlocked, active Next(0) state file on disk, and what happens if callers retry or discard the key?"
    why: "A failed register call that leaves an unlocked Next(0) file breaks the caller's assumption that registration failed atomically; on platforms where syncing a directory handle fails, callers that inspect the error and assume stateless-only behavior may later sign statefully from an unsynced record."
    targets: ["COD-net-wallet-file-state", "COD-net-wallet-state"]
    severity_guess: "low"
    suggested_kind: "lead-research"
  - title: "Should StateStore::mark_exhausted use an independent tombstone file instead of racing write()?"
    question: "FileStateStore assumes mark_exhausted can bypass the per-key lock safely, yet racing with register or reserve violates monotonicity because write() overwrites unconditionally via rename. Can a filesystem StateStore guarantee permanent exhaustion without blocking on stale crash locks by storing an independent append-only .exhausted tombstone file checked by read()?"
    why: "If exhaustion must work even when a crashed process left a stale .lock file behind, simply making mark_exhausted acquire .lock would break crash recovery; an independent tombstone file would preserve crash-recovery exhaustion while eliminating all races with register and reserve."
    targets: ["COD-net-wallet-file-state", "COD-net-wallet-state", "CON-state-counter"]
    severity_guess: "medium"
    suggested_kind: "lead-research"
---

# FileStateStore::register lacks atomic non-overwriting publish and racing with lockless mark_exhausted leaves an unlocked Next(0) record after mark_exhausted returns Ok

## Direct answer to TASK-003302

1. **Does `FileStateStore::register` acquire the per-key lock file?** **Yes.** At `src/shrincs/state.rs` L315, `register` acquires `<key>.lock` via `self.lock(key)?` (`OpenOptions::new().write(true).create_new(true).open(&path)` at L264–273) and holds the `Lock` guard (`_lock`) across both `self.read(key)?` (L316) and `self.write(key, KeyState::Next(0))` (L319).
2. **Does `register` use `OpenOptions::create_new(true)` (or non-overwriting link) when writing `<key>.state`?** **No.** It calls `self.write(key, KeyState::Next(0))` (L293–308), which opens a deterministic `<key>.tmp` with truncating `File::create(&tmp)` (L300) and publishes via unconditionally overwriting `fs::rename(&tmp, &path)` (L304).
3. **Can a race overwrite an existing record and reset state to `Next(0)`?**
   - **Local `register` vs `register` and `register` vs `reserve` (existing nonzero `Next(n)`): No.** On a local POSIX filesystem, `<key>.lock` serializes both operations; atomic `rename` never leaves `<key>.state` transiently absent; and `read` treats corrupt or unreadable files as errors rather than `None` (L278–290). Verified empirically across 100×8-thread concurrent `register` trials and 622,971 concurrent `register` calls during 149 `reserve` operations (`0` resets).
   - **Local `register` vs `mark_exhausted` (unregistered key): Yes.** Because `mark_exhausted` deliberately skips `<key>.lock` (L348–351) and shares `<key>.tmp`, while `register` publishes with overwriting `fs::rename` and drops `_lock` on write error, a concurrent `register` + `mark_exhausted` pair on an unregistered key breaks linearizability and leaves `<key>.state` **unlocked at `KeyState::Next(0)` even after `mark_exhausted` returns `Ok(())`** (reproduced in **131/200 trials, 65.5%**).
   - **Networked/FUSE storage with stale negative lookup caching (static analysis):** If `self.read(key)` observes a stale cached `ENOENT` on an already-registered key, `register`'s unconditional `fs::rename` overwrites `<key>.state` (`Next(n)` -> `Next(0)`), whereas atomic non-overwriting publication (`hard_link` or `create_new`) would fail with `EEXIST` on the server. Note that `FileStateStore` already warns against copied or synced directories (L230–237).

> Attribution (Template A): `shrincsnet/bdk-dev` at commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab`, `src/shrincs/state.rs` lines `55–81` and `243–352`, https://github.com/shrincsnet/bdk-dev/tree/88a2202a87c4cce92db474c5c0c4997ada2d4cab. Licence not asserted by GitHub. Not copied into this repository.

## Linearizability invariant and defect mechanics

Consider two concurrent calls on the same `FileStateStore` directory for an unregistered key `K`: `register(&K)` and `mark_exhausted(&K)`. Under the `StateStore` contract (`src/shrincs/state.rs` L55–81):

- If `register(&K)` linearizes first, `mark_exhausted(&K)` transitions `Next(0)` to `Exhausted`. Final state: **`Exhausted`**.
- If `mark_exhausted(&K)` linearizes first, `register(&K)` observes `Some(Exhausted)` and returns `Err(AlreadyRegistered)` (L61: existing state is never reset). Final state: **`Exhausted`**.

In **every** valid linearization, if `mark_exhausted(&K)` returns `Ok(())`, the resulting state on disk must be `KeyState::Exhausted` (or fail closed). It can never legally be `KeyState::Next(0)`.

In `FileStateStore` (`src/shrincs/state.rs`, blob `f9e0144abb497ceb82b04d9596745247731502e6`), two distinct failure paths break this invariant:

### Path 1 — Shared `.tmp` clobber + unlocked error drop (reproduced in 131/200 trials)

1. Handle A calls `register(&K)` (L314–320): acquires `<K>.lock` (L315) and calls `self.read(&K)?` (L316), which observes `Ok(None)`.
2. Handle B calls `mark_exhausted(&K)` (L348–351): skips `<K>.lock` (L349) and enters `self.write(&K, KeyState::Exhausted)` (L293–308). It calls `File::create(&tmp)` on `<K>.tmp` (L300), writes `"exhausted\n"` (10 bytes, L301), and blocks in `file.sync_all()?` (L302).
3. While Handle B is in `sync_all()`, Handle A enters `self.write(&K, KeyState::Next(0))` and calls `File::create(&tmp)` on the **exact same `<K>.tmp`**, truncating it to 0 bytes, and writes `"next=0\n"` (7 bytes).
4. Handle B finishes `sync_all()`, calls `fs::rename(&tmp, &path)?` (L304) — atomically moving **`"next=0\n"`** into `<K>.state` — syncs the directory (L306), and returns **`Ok(())`**.
5. Handle A finishes `sync_all()` and calls `fs::rename(&tmp, &path)?`, which fails with `Io(NotFound)` because `<K>.tmp` was already renamed by Handle B.
6. Unlike `reserve` (L340–344, which calls `core::mem::forget(lock)` whenever `self.write` errors), `register` returns `self.write(...)` directly (L319), so `Lock::drop` (L245–249) **deletes `<K>.lock`**.
7. Result: `mark_exhausted(&K)` returned `Ok(())`, `register(&K)` returned `Err(Io(NotFound))`, `<K>.lock` is absent, `<K>.state` contains `"next=0\n"`, and the next `reserve(&K, structure)` immediately returns `Ok(Some(0))` and signs statefully.

When Handle A's `write_all` interleaves after Handle B's write without re-truncating at the boundary, `<K>.tmp` holds `"next=0\ned\n"` (the first 7 bytes overwritten over 10-byte `"exhausted\n"`), which Handle B renames to `<K>.state` (`Corrupt`, observed in 1/200 trials).

### Path 2 — Pure TOCTOU overwrite via `fs::rename` (independent of `.tmp` naming)

Even if `write` used unique per-call temporary filenames (fixing the `.tmp` collision), `register` still performs a non-atomic check-then-rename:

1. Handle A acquires `<K>.lock` and executes `self.read(&K)?` (L316) -> `Ok(None)`.
2. Handle B runs `mark_exhausted(&K)` to completion, writing `"exhausted\n"` to `<K>.state` and returning `Ok(())`.
3. Handle A calls `self.write(&K, KeyState::Next(0))` and executes `fs::rename(&tmp, &path)` (L304), which **unconditionally replaces** `"exhausted\n"` with `"next=0\n"`, drops `_lock`, and returns `Ok(())`.

Both callers observe `Ok(())`, yet `<K>.state` is silently overwritten from `Exhausted` to `Next(0)`.

## Reproduction and controls

All three tests in `evidence/state_register_audit.rs` were compiled and executed against unmodified `shrincsnet/bdk-dev` at `88a2202a87c4cce92db474c5c0c4997ada2d4cab` (`rustc 1.89.0`, `Darwin arm64`, local APFS, `test_network: none`; full transcript in `evidence/results.txt`):

| Test | Setup | Observed result |
|:--|:--|:--|
| `control_concurrent_register_serialized` | 100 trials × 8 threads calling `register` on a fresh key | Strictly 1 `Ok(())` per trial; remaining 7 `Locked` or `AlreadyRegistered`; 0 resets |
| `control_register_vs_reserve_monotonic` | 149 sequential `reserve` calls under continuous concurrent `register` | 622,971 `register` attempts: `622,833 Locked`, `138 AlreadyRegistered`, `0 Ok`; counters strictly `0..149` |
| `repro_register_vs_mark_exhausted_commits_unlocked_next_0` | 200 trials of concurrent `register` vs `mark_exhausted` on an unregistered key | **131/200 (65.5%)**: `Exh:Ok`, `Reg:Io(NotFound)`, `lock=false`, state `Next(0)`, and immediate `reserve` returned `Some(0)`; **1/200**: `Exh:Ok` with `Corrupt("next=0\ned\n")`; **67/200**: `Reg:Ok` / `Exh:Io(NotFound)` with state `Exhausted`; **1/200**: `Exh:Ok` with state `Exhausted` |

## Suggested resolution

1. **Publish `register` with non-overwriting atomic creation:** Write `"next=0\n"` to a unique temporary file, call `sync_all()`, then link it to `<key>.state` using `fs::hard_link(&tmp, &path)` (mapping `ErrorKind::AlreadyExists` to `FileStateStoreError::AlreadyRegistered`), unlink `&tmp`, and sync the parent directory (or open `<key>.state` directly with `OpenOptions::new().write(true).create_new(true)` followed by `sync_all()` and directory sync, checking error cleanup carefully). This guarantees `register` can never overwrite an existing state file regardless of concurrent writers or stale negative directory caches.
2. **Use unique temp filenames in `write`:** Include a PID/thread/nonce suffix (opened with `create_new(true)`) so concurrent writers can never truncate or interleave each other's temporary files.
3. **Eliminate the lockless `mark_exhausted` race:** Either store exhaustion as an independent append-only tombstone file (e.g., `<key>.exhausted`, created atomically and checked first by `read()`) so exhaustion works even when a crashed process left a stale `<key>.lock` behind, or acquire `<key>.lock` in `mark_exhausted` with a separate crash-recovery API.
4. **Retain `_lock` on `register` write failure** (matching `reserve` at L340–344) whenever the post-publish state on disk is ambiguous.

## Not claimed

- **No local reset of an already-used nonzero `Next(n)` counter by `register`.** On a local POSIX filesystem, `FileStateStore::register` acquires `<key>.lock` via `create_new(true)` before reading, and `read` rejects corrupt or unreadable files; concurrent `register`/`register` and `register`/`reserve` calls on an existing key do not reset the counter.
- **No reproduction on NFS or Windows.** The negative-dentry-cache observation is static analysis only; `FileStateStore` already warns against shared or synced directories.
- **No defect in `MemoryStateStore` or `crates/shrincs`.** `MemoryStateStore` requires `&mut self`, preventing concurrent mutation on a single instance without external synchronization.
- **No exploit in the shipped example binaries.** Neither `examples/shrincs.rs` nor `examples/p2mr_signet.rs` calls `mark_exhausted`.

## Test network

None (`test_network: none`). All tests ran locally against `PIN-R1-net-wallet` (`shrincsnet/bdk-dev` commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab`).
