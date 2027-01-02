import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { parse } from "yaml";

const workflow = parse(readFileSync(new URL("../../.github/workflows/release.yml", import.meta.url), "utf8"));
const gate = workflow.jobs["verify-ci"];
const script = gate.steps[0].run as string;
const sha = "a".repeat(40);
const repo = "shrincsnet/shrincs.review";
const goodRun = {
  id: 42, run_attempt: 2, head_sha: sha, head_branch: "main", event: "push",
  path: ".github/workflows/ci.yml", head_repository: { full_name: repo },
  status: "completed", conclusion: "success",
};
const goodJobs = ["check-unit (fast)", "check-unit (integration)", "check-rust (cases)",
  "check-rust (clippy)", "check-e2e (1)", "check-e2e (2)", "infra", "check"]
  .map(name => ({ name, status: "completed", conclusion: "success" }));

function runGate(runs: unknown[], jobs: unknown[], total = jobs.length, apiFailure = false) {
  const dir = mkdtempSync(join(tmpdir(), "release-ci-gate-"));
  try {
    writeFileSync(join(dir, "runs.json"), JSON.stringify({ workflow_runs: runs }));
    // Multiple pages exercise the real jq aggregation, including failures on later pages.
    writeFileSync(join(dir, "jobs.json"), JSON.stringify([
      { total_count: total, jobs: jobs.slice(0, 3) }, { total_count: total, jobs: jobs.slice(3) },
    ]));
    writeFileSync(join(dir, "gh"), `#!/bin/sh
printf '%s\\n' "$*" >> calls
${apiFailure ? "exit 1" : `case "$*" in
  *'/attempts/2/jobs?'*) cat jobs.json ;;
  *'/workflows/ci.yml/runs'*) cat runs.json ;;
  *) exit 2 ;;
esac`}
`, { mode: 0o755 });
    // A missing or pending run must keep waiting, never authorize publication. Stop at the first wait.
    writeFileSync(join(dir, "sleep"), "#!/bin/sh\nexit 99\n", { mode: 0o755 });
    const res = spawnSync("bash", ["-c", script], {
      cwd: dir, encoding: "utf8", timeout: 10_000,
      env: { ...process.env, PATH: `${dir}:${process.env.PATH}`, GITHUB_SHA: sha, REPO: repo },
    });
    return { ...res, calls: readFileSync(join(dir, "calls"), "utf8") };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

describe("backend release CI gate", () => {
  it("gates publication on a read-only job without checkout", () => {
    expect(workflow.jobs["backend-publish"].needs).toContain("verify-ci");
    expect(gate.permissions).toEqual({ actions: "read" });
    expect(gate.steps).toHaveLength(1);
    expect(gate.steps[0].uses).toBeUndefined();
  });

  it("accepts complete exact-SHA main-push CI with every required shard green", () => {
    const result = runGate([goodRun], goodJobs);
    expect(result.status, result.stderr).toBe(0);
    expect(result.calls).toContain(`head_sha=${sha}`);
    expect(result.calls).toContain("/runs/42/attempts/2/jobs?per_page=100");
    expect(result.stdout).toContain("Verified complete platform CI");
  });

  it.each(["failure", "cancelled", "skipped", "timed_out"])("rejects a %s required shard despite a green aggregate", conclusion => {
    const jobs = goodJobs.map(j => j.name === "check-e2e (2)" ? { ...j, conclusion } : j);
    expect(runGate([goodRun], jobs).status).toBe(1);
  });

  it("rejects scope-only runs, absent required lanes, and incomplete pagination", () => {
    expect(runGate([goodRun], [{ name: "push-scope", status: "completed", conclusion: "success" }]).status).toBe(1);
    expect(runGate([goodRun], goodJobs.filter(j => j.name !== "infra")).status).toBe(1);
    expect(runGate([goodRun], goodJobs, goodJobs.length + 1).status).toBe(1);
  });

  it.each([
    { head_sha: "b".repeat(40) }, { head_branch: "feature" }, { event: "pull_request" },
    { path: ".github/workflows/other.yml" }, { head_repository: { full_name: "fork/platform" } },
    { status: "in_progress", conclusion: null },
  ])("does not publish from an unrelated or unfinished CI run (%j)", change => {
    expect(runGate([{ ...goodRun, ...change }], goodJobs).status).toBe(99);
  });

  it("does not fall back to an older successful run when the newest run failed", () => {
    expect(runGate([goodRun, { ...goodRun, id: 43, conclusion: "failure" }], goodJobs).status).toBe(1);
  });

  it("fails closed when GitHub is unavailable or no matching run exists", () => {
    expect(runGate([goodRun], goodJobs, goodJobs.length, true).status).toBe(1);
    expect(runGate([], goodJobs).status).toBe(99);
  });
});
