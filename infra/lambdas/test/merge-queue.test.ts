import { readFileSync } from "node:fs";
import { describe, expect, it, vi } from "vitest";
import { BudgetExhaustedError } from "../lib/github.ts";
import { isPlatformPath } from "../../../checker/src/pr.ts";
import { loadPolicy } from "../../../checker/src/policy.ts";
import { MERGEABLE_WAIT_MS, MergeQueue, QUEUE_RETRY_COOLDOWN_MS, SCAN_INTERVAL_MS, makeHandler, touchesPlatform } from "../merge-queue/handler.ts";
import { REQUIRED_ENV, configFromEnv } from "../merge-queue/main.ts";
import type { CheckRun, MergeQueueDeps, PullDetail } from "../merge-queue/ports.ts";

const policy = loadPolicy(new URL("../../..", import.meta.url).pathname);
const sha = (n: number) => String(n).padStart(40, "0");

interface FakePr extends PullDetail {
  files: (string | { filename: string; previous_filename: string })[];
  checks: CheckRun[];
  queued?: boolean;
}

function pr(n: number, over: Partial<FakePr> = {}): FakePr {
  return {
    number: n, node_id: `PR_${n}`, draft: false, head: { sha: sha(n), ref: `t/TASK-000001/${n}/FND-0000${10 + n}` }, base: { ref: "main" }, labels: [],
    state: "open", mergeable: true, mergeable_state: "blocked", files: [`findings/FND-0000${10 + n}/finding.md`],
    checks: [{ id: 10 + n, name: "shrincs-gate", head_sha: sha(n), status: "completed", conclusion: "success", app: { slug: "shrincs-review-bot" } }],
    ...over,
  };
}

function setup(prs: FakePr[], over: Partial<MergeQueueDeps["config"]> = {}) {
  const calls = { enqueued: [] as { pullRequestId: string; expectedHeadOid: string }[], pages: [] as number[], sleeps: [] as number[] };
  const byNum = new Map(prs.map((p) => [p.number, p]));
  const deps: MergeQueueDeps = {
    config: { baseRef: "main", gateCheckName: "shrincs-gate", gateAppSlug: "shrincs-review-bot", maxEnqueuePerRun: 50, maxApiCalls: 200, pageSize: 2, ...over },
    github: {
      listPulls: async ({ page, per_page }) => {
        calls.pages.push(page);
        return { pulls: prs.slice((page - 1) * per_page, page * per_page), lastPage: Math.ceil(prs.length / per_page) };
      },
      listOpenPullNumbers: async (ref) => prs.filter((p) => p.head.sha === ref).map((p) => p.number),
      getPull: async (n) => {
        const p = byNum.get(n)!;
        return { ...p, changed_files: "changed_files" in p ? p.changed_files : p.files.length };
      },
      listPullFiles: async (n) => byNum.get(n)!.files.map((f) => (typeof f === "string" ? { filename: f } : f)),
      listCheckRunsForRef: async (ref) => prs.flatMap((p) => p.checks).filter((c) => c.head_sha === ref),
      getQueueHistory: async (id) => ({ queued: !!prs.find((p) => p.node_id === id)?.queued, removed: [] }),
      enqueuePullRequest: async (i) => {
        calls.enqueued.push(i);
        prs.find((p) => p.node_id === i.pullRequestId)!.queued = true;
        return "enqueued";
      },
    },
    isPlatformPath: (p) => isPlatformPath(p, policy),
    log: () => {},
    sleep: async (ms) => void calls.sleeps.push(ms),
  };
  return { deps, calls, mq: new MergeQueue(deps) };
}

