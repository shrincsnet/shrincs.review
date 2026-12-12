// merge-queue (01 REQ-751, REQ-752, REQ-753, REQ-755; 03 §2.3 D step 6, §3.2; T-31; ADR 5034).
// Reserved concurrency 1. Triggered by webhook-ingest (an event naming a PR; a passing gate names its PR in
// `external_id`) or by the 5-minute schedule (full, bounded scan; the backstop). Adds open PRs to GitHub's native
// merge queue when the required `shrincs-gate` check from `shrincs-review-bot` passed on the current head SHA and
// GitHub reports the PR mergeable. It never approves, merges directly, pushes or touches rulesets; the rulesets
// still decide what can merge. Idempotent: PRs already in the queue are skipped, and the enqueue is pinned to the
// head SHA that was checked (`expectedHeadOid`).
import { BudgetExhaustedError } from "../lib/github.ts";
import type { MergeQueueDeps, PullSummary } from "./ports.ts";

// Matches merge_queue_schedule in infra/modules/github-app-broker/variables.tf (a test compares the two). It only
// paces the scan rotation: one turn per scheduled scan.
export const SCAN_INTERVAL_MS = 5 * 60_000;
// Wait after a queue removal before the one retry (ADR 5034). Real time, independent of the scan schedule.
export const QUEUE_RETRY_COOLDOWN_MS = 15 * 60_000;
// GitHub computes `mergeable` in the background after the first read (and again whenever the base moves). Wait
// once per run, then look a second time at the PRs that read as unknown.
export const MERGEABLE_WAIT_MS = 2_000;
// The gate's own tag for a PR head (hygiene posts `external_id: pr:<number>`).
const PR_GATE_ID = /^pr:([1-9]\d{0,9})$/;

/** Labels that hold a PR out of the queue even when the gate passed. */
export const HOLD_LABELS = new Set(["hygiene:lease-unverified", "hygiene:conflict", "hygiene:superseded", "kind:platform"]);

export type Skip =
  | "draft" | "base" | "held" | "gate-missing" | "gate-pending" | "gate-failed" | "queued" | "mergeable-unknown" | "not-mergeable"
  | "head-moved" | "platform" | "files-incomplete" | "closed" | "enqueue-unprocessable" | "queue-cooldown" | "queue-retry-limit";

export interface MergeQueueResult {
  enqueued: number[];
  skipped: Record<string, Skip>;
  calls: number;
  /** True when the run stopped at the per-run API or enqueue bound. */
  truncated: boolean;
  /** Set by main when the base branch does not exist yet; nothing was looked at (ADR 5062). */
  base_missing?: true;
}

export interface MergeQueueEvent {
  kind?: string;
  repo?: string | null;
  pr?: { number?: number };
  review?: { pr: number };
  check?: { head_sha: string; pull_requests: number[]; conclusion?: string | null; app_slug?: string | null; external_id?: string | null };
  source?: string;
  time?: string;
}

/** Platform PRs are merged by humans only (REQ-753); `baseline/**` is CODEOWNERS-gated but queued once approved (REQ-755). */
export function touchesPlatform(paths: string[], isPlatformPath: (p: string) => boolean): boolean {
  return paths.some((p) => isPlatformPath(p) && !p.startsWith("baseline/"));
}

export class MergeQueue {
  private calls = 0;
  private attempts = 0;
  /** PRs whose mergeability GitHub had not computed on the first look. */
  private unknown: PullSummary[] = [];
  constructor(private readonly d: MergeQueueDeps) {}

  private async call<T>(f: () => Promise<T>): Promise<T> {
    if (this.calls >= this.d.config.maxApiCalls) throw new BudgetExhaustedError(this.d.config.maxApiCalls);
    this.calls++;
    return f();
  }

