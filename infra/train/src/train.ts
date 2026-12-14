// The merge-train cycle (ADR 5098). One cycle: refresh candidates, honour the hold rule, build a batch of up to
// `maxBatch` eligible record PRs on the mirror, run the record-group checks once on the combined tree (dropping
// culprits, bisecting when the output names none), re-read every head, then push main once (live) or record what
// would have been pushed (dry-run). GitHub's queue keeps platform PRs; while it has entries the train holds, because a
// push that bypasses the queue restarts every merge group (merge-queue runbook 3.1).
import { existsSync, mkdirSync } from "node:fs";
import { join } from "node:path";
import { buildBatch, type Batch, type Candidate } from "./batch.ts";
import { evaluate, OPEN_PRS_QUERY, pullsByNumberQuery, type GqlPull, type Verdict } from "./candidates.ts";
import { failingRecordPaths, type StepResult } from "./checks.ts";
import { gitIn, isAncestor, revParse, type Git, type Identity } from "./git.ts";
import type { GitHub } from "./github.ts";

export type Mode = "dry-run" | "live";

export interface TrainConfig {
  mode: Mode;
  owner: string;
  name: string;
  base: string;
  mirrorDir: string;
  workDir: string;
  maxBatch: number;
  identity: Omit<Identity, "when">;
  /** The remote the mirror fetches from and pushes to; default https://github.com/<owner>/<name>.git (tests use a path). */
  remoteUrl?: string;
  /** dry-run only: build and check a batch even while GitHub's queue has entries (nothing is pushed). */
  ignoreHoldInDryRun?: boolean;
}

/** Runs the record-group checks on a materialized batch tree. The checker (no network) in production. */
export type CheckRunner = (batch: Batch) => Promise<{ ok: boolean; steps: StepResult[] }>;

/** The merge-group gate for the batch's PRs (hygiene's train.verdict). Missing = local dry run only. */
export type VerdictFn = (prs: { number: number; head_sha: string }[], batchId: string) => Promise<Map<number, { conclusion: "success" | "failure" | "unavailable"; reasons: string[] }>>;

export interface CycleReport {
  at: string;
  held?: string;
  candidates: number;
  batch?: { base: string; tip: string; prs: number[]; dropped: Batch["dropped"]; checks: { name: string; ok: boolean; ms: number }[]; rebuilds: number; verdict?: "passed" | "skipped-local" | { failed: number[]; unavailable: number[] } };
  /** live: the push happened. dry-run: what would have been pushed. */
  pushed?: { tip: string; prs: number[]; dryRun: boolean };
  ms: { fetch: number; build: number; checks: number; verify: number; verdict: number; push: number; total: number };
  graphqlPoints: number;
}

export interface StateSink {
  report(r: CycleReport): Promise<void>;
  prState(n: number, state: "pending" | "merged" | "would-merge" | "dropped", detail: Record<string, unknown>): Promise<void>;
}

const HOLD_QUERY = `query($owner: String!, $name: String!, $base: String!) {
  rateLimit { cost remaining resetAt }
  repository(owner: $owner, name: $name) { mergeQueue(branch: $base) { entries(first: 1) { totalCount } } }
}`;

export class Train {
  readonly git: Git;
  private readonly eligible = new Map<number, Extract<Verdict, { ok: true }>>();
  private readonly skips = new Map<number, Extract<Verdict, { ok: false }>>();
  /** dry-run: PRs already reported as would-merge are left out of later batches until they leave the open list. */
  private readonly reported = new Set<number>();
  private scanCheckpoint = "";
  /** PRs hygiene refused, keyed to the head and gate it refused: retried only once either changes. */
  private readonly refused = new Map<number, string>();

  constructor(readonly cfg: TrainConfig, private readonly gh: GitHub, private readonly checks: CheckRunner, private readonly state: StateSink,
    private readonly verdict?: VerdictFn, private readonly now: () => Date = () => new Date()) {
    this.git = gitIn(cfg.mirrorDir);
    if (cfg.mode === "live" && !verdict) throw new Error("live mode needs the hygiene verdict");
  }