describe("merge-queue", () => {
  it("enqueues PRs whose shrincs-gate passed on the head SHA, pinned to that SHA, across pages", async () => {
    const { mq, calls } = setup([pr(1), pr(2), pr(3)]);
    const r = await mq.run();
    expect(r.enqueued).toEqual([1, 2, 3]);
    expect(calls.enqueued[0]).toEqual({ pullRequestId: "PR_1", expectedHeadOid: sha(1) });
    expect(calls.pages).toEqual([1, 2]);
  });

  it("is idempotent: a second run enqueues nothing", async () => {
    const { mq, calls } = setup([pr(1)]);
    await mq.run();
    const r = await mq.run();
    expect(r.enqueued).toEqual([]);
    expect(r.skipped).toEqual({ 1: "queued" });
    expect(calls.enqueued).toHaveLength(1);
  });

  it("backs off after removal, stops after a second removal and resumes on a fresh gate", async () => {
    const p = pr(1);
    const { mq, deps } = setup([p]);
    const removed = ["2026-12-12T12:01:00Z"];
    p.checks[0]!.completed_at = "2026-12-12T12:00:00Z";
    deps.github.getQueueHistory = async () => ({ queued: false, removed });
    const clock = vi.spyOn(Date, "now");
    try {
      clock.mockReturnValue(Date.parse("2026-12-12T12:02:00Z"));
      expect((await mq.run()).skipped).toEqual({ 1: "queue-cooldown" });
      // The wait is 15 minutes of real time, however often the scan runs.
      expect(QUEUE_RETRY_COOLDOWN_MS).toBe(15 * 60_000);
      clock.mockReturnValue(Date.parse("2026-12-12T12:15:59Z"));
      expect((await mq.run({ source: "aws.events", time: "2026-12-12T12:15:59Z" })).skipped).toEqual({ 1: "queue-cooldown" });
      clock.mockReturnValue(Date.parse("2026-12-12T12:16:00Z"));
      expect((await mq.run()).enqueued).toEqual([1]);
      removed.push("2026-12-12T12:17:00Z");
      clock.mockReturnValue(Date.parse("2026-12-12T13:00:00Z"));
      expect((await mq.run()).skipped).toEqual({ 1: "queue-retry-limit" });
      p.checks.push({ ...p.checks[0]!, id: 99, completed_at: "2026-12-12T12:59:00Z" });
      expect((await mq.run()).enqueued).toEqual([1]);
    } finally {
      clock.mockRestore();
    }
  });

  it("targets check and review webhooks without rescanning unrelated PRs or reviving a destroyed group", async () => {
    const { mq, calls } = setup([pr(1), pr(2), pr(3)]);
    expect((await mq.run({ kind: "merge_group.destroyed" })).enqueued).toEqual([]);
    expect((await mq.run({ kind: "pull_request_review.submitted", review: { pr: 2 } })).enqueued).toEqual([2]);
    expect((await mq.run({ kind: "check_suite.completed", check: { head_sha: sha(4), pull_requests: [1] } })).enqueued).toEqual([]);
    expect(calls.pages).toEqual([]);
    // Fork checks often lack associated PR numbers. Match only the head, and still read the real gate.
    const r = await mq.run({ kind: "check_run.completed", check: { head_sha: sha(3), pull_requests: [] } });
    expect(r.enqueued).toEqual([3]);
    expect(r.skipped).toEqual({});
    expect(calls.pages).toEqual([]);
  });

  it("finds a fork PR from the gate's tag, and still reads the gate and the head from GitHub", async () => {
    const gate = (n: number) => [{ id: 10 + n, name: "shrincs-gate", head_sha: sha(n), status: "completed", conclusion: "success", external_id: `pr:${n}`, app: { slug: "shrincs-review-bot" } }];
    const { mq, deps, calls } = setup([pr(1, { checks: gate(1) }), pr(2, { checks: gate(2) }), pr(3, { checks: [{ ...gate(3)[0]!, conclusion: "failure" }] })]);
    // GitHub lists no PRs for a commit that exists only in a fork.
    const lookup = vi.fn(async () => [] as number[]);
    deps.github.listOpenPullNumbers = lookup;
    const ev = (n: number, head: number, external_id: string | null = `pr:${n}`) => ({ kind: "check_run.completed", check: { head_sha: sha(head), pull_requests: [], conclusion: "success", app_slug: "shrincs-review-bot", external_id } });
    const hit = await mq.run(ev(2, 2));
    expect(hit).toMatchObject({ enqueued: [2], skipped: {}, calls: 6 }); // the PR, gate, queue history, PR again, files, enqueue
    expect(calls.enqueued).toEqual([{ pullRequestId: "PR_2", expectedHeadOid: sha(2) }]);
    // The tag is a pointer, never proof: another head, or a gate that GitHub reports as failed, enqueues nothing.
    expect(await mq.run(ev(1, 9))).toMatchObject({ enqueued: [], skipped: { 1: "head-moved" } });
    expect(await mq.run(ev(3, 3))).toMatchObject({ enqueued: [], skipped: { 3: "gate-failed" } });
    expect(await mq.run(ev(1, 1, "pr:0"))).toMatchObject({ enqueued: [], skipped: {}, calls: 0 });
    // A merge-group gate names no PR: no call at all.
    for (const tag of ["merge-group", "queue:gh-readonly-queue/main/pr-1-abc:1", "revoked:x:y"]) expect(await mq.run(ev(1, 1, tag))).toMatchObject({ enqueued: [], skipped: {}, calls: 0 });
    expect(lookup).not.toHaveBeenCalled();
    expect(calls.pages).toEqual([]);
    // An untagged check still resolves through the commit.
    await mq.run(ev(1, 1, null));
    expect(lookup).toHaveBeenCalledTimes(1);
  });

  it("looks a second time, once, at PRs whose mergeability GitHub had not computed yet", async () => {
    const a = pr(1, { mergeable: null });
    const b = pr(2, { mergeable: null });
    const { mq, deps, calls } = setup([a, b, pr(3)]);
    deps.sleep = async (ms) => {
      calls.sleeps.push(ms);
      a.mergeable = true; // GitHub finished PR 1 meanwhile; PR 2 is still unknown
    };
    const r = await mq.run({ source: "aws.events", time: "2026-12-12T12:00:00Z" });
    expect(r.enqueued).toEqual([3, 1]);
    expect(r.skipped).toEqual({ 2: "mergeable-unknown" });
    expect(calls.sleeps).toEqual([MERGEABLE_WAIT_MS]);
    expect(calls.enqueued.at(-1)).toEqual({ pullRequestId: "PR_1", expectedHeadOid: sha(1) });
    // Nothing unknown: no wait.
    expect((await mq.run()).skipped).toEqual({ 1: "queued", 2: "mergeable-unknown", 3: "queued" });
    expect(calls.sleeps).toEqual([MERGEABLE_WAIT_MS, MERGEABLE_WAIT_MS]);
    a.queued = b.queued = true;
    await mq.run();
    expect(calls.sleeps).toHaveLength(2);
  });

  it("the second look repeats every check and stays inside the call budget and the enqueue cap", async () => {
    const p = pr(1, { mergeable: null });
    const world = setup([p]);
    world.deps.sleep = async () => {
      p.mergeable = true;
      p.checks.push({ ...p.checks[0]!, id: 99, conclusion: "failure" }); // the gate was revoked while we waited
    };
    expect(await world.mq.run({ pr: { number: 1 } })).toMatchObject({ enqueued: [], skipped: { 1: "gate-failed" } });

    const q = pr(1, { mergeable: null });
    const tight = setup([q], { maxApiCalls: 5 }); // the PR, gate, history, PR again; then one call left
    tight.deps.sleep = async () => void (q.mergeable = true);
    expect(await tight.mq.run({ pr: { number: 1 } })).toMatchObject({ enqueued: [], skipped: { 1: "mergeable-unknown" }, truncated: true, calls: 5 });

    const many = [pr(1), pr(2, { mergeable: null }), pr(3, { mergeable: null })];
    const capped = setup(many, { maxEnqueuePerRun: 2, pageSize: 5 });
    capped.deps.sleep = async () => void (many[1]!.mergeable = many[2]!.mergeable = true);
    expect(await capped.mq.run()).toMatchObject({ enqueued: [1, 2], skipped: { 3: "mergeable-unknown" }, truncated: true });
  });

  it("never uses another PR's gate on the same SHA to clear a retry hold", async () => {
    const a = pr(1);
    const b = pr(2, { head: a.head, checks: [{ ...a.checks[0]!, id: 100, external_id: "pr:2" }] });
    const { mq } = setup([a, b]);
    expect(await mq.run()).toMatchObject({ enqueued: [2], skipped: { 1: "gate-missing" } });
  });

  it("counts refused attempts toward the cap without fetching the next webhook target", async () => {
    const { mq, deps } = setup([pr(1)], { maxEnqueuePerRun: 1 });
    deps.github.enqueuePullRequest = async () => "unprocessable";
    const get = vi.spyOn(deps.github, "getPull");
    const r = await mq.run({ kind: "check_run.completed", check: { head_sha: sha(1), pull_requests: [1, 2] } });
    expect(r).toMatchObject({ enqueued: [], truncated: true, skipped: { 1: "enqueue-unprocessable" } });
    expect(get).not.toHaveBeenCalledWith(2);
  });

  it("rotates scheduled scans past a full budget of repeatedly rejected PRs", async () => {
    const { mq, deps } = setup([pr(1), pr(2), pr(3), pr(4)], { maxApiCalls: 12 });
    const enqueue = deps.github.enqueuePullRequest;
    deps.github.enqueuePullRequest = async (i) => ["PR_1", "PR_2"].includes(i.pullRequestId) ? "unprocessable" : enqueue(i);
    const run = (time: string) => mq.run({ source: "aws.events", time });
    const first = await run("2026-12-12T12:00:00Z");
    expect(first.skipped).toEqual({ 1: "enqueue-unprocessable", 2: "enqueue-unprocessable" });
    expect(first.truncated).toBe(true);
    expect((await run("2026-12-12T12:05:00Z")).enqueued).toEqual([3, 4]);
  });

  it("takes one rotation turn per scheduled scan: the interval equals the module's default schedule", async () => {
    const tf = readFileSync(new URL("../../modules/github-app-broker/variables.tf", import.meta.url), "utf8");
    const m = /variable "merge_queue_schedule" \{[^}]*default\s*=\s*"rate\((\d+) minutes?\)"/.exec(tf);
    expect(m, "merge_queue_schedule default").not.toBeNull();
    expect(SCAN_INTERVAL_MS).toBe(Number(m![1]) * 60_000);
    // Three pages of PRs with no gate: consecutive scans start on consecutive pages.
    const open = Array.from({ length: 6 }, (_, i) => pr(i + 1, { checks: [] }));
    const starts: number[] = [];
    for (const time of ["2026-12-12T12:00:00Z", "2026-12-12T12:05:00Z", "2026-12-12T12:10:00Z", "2026-12-12T12:15:00Z"]) {
      const { mq, deps } = setup(open);
      const seen: string[] = [];
      deps.github.listCheckRunsForRef = async (ref) => (seen.push(ref), []);
      await mq.run({ source: "aws.events", time });
      expect(seen).toHaveLength(6);
      starts.push(Math.ceil(Number(seen[0]) / 2));
    }
    expect(new Set(starts.slice(0, 3)).size).toBe(3);
    expect(starts[3]).toBe(starts[0]);
  });

  it("reports truncation when file pagination exhausts the HTTP client budget", async () => {
    const { mq, deps } = setup([pr(1)]);
    deps.github.listPullFiles = async () => { throw new BudgetExhaustedError(130); };
    expect(await mq.run()).toMatchObject({ enqueued: [], truncated: true });
  });

  it("reaches the next candidate on the same page when the physical HTTP budget ran out", async () => {
    const { mq, deps } = setup([pr(1), pr(2)]);
    const files = deps.github.listPullFiles;
    deps.github.listPullFiles = async (n) => {
      if (n === 1) throw new BudgetExhaustedError(130);
      return files(n);
    };
    expect(await mq.run({ source: "aws.events", time: "2026-12-12T12:00:00Z" })).toMatchObject({ enqueued: [], truncated: true });
    expect(await mq.run({ source: "aws.events", time: "2026-12-12T12:05:00Z" })).toMatchObject({ enqueued: [2], truncated: true });
  });

  it("skips failing, pending, missing, stale-SHA and foreign-App gate checks", async () => {
    const other = (n: number, c: Partial<CheckRun>) => [{ id: 50 + n, name: "shrincs-gate", head_sha: sha(n), status: "completed", conclusion: "success", app: { slug: "shrincs-review-bot" }, ...c }];
    const { mq } = setup([
      pr(1, { checks: other(1, { conclusion: "failure" }) }),
      pr(2, { checks: other(2, { status: "in_progress", conclusion: null }) }),
      pr(3, { checks: [] }),
      pr(4, { checks: other(4, { app: { slug: "evil-app" } }) }),
      pr(5, { checks: [...other(5, { id: 1 }), ...other(5, { id: 2, conclusion: "failure" })] }), // newest run failed
    ]);
    const r = await mq.run();
    expect(r.enqueued).toEqual([]);
    expect(r.skipped).toEqual({ 1: "gate-failed", 2: "gate-pending", 3: "gate-missing", 4: "gate-missing", 5: "gate-failed" });
  });

  it("never queues drafts, conflicts, held labels, moved heads or platform PRs (REQ-753)", async () => {
    const { mq } = setup([
      pr(1, { draft: true }),
      pr(2, { mergeable: false, mergeable_state: "dirty" }),
      pr(3, { labels: [{ name: "hygiene:lease-unverified" }] }),
      pr(4, { files: ["api/src/app.ts"] }),
      pr(5, { mergeable: null }),
      pr(6, { files: ["baseline/R1/PIN-R1-bip.md"] }), // CODEOWNERS-approved baseline PRs do go in (REQ-755)
      pr(7, { base: { ref: "develop" } }),
    ]);
    const r = await mq.run();
    expect(r.enqueued).toEqual([6]);
    expect(r.skipped).toEqual({ 1: "draft", 2: "not-mergeable", 3: "held", 4: "platform", 5: "mergeable-unknown", 7: "base" });
  });

  it("counts a rename's old path and skips PRs whose file list is cut short", async () => {
    const { mq } = setup([
      pr(1, { files: [{ filename: "findings/FND-000011/notes.md", previous_filename: "api/src/app.ts" }] }),
      pr(2, { files: [{ filename: "findings/FND-000012/b.md", previous_filename: "findings/FND-000012/a.md" }] }),
      pr(3, { changed_files: 3001 }), // GitHub lists at most 3000 files
      pr(4, { changed_files: undefined }),
    ]);
    const r = await mq.run();
    expect(r.enqueued).toEqual([2]);
    expect(r.skipped).toEqual({ 1: "platform", 3: "files-incomplete", 4: "files-incomplete" });
  });

  it("re-checks the head SHA before enqueueing", async () => {
    const p = pr(1);
    const { mq, deps } = setup([p]);
    const get = deps.github.getPull;
    deps.github.getPull = async (n) => ({ ...(await get(n)), head: { sha: "f".repeat(40), ref: p.head.ref } });
    expect((await mq.run()).skipped).toEqual({ 1: "head-moved" });
  });

  it("stops at the per-run API budget and the enqueue bound", async () => {
    const many = Array.from({ length: 10 }, (_, i) => pr(i + 1));
    const a = await setup(many, { maxApiCalls: 6 }).mq.run();
    expect(a.truncated).toBe(true);
    expect(a.calls).toBe(6);
    const b = await setup(many.map((p) => ({ ...p, queued: false })), { maxEnqueuePerRun: 3 }).mq.run();
    expect(b.enqueued).toEqual([1, 2, 3]);
    expect(b.truncated).toBe(true);
  });

  it("looks only at the named PR for webhook-triggered runs", async () => {
    const { deps, calls } = setup([pr(1), pr(2)]);
    const r = await makeHandler(deps)({ pr: { number: 2 } });
    expect(r.enqueued).toEqual([2]);
    expect(calls.pages).toEqual([]);
  });

  it("baseline is the only platform path the queue accepts", () => {
    const f = (p: string) => isPlatformPath(p, policy);
    expect(touchesPlatform(["baseline/R0/PIN-R0-bip.md"], f)).toBe(false);
    expect(touchesPlatform(["findings/FND-000001/finding.md", ".github/CODEOWNERS"], f)).toBe(true);
  });

  it("main parses configuration", async () => {
    expect(configFromEnv(Object.fromEntries(REQUIRED_ENV.map((k) => [k, "x"])))).toMatchObject({ gateCheckName: "shrincs-gate", maxEnqueuePerRun: 50 });
  });
});