  /** Scheduled scans rotate the first page so a permanently busy prefix cannot consume every run. */
  private async *scan(time?: string): AsyncGenerator<PullSummary> {
    const { config: c, github } = this.d;
    const turn = time ? Math.floor(Date.parse(time) / SCAN_INTERVAL_MS) || 0 : 0;
    // Reserve two list calls (page 1 for Link, then the starting page) and five port calls per candidate.
    const pageSize = time ? Math.min(c.pageSize, c.maxEnqueuePerRun, Math.max(1, Math.floor((c.maxApiCalls - 2) / 5))) : c.pageSize;
    const load = (page: number) => this.call(() => github.listPulls({ state: "open", base: c.baseRef, per_page: pageSize, page }));
    const first = await load(1);
    const last = first.lastPage;
    const start = last ? turn % last : 0;
    for (let i = 0; !last || i < last; i++) {
      const page = 1 + (last ? (start + i) % last : i);
      const { pulls } = page === 1 ? first : await load(page);
      // File pagination and retries also consume the HTTP budget. Rotate within the starting page each cycle.
      if (i === 0 && pulls.length) {
        const offset = Math.floor(turn / (last ?? 1)) % pulls.length;
        yield* pulls.slice(offset);
        yield* pulls.slice(0, offset);
      } else yield* pulls;
      if (!last && pulls.length < pageSize) break;
    }
  }

  private async *candidates(ev: MergeQueueEvent): AsyncGenerator<PullSummary> {
    const target = ev.pr?.number ?? ev.review?.pr;
    let ids = target !== undefined ? [target] : ev.check?.pull_requests;
    // Fork checks carry no PR numbers, and GitHub lists no PRs for a commit that only exists in a fork. The gate's
    // tag names the PR instead. It is only a pointer: consider() reads the gate, the head and the rest from GitHub.
    const sha = ev.check?.head_sha;
    if (!ids?.length && ev.check) {
      const tag = ev.check.external_id;
      const m = PR_GATE_ID.exec(tag ?? "");
      if (m) ids = [Number(m[1])];
      else if (tag) return; // a merge-group gate (`queue:`, `merge-group`, `revoked:`) names no PR to enqueue
      // Untagged checks (suites, older gates): resolve the commit rather than scanning all open PRs.
      else if (sha) ids = await this.call(() => this.d.github.listOpenPullNumbers(sha));
    }
    if (ids?.length) {
      for (const n of new Set(ids)) {
        if (Number.isSafeInteger(n) && n > 0) yield await this.call(() => this.d.github.getPull(n));
      }
    } else if (!ev.kind && !ev.check) {
      yield* this.scan(ev.source === "aws.events" ? ev.time : undefined);
    }
  }

  async run(ev: MergeQueueEvent = {}): Promise<MergeQueueResult> {
    this.calls = 0;
    this.attempts = 0;
    this.unknown = [];
    const res: MergeQueueResult = { enqueued: [], skipped: {}, calls: 0, truncated: false };
    try {
      for await (const p of this.candidates(ev)) {
        if ("state" in p && p.state !== "open") res.skipped[p.number] = "closed";
        else if (ev.check && p.head.sha !== ev.check.head_sha) res.skipped[p.number] = "head-moved";
        else await this.consider(p, res);
        if (this.attempts >= this.d.config.maxEnqueuePerRun) {
          res.truncated = true;
          break;
        }
      }
      if (!res.truncated) await this.secondLook(res);
    } catch (e) {
      if (!(e instanceof BudgetExhaustedError)) throw e;
      res.truncated = true;
    }
    res.calls = this.calls;
    return res;
  }

  /**
   * The first read of an uncomputed `mergeable` starts GitHub's computation. Without a second look the PR would
   * wait for the next scan, and again whenever the base moved in between. Same checks, same budget and cap.
   */
  private async secondLook(res: MergeQueueResult): Promise<void> {
    if (!this.unknown.length) return;
    await (this.d.sleep ?? ((ms: number) => new Promise<void>((r) => setTimeout(r, ms))))(MERGEABLE_WAIT_MS);
    for (const p of this.unknown) {
      delete res.skipped[p.number];
      try {
        await this.consider(p, res, true);
      } catch (e) {
        res.skipped[p.number] = "mergeable-unknown";
        throw e;
      }
      if (this.attempts >= this.d.config.maxEnqueuePerRun) {
        res.truncated = true;
        break;
      }
    }
  }