  async ensureMirror(): Promise<void> {
    if (existsSync(join(this.cfg.mirrorDir, "HEAD"))) return;
    mkdirSync(this.cfg.mirrorDir, { recursive: true });
    await this.git(["init", "--bare", "-q"]);
    await this.git(["remote", "add", "origin", this.cfg.remoteUrl ?? `https://github.com/${this.cfg.owner}/${this.cfg.name}.git`]);
    await this.git(["config", "gc.auto", "0"]);
  }

  private apply(p: GqlPull): void {
    const v = evaluate(p, this.cfg.base);
    if (v.ok) {
      this.eligible.set(p.number, v);
      this.skips.delete(p.number);
    } else {
      this.eligible.delete(p.number);
      this.skips.set(p.number, v);
      if (v.skip === "closed") this.reported.delete(p.number);
    }
  }

  /** Open PRs updated since the last scan (all of them the first time). */
  async scan(): Promise<number> {
    let after: string | null = null;
    let newest = "";
    let seen = 0;
    for (;;) {
      const data: { repository: { pullRequests: { pageInfo: { hasNextPage: boolean; endCursor: string }; nodes: GqlPull[] } } } =
        await this.gh.graphql(OPEN_PRS_QUERY, { owner: this.cfg.owner, name: this.cfg.name, base: this.cfg.base, after });
      const page = data.repository.pullRequests;
      let stop = false;
      for (const p of page.nodes) {
        if (!newest) newest = p.updatedAt;
        if (this.scanCheckpoint && p.updatedAt < this.scanCheckpoint) {
          stop = true;
          break;
        }
        this.apply(p);
        seen++;
      }
      if (stop || !page.pageInfo.hasNextPage) break;
      after = page.pageInfo.endCursor;
    }
    if (newest) this.scanCheckpoint = newest;
    return seen;
  }

  /** Re-read named PRs (webhook wake-ups, and the pre-push check). */
  async refresh(numbers: readonly number[]): Promise<Map<number, GqlPull>> {
    const out = new Map<number, GqlPull>();
    for (let i = 0; i < numbers.length; i += 50) {
      const chunk = numbers.slice(i, i + 50);
      const data = await this.gh.graphql<{ repository: Record<string, GqlPull | null> }>(pullsByNumberQuery(chunk), { owner: this.cfg.owner, name: this.cfg.name });
      for (const n of chunk) {
        const p = data.repository[`p${n}`];
        if (!p) continue;
        this.apply(p);
        out.set(n, p);
      }
    }
    return out;
  }

  /** GitHub's queue has entries: a push now would restart them all. */
  async holdReason(): Promise<string | undefined> {
    const d = await this.gh.graphql<{ repository: { mergeQueue: { entries: { totalCount: number } } | null } }>(HOLD_QUERY, { owner: this.cfg.owner, name: this.cfg.name, base: this.cfg.base });
    const n = d.repository.mergeQueue?.entries.totalCount ?? 0;
    return n > 0 ? `github-queue-has-${n}-entries` : undefined;
  }

  /** Oldest gate first: the PR that has waited longest goes first. */
  pick(): Candidate[] {
    return [...this.eligible.values()]
      .filter((v) => !(this.cfg.mode === "dry-run" && this.reported.has(v.number)))
      .filter((v) => this.refused.get(v.number) !== `${v.headOid}@${v.gateAt}`)
      .sort((a, b) => a.gateAt.localeCompare(b.gateAt) || a.number - b.number)
      .slice(0, this.cfg.maxBatch)
      .map((v) => ({ number: v.number, headOid: v.headOid, title: v.title }));
  }

