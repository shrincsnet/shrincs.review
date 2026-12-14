// Batch building (ADR 5098): one `--no-ff` merge commit per PR on the running tip, second parent = the PR's gated
// head, so GitHub closes each PR as merged when the batch reaches main. A PR that conflicts, adds a path an earlier
// PR in the batch added, or whose net change is not record-only is dropped alone: the rest of the batch is unaffected.
import { classify, parseRawZ, type Scope } from "./scope.ts";
import { commitTree, diffRaw, mergeTree, revParse, type Git, type Identity } from "./git.ts";

export interface Candidate {
  number: number;
  /** The head the gate passed on. The batch uses exactly this commit or drops the PR. */
  headOid: string;
  title: string;
}

export type DropReason = "head-missing" | "head-moved" | "conflict" | "empty" | "not-record-only" | "checks-failed" | "gate-failed";

export interface BatchEntry {
  number: number;
  headOid: string;
  commit: string;
  /** What this PR adds on top of the tip before it. */
  scope: Scope;
}

export interface Batch {
  base: string;
  tip: string;
  entries: BatchEntry[];
  dropped: { number: number; reason: DropReason; detail?: string }[];
  /** The whole batch's diff from base, classified as ci.yml classifies a merge group. */
  scope: Scope;
}

/** The trailer paragraph of the PR head's commit (`Agent:`, `Task:`, `Signed-off-by:`), or "" when it has none. */
export async function headTrailers(git: Git, head: string): Promise<string> {
  const body = (await git(["log", "-1", "--format=%B", head])).stdout.trim();
  const last = body.split(/\n\s*\n/).at(-1)?.trim() ?? "";
  return /^Agent:/m.test(last) && /^Task:/m.test(last) ? last : "";
}

export function mergeMessage(c: Pick<Candidate, "number" | "title">, trailers: string): string {
  const title = c.title.replace(/[\r\n]+/g, " ").trim().slice(0, 200);
  return trailers ? `${title} (#${c.number})\n\n${trailers}\n` : `${title} (#${c.number})\n`;
}

/** The commit the mirror holds for `refs/pull/<n>/head`, or null when it was not fetched. */
async function pullHead(git: Git, n: number): Promise<string | null> {
  try {
    return await revParse(git, `refs/pull/${n}/head`);
  } catch {
    return null;
  }
}

export async function buildBatch(git: Git, base: string, candidates: readonly Candidate[], who: Identity): Promise<Batch> {
  const batch: Batch = { base, tip: base, entries: [], dropped: [], scope: { records: false, graph: false, reason: "empty diff" } };
  for (const c of candidates) {
    const fetched = await pullHead(git, c.number);
    if (fetched === null) {
      batch.dropped.push({ number: c.number, reason: "head-missing" });
      continue;
    }
    // The mirror's ref moved past the gated head: the PR was pushed to. Never merge a head the gate did not see.
    if (fetched !== c.headOid) {
      batch.dropped.push({ number: c.number, reason: "head-moved", detail: fetched });
      continue;
    }
    const tree = await mergeTree(git, batch.tip, c.headOid);
    if (tree === null) {
      batch.dropped.push({ number: c.number, reason: "conflict" });
      continue;
    }
    const tipTree = (await git(["rev-parse", `${batch.tip}^{tree}`])).stdout.trim();
    if (tree === tipTree) {
      batch.dropped.push({ number: c.number, reason: "empty" });
      continue;
    }
    const scope = classify(parseRawZ((await git(["diff-tree", "-r", "-z", "--raw", "--no-renames", tipTree, tree])).stdout));
    if (!scope.records) {
      batch.dropped.push({ number: c.number, reason: "not-record-only", ...(scope.reason ? { detail: scope.reason } : {}) });
      continue;
    }
    const commit = await commitTree(git, tree, [batch.tip, c.headOid], mergeMessage(c, await headTrailers(git, c.headOid)), who);
    batch.entries.push({ number: c.number, headOid: c.headOid, commit, scope });
    batch.tip = commit;
  }
  if (batch.entries.length > 0) batch.scope = classify(parseRawZ(await diffRaw(git, base, batch.tip)));
  return batch;
}
