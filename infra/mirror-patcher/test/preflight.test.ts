import { existsSync, mkdirSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { ensureBaselinePreflight, triageAfterFailedPreflight, type BaselinePreflight } from "../src/preflight.ts";

describe("baseline preflight", () => {
  let root: string;
  let runs: number;
  let passes: boolean;
  let p: BaselinePreflight;

  beforeEach(() => {
    root = mkdtempSync(join(tmpdir(), "preflight-test-"));
    const cacheDir = join(root, "net-wallet");
    mkdirSync(cacheDir);
    runs = 0;
    passes = false;
    p = {
      mirrorKey: "net-wallet",
      pinnedCommit: "a".repeat(40),
      testCommand: "cargo test",
      cacheDir,
      run: () => {
        runs++;
        return { passed: passes, exitCode: passes ? 0 : 101, output: "could not resolve host", durationMs: 1500 };
      },
      log: () => {},
    };
  });
  afterEach(() => rmSync(root, { recursive: true, force: true }));

  it("repeats a failed preflight before triage until it passes, then runs no more", async () => {
    let triaged = 0;
    const triage = () => triageAfterFailedPreflight({ ...p, check: () => ensureBaselinePreflight(p) }, async () => ++triaged);

    // Nothing known yet: triage goes first, and the caller checks the toolchain only if it yields a draft PR.
    expect(await triage()).toBe(1);
    expect(runs).toBe(0);
    expect(() => ensureBaselinePreflight(p)).toThrow(/Baseline preflight failed for net-wallet \(`cargo test`, exit 101\)[\s\S]*could not resolve host/);

    await expect(triage()).rejects.toThrow(/Baseline preflight failed/);
    expect([runs, triaged]).toEqual([2, 1]);
    // Another pinned commit, or a run without preflight, is not held up.
    await triageAfterFailedPreflight({ ...p, pinnedCommit: "b".repeat(40), check: () => ensureBaselinePreflight(p) }, async () => 0);
    await triageAfterFailedPreflight(undefined, async () => 0);
    expect(runs).toBe(2);

    passes = true;
    expect(await triage()).toBe(2);
    expect(existsSync(join(p.cacheDir, `baseline-ok-${"a".repeat(12)}.stamp`))).toBe(true);
    expect(await triage()).toBe(3);
    ensureBaselinePreflight(p);
    expect(runs).toBe(3);
  });
});
