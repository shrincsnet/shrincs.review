import { existsSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";

export interface BaselinePreflight {
  mirrorKey: string;
  pinnedCommit: string;
  testCommand: string;
  cacheDir: string;
  run: () => { passed: boolean; exitCode: number; output: string; durationMs: number };
  log?: (line: string) => void;
}

const okStamp = (p: Pick<BaselinePreflight, "cacheDir" | "pinnedCommit">) => join(p.cacheDir, `baseline-ok-${p.pinnedCommit.slice(0, 12)}.stamp`);
/** Beside the cache, out of reach of sandboxed test commands that may write into it. */
const failedStamp = (p: Pick<BaselinePreflight, "cacheDir" | "pinnedCommit">) => `${p.cacheDir}.baseline-failed-${p.pinnedCommit.slice(0, 12)}.stamp`;

/**
 * True when the last preflight of this pinned commit failed. It is then repeated before triage: a failure
 * discards the whole triage, and three mirrors whose toolchain could not fetch dependencies paid for 80 discarded
 * Bedrock triages in a row. Mirrors without such a failure keep the usual order, so one whose triage yields no
 * draft PR is never held up by its toolchain.
 */
function preflightFailedBefore(p: Pick<BaselinePreflight, "cacheDir" | "pinnedCommit">): boolean {
  return existsSync(failedStamp(p)) && !existsSync(okStamp(p));
}

/** Verifies `test_command` passes on unmodified pinned `main` once per pinned commit. Throws when it fails. */
export function ensureBaselinePreflight(p: BaselinePreflight): void {
  if (existsSync(okStamp(p))) return;
  const log = p.log ?? console.log;
  log(`[${p.mirrorKey}] running baseline toolchain preflight on pinned main (${p.pinnedCommit.slice(0, 12)})...`);
  const pre = p.run();
  if (!pre.passed) {
    writeFileSync(failedStamp(p), `${new Date().toISOString()} exit=${pre.exitCode} durationMs=${pre.durationMs}\n`, "utf8");
    throw new Error(
      `Baseline preflight failed for ${p.mirrorKey} (\`${p.testCommand}\`, exit ${pre.exitCode}) — fix the repo's test_command or host toolchain before synthesizing PRs:\n${pre.output.slice(-800)}`,
    );
  }
  writeFileSync(okStamp(p), `${new Date().toISOString()} exit=0 durationMs=${pre.durationMs}\n`, "utf8");
  rmSync(failedStamp(p), { force: true });
  log(`[${p.mirrorKey}] baseline preflight PASSED in ${(pre.durationMs / 1000).toFixed(1)}s`);
}

/** Runs `triage`, after repeating a preflight that failed last time. Pass no preflight when it does not apply. */
export async function triageAfterFailedPreflight<T>(
  preflight: (Pick<BaselinePreflight, "cacheDir" | "pinnedCommit"> & { check: () => void }) | undefined,
  triage: () => Promise<T>,
): Promise<T> {
  if (preflight && preflightFailedBefore(preflight)) preflight.check();
  return triage();
}