  private async consider(p: PullSummary, res: MergeQueueResult, second = false): Promise<void> {
    const gh = this.d.github;
    const c = this.d.config;
    const skip = (why: Skip) => void (res.skipped[p.number] = why);
    if (p.draft) return skip("draft");
    if (p.base.ref !== c.baseRef) return skip("base");
    if (p.labels.some((l) => HOLD_LABELS.has(l.name))) return skip("held");
    const sha = p.head.sha;
    // The required check, from the pinned App, on this exact head SHA; the newest run decides.
    const runs = (await this.call(() => gh.listCheckRunsForRef(sha, { check_name: c.gateCheckName })))
      .filter((r) => r.name === c.gateCheckName && r.head_sha === sha && r.app?.slug === c.gateAppSlug)
      .sort((a, b) => b.id - a.id);
    const gate = runs[0];
    // Older runs lack an external ID. Never let another PR's newer check clear a hold on a shared SHA.
    if (!gate || (gate.external_id && gate.external_id !== `pr:${p.number}`)) return skip("gate-missing");
    if (gate.status !== "completed") return skip("gate-pending");
    if (gate.conclusion !== "success") return skip("gate-failed");
    const history = await this.call(() => gh.getQueueHistory(p.node_id));
    if (!history) return skip("closed");
    if (history.queued) return skip("queued");
    // A stale green gate must not keep re-enqueuing an ejected PR. Allow one delayed retry for transient CI.
    const passedAt = Date.parse(gate.completed_at ?? "") || 0;
    const removals = history.removed.map(Date.parse).filter((t) => t >= passedAt);
    if (removals.length >= 2) return skip("queue-retry-limit");
    if (removals.length && Date.now() - removals[0]! < QUEUE_RETRY_COOLDOWN_MS) return skip("queue-cooldown");
    const detail = await this.call(() => gh.getPull(p.number));
    if (detail.state !== "open") return skip("closed");
    if (detail.head.sha !== sha) return skip("head-moved");
    if (detail.draft) return skip("draft");
    if (detail.base.ref !== c.baseRef) return skip("base");
    if (detail.labels.some((l) => HOLD_LABELS.has(l.name))) return skip("held");
    if (detail.mergeable === null) {
      if (!second) this.unknown.push(p);
      return skip("mergeable-unknown");
    }
    if (!detail.mergeable || detail.mergeable_state === "dirty") return skip("not-mergeable");
    const files = await this.call(() => gh.listPullFiles(p.number));
    // A partial listing (GitHub stops at 3000 files) could hide a platform path: leave the PR to a human.
    if (detail.changed_files === undefined || files.length < detail.changed_files) return skip("files-incomplete");
    // A rename's old path counts too: moving a file out of a platform path changes that path.
    const paths = files.flatMap((f) => (f.previous_filename ? [f.filename, f.previous_filename] : [f.filename]));
    if (touchesPlatform(paths, this.d.isPlatformPath)) return skip("platform");
    this.attempts++;
    const outcome = await this.call(() => gh.enqueuePullRequest({ pullRequestId: p.node_id, expectedHeadOid: sha }));
    if (outcome === "unprocessable") {
      this.d.log("merge-queue.enqueue-unprocessable", { pr: p.number, head_sha: sha });
      return skip("enqueue-unprocessable");
    }
    res.enqueued.push(p.number);
  }
}

export function makeHandler(deps: MergeQueueDeps) {
  return async (event: MergeQueueEvent) => {
    const r = await new MergeQueue(deps).run(event ?? {});
    deps.log("merge-queue: done", { enqueued: r.enqueued, skipped: r.skipped, calls: r.calls, truncated: r.truncated });
    return r;
  };
}
