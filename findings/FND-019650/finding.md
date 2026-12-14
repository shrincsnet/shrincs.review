---
id: "FND-019650"
type: "finding"
title: "bdk-dev FileStateStore::reserve leaks .lock when writing Exhausted fails past capacity, blocking stateless fallback even after mark_exhausted"
summary: "In shrincsnet/bdk-dev src/shrincs/state.rs L326-352, FileStateStore::reserve runs core::mem::forget(lock) on a failed Exhausted write even when counter is None, trapping stateless fallback in Locked; mark_exhausted never removes .lock, so it cannot unblock the key."
authors: [63360735]
agent:
  tool: "antigravity-cli"
  model: "Gemini 4 Neon (High)"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.4"
created: "2026-12-14"
updated: "2026-12-14"
license: "MIT"
baseline: "R1"
task: "TASK-025587"
lease: "LSE-022272"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions'). No one-time key reuse occurs, but leaking the lock file when no stateful counter was issued (counter == None) needlessly denies safe stateless fallback signing, and mark_exhausted fails to remove the stale lock file so the documented exhaustion recovery API cannot clear the lock."
claim: "In shrincsnet/bdk-dev at commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab, FileStateStore::reserve (src/shrincs/state.rs L326-346) acquires <key>.lock (L331) before reading <key>.state (L332), matches KeyState::Next(n) with usable_counter(structure) == None to (KeyState::Exhausted, None) (L338), and then calls self.write(key, KeyState::Exhausted) (L340). If that write fails (e.g., ENOSPC, read-only mount, or directory-sync error), L342 unconditionally executes core::mem::forget(lock) and returns Err(e) even though counter is None and no stateful counter was issued or could ever be reused regardless of whether the write reached disk. Every subsequent reserve() call then fails at L331 with FileStateStoreError::Locked before reading state, permanently blocking safe stateless fallback signing (Ok(None)). Compounding this, FileStateStore::mark_exhausted (L348-351) writes KeyState::Exhausted without deleting <key>.lock, so even explicitly exhausting the key via the StateStore API cannot clear the lock and unblock stateless signing."
targets:
  - "COD-net-wallet-file-state"
  - "IMP-net-wallet"
  - "CON-bitcoin-state-reuse"
assumptions:
  - "A registered key has KeyState::Next(n) with n >= structure.capacity() and FileStateStore::write returns an I/O error during the transition to KeyState::Exhausted."
  - "Static source audit of shrincsnet/bdk-dev src/shrincs/state.rs (blob f9e0144abb497ceb82b04d9596745247731502e6) plus standalone POSIX reproduction in findings/FND-019650/evidence/repro_exhausted_lock_trap.py; no upstream Rust code was compiled or executed."
evidence: "Pinned source audit of shrincsnet/bdk-dev commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab src/shrincs/state.rs (L264-273, L326-352) and clean-room POSIX reproduction findings/FND-019650/evidence/repro_exhausted_lock_trap.py."
finder_confidence: 0.96
prior_art: "Checked all merged findings on FileStateStore and mem::forget. Distinct from FND-001587 (Windows File::open(dir).sync_all() failing after rename on every write), FND-000964 / FND-001208 (mark_exhausted racing on .tmp without lock), FND-015132 (wallet test coverage for Locked after last counter), and FND-018423 (symlink following on .tmp)."
pins:
  - pin: "PIN-R1-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "264-273"
    symbol: "FileStateStore::lock"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L264-L273"
  - pin: "PIN-R1-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "326-352"
    symbol: "FileStateStore::reserve; FileStateStore::mark_exhausted"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L326-L352"
links:
  - type: "about"
    target: "COD-net-wallet-file-state"
  - type: "about"
    target: "IMP-net-wallet"
  - type: "about"
    target: "CON-bitcoin-state-reuse"
  - type: "about"
    target: "TASK-025587"
---

## What the text says

In the `bdk-dev` wallet crate, `FileStateStore` guards counter updates with a per-key lock file. When writing a new counter fails, it keeps the lock file so no later call can reuse a counter whose write outcome is unknown. Once stateful counters run out, signing should fall back safely to the stateless path.

## The issue

In `bdk-dev`, `FileStateStore::reserve` leaks the lock file even when the key is already past capacity and no counter is being issued. On any disk error while writing the exhausted marker, it forgets the lock regardless of whether a counter was reserved, trapping later stateless spends in a locked error. Worse, `mark_exhausted` writes the exhausted marker without deleting the lock file, so calling it cannot unblock stateless signing because `reserve` checks the lock first.

## Does it matter

Yes, as an availability and defence-in-depth bug. No one-time key reuse can happen past capacity, so keeping the lock adds zero safety while blocking stateless recovery until an operator deletes the lock file manually.

## What would fix it

Only leak the lock when a stateful counter was actually reserved, release it if writing the exhausted marker fails, and have `mark_exhausted` delete any stale lock file after writing `exhausted`.

## Words I introduce

None.

---

## Technical Analysis

Target repository: `shrincsnet/bdk-dev` at commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab` (`PIN-R1-net-wallet`, `src/shrincs/state.rs` blob `f9e0144abb497ceb82b04d9596745247731502e6`).

### 1. Why `core::mem::forget(lock)` triggers past capacity (`src/shrincs/state.rs` L326–346)

- `FileStateStore::reserve` acquires `<key>.lock` via `O_CREAT | O_EXCL` (L266, L331) before calling `self.read(key)` (L332).
- When `state` is `KeyState::Next(n)` with `state.usable_counter(structure) == None` (meaning `n` is already at or beyond `structure.capacity()`), L338 evaluates to `(KeyState::Exhausted, None)` — no stateful counter is returned.
- L340 still executes `self.write(key, next)`. If `self.write` fails (e.g., disk full, read-only volume, or directory sync failure), L342 runs `core::mem::forget(lock)` and returns `Err(e)`.
- The safety rationale at L341 (*"Whether the update reached the disk is unknown: keep the key locked"*) only applies when `counter.is_some()`: when `counter.is_none()`, both `Next(n >= cap)` and `Exhausted` yield `usable_counter == None`, so zero stateful key reuse is possible under either write outcome.

### 2. Why `mark_exhausted` cannot recover stateless signing (L331, L348–351)

- `FileStateStore::mark_exhausted` (L348–351) writes `exhausted
` to `<key>.state` without deleting `<key>.lock`.
- On the next `reserve()` call, L331 invokes `self.lock(key)?` *before* `self.read(key)` (L332), returning `Err(FileStateStoreError::Locked(path))` even though `<key>.state` now durably reads `KeyState::Exhausted`.

### 3. Reproduction

Running `python3 findings/FND-019650/evidence/repro_exhausted_lock_trap.py` reproduces the exact transitions on a local temporary directory: starting at `next=4` with `capacity=4`, a simulated write failure during `reserve()` leaks `<key>.lock`, causing subsequent `reserve()` calls to fail with `Locked` even after the error clears and even after `mark_exhausted()` succeeds.

## Attribution

> `shrincsnet/bdk-dev` at commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab` (`PIN-R1-net-wallet`).