  private async fetch(prs: readonly number[]): Promise<string> {
    const refspecs = [`+refs/heads/${this.cfg.base}:refs/heads/${this.cfg.base}`, ...prs.map((n) => `+refs/pull/${n}/head:refs/pull/${n}/head`)];
    await this.git(["fetch", "--quiet", "--no-tags", "--prune", "origin", ...refspecs], { env: await this.gh.gitEnv() });
    return revParse(this.git, `refs/heads/${this.cfg.base}`);
  }

  /** Build and check; drop culprits named in the failing output, else bisect. Returns the batch that passed, if any. */
  private async buildChecked(base: string, cands: Candidate[], when: number, report: NonNullable<CycleReport["batch"]>, ms: CycleReport["ms"]): Promise<Batch | undefined> {
    let pool = cands;
    for (let round = 0; pool.length > 0 && round < 12; round++) {
      let t = Date.now();
      const batch = await buildBatch(this.git, base, pool, { ...this.cfg.identity, when });
      ms.build += Date.now() - t;
      report.dropped.push(...batch.dropped);
      if (batch.entries.length === 0) return undefined;
      if (!batch.scope.records) {
        // Each entry is record-only, so the combined diff is too; anything else is a bug: stop rather than guess.
        throw new Error(`batch scope is not record-only: ${batch.scope.reason}`);
      }
      t = Date.now();
      const result = await this.checks(batch);
      ms.checks += Date.now() - t;
      report.checks = result.steps.map((s) => ({ name: s.name, ok: s.ok, ms: s.ms }));
      if (result.ok) return batch;
      report.rebuilds++;
      const added = await this.addedPaths(batch);
      const tail = result.steps.filter((s) => !s.ok).map((s) => s.tail).join("\n");
      const named = new Set(failingRecordPaths(tail, [...added.keys()]).map((p) => added.get(p)!));
      const entries = batch.entries.map((e) => e.number);
      if (named.size > 0) {
        for (const n of named) report.dropped.push({ number: n, reason: "checks-failed", detail: "failed the record-group checks" });
        pool = pool.filter((c) => entries.includes(c.number) && !named.has(c.number));
      } else if (entries.length === 1) {
        report.dropped.push({ number: entries[0]!, reason: "checks-failed", detail: "failed the record-group checks" });
        return undefined;
      } else {
        // Nothing named: keep the older half; the rest waits for the next cycle.
        pool = pool.filter((c) => entries.includes(c.number)).slice(0, Math.ceil(entries.length / 2));
      }
    }
    return undefined;
  }

  /** Path → PR number for every file a batch entry adds. */
  private async addedPaths(batch: Batch): Promise<Map<string, number>> {
    const out = new Map<string, number>();
    let prev = batch.base;
    for (const e of batch.entries) {
      const names = (await this.git(["diff", "--name-only", "-z", prev, e.commit])).stdout.split("\0").filter(Boolean);
      for (const n of names) out.set(n, e.number);
      prev = e.commit;
    }
    return out;
  }

  async cycle(): Promise<CycleReport> {
    const t0 = Date.now();
    const points0 = this.gh.spent;
    const ms = { fetch: 0, build: 0, checks: 0, verify: 0, verdict: 0, push: 0, total: 0 };
    const report: CycleReport = { at: this.now().toISOString(), candidates: 0, ms, graphqlPoints: 0 };
    const finish = async () => {
      ms.total = Date.now() - t0;
      report.graphqlPoints = this.gh.spent - points0;
      await this.state.report(report);
      return report;
    };
    await this.scan();
    const cands = this.pick();
    report.candidates = cands.length;
    if (cands.length === 0) return finish();
    const held = await this.holdReason();
    if (held && this.cfg.mode === "dry-run" && this.cfg.ignoreHoldInDryRun) report.held = `${held} (ignored: dry-run)`;
    else if (held) {
      report.held = held;
      return finish();
    }
    let t = Date.now();
    const base = await this.fetch(cands.map((c) => c.number));
    ms.fetch = Date.now() - t;
    // A fixed commit time per cycle: rebuilding the same PRs on the same base gives the same commits.
    const when = Math.floor(this.now().getTime() / 1000);
    const b: NonNullable<CycleReport["batch"]> = { base, tip: base, prs: [], dropped: [], checks: [], rebuilds: 0 };
    report.batch = b;
    const batch = await this.buildChecked(base, cands, when, b, ms);
    for (const d of b.dropped) await this.state.prState(d.number, "dropped", { reason: d.reason, ...(d.detail ? { detail: d.detail } : {}) });
    if (!batch) return finish();
    b.tip = batch.tip;
    b.prs = batch.entries.map((e) => e.number);

    // Re-read every head just before the push: a PR pushed to, closed, held or whose gate turned red since the
    // batch was built is left out by rebuilding without it in the next cycle (never pushed with a stale head).
    t = Date.now();
    const live = await this.refresh(b.prs);
    ms.verify = Date.now() - t;
    const stale = batch.entries.filter((e) => {
      const v = this.eligible.get(e.number);
      return !live.has(e.number) || !v || v.headOid !== e.headOid;
    });
    if (stale.length) {
      for (const e of stale) b.dropped.push({ number: e.number, reason: "head-moved", detail: "changed before the push" });
      return finish();
    }

    // The merge-group gate for every PR in the batch (lease, approvals, tier, form), as GitHub's queue gets it today.
    if (this.verdict) {
      t = Date.now();
      const v = await this.verdict(batch.entries.map((e) => ({ number: e.number, head_sha: e.headOid })), `train-${batch.tip.slice(0, 12)}`);
      ms.verdict = Date.now() - t;
      const failed = batch.entries.filter((e) => v.get(e.number)?.conclusion === "failure").map((e) => e.number);
      const unavailable = batch.entries.filter((e) => !v.has(e.number) || v.get(e.number)!.conclusion === "unavailable").map((e) => e.number);
      if (failed.length || unavailable.length) {
        b.verdict = { failed, unavailable };
        for (const n of failed) {
          const ok = this.eligible.get(n);
          if (ok) this.refused.set(n, `${ok.headOid}@${ok.gateAt}`);
          b.dropped.push({ number: n, reason: "gate-failed", detail: `merge-group gate: ${(v.get(n)?.reasons ?? []).join(",")}` });
          await this.state.prState(n, "dropped", { reason: "gate", reasons: v.get(n)?.reasons ?? [] });
        }
        // Rebuild without them next cycle: the pushed tree must be exactly the tree the checks passed.
        return finish();
      }
      b.verdict = "passed";
    } else b.verdict = "skipped-local";

    t = Date.now();
    if (this.cfg.mode === "live") {
      // Fast-forward only: Ruleset M refuses anything else, and a moved main makes this fail safely.
      await this.git(["push", "--quiet", "--porcelain", "origin", `${batch.tip}:refs/heads/${this.cfg.base}`], { env: await this.gh.gitEnv() });
      if (!(await isAncestor(this.git, base, batch.tip))) throw new Error("pushed tip does not descend from base");
      for (const e of batch.entries) await this.state.prState(e.number, "merged", { commit: e.commit, tip: batch.tip });
    } else {
      for (const e of batch.entries) {
        this.reported.add(e.number);
        await this.state.prState(e.number, "would-merge", { commit: e.commit, tip: batch.tip, at: report.at });
      }
    }
    ms.push = Date.now() - t;
    report.pushed = { tip: batch.tip, prs: b.prs, dryRun: this.cfg.mode !== "live" };
    return finish();
  }

  /** Why each open PR is not eligible, counted (the dry-run report and the status API). */
  skipCounts(): Record<string, number> {
    const c: Record<string, number> = {};
    for (const v of this.skips.values()) c[v.skip] = (c[v.skip] ?? 0) + 1;
    return c;
  }

  /** The latest verdict per open PR the train has seen (status API). */
  *verdicts(): IterableIterator<[number, Verdict]> {
    yield* this.eligible;
    yield* this.skips;
  }

  get eligibleCount(): number {
    return this.eligible.size;
  }
}
