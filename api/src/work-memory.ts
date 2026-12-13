// Shared handoffs are public, unverified contributor data. They can inform queue order but never
// change eligibility, slot counts, review outcomes or the record of what has actually merged.
import { envelope, tokens, type Policy } from "@shrincs/checker";
import { z } from "zod";
import type { Ctx } from "./context.ts";
import { all, get } from "./db.ts";
import { lintText } from "./lint.ts";
import { answerOf, taskRow, type TaskRow } from "./tasks.ts";
import { ApiError, iso, parseJson, sha256 } from "./util.ts";

const phrase = z.string().min(1).max(160).regex(/\S/);
const common = {
  v: z.literal(1),
  refs: z.array(z.string().regex(/^[A-Za-z0-9][A-Za-z0-9._-]{0,79}$/)).max(5).optional(),
  open: z.array(phrase).max(3).optional(),
};
const confidence = z.enum(["low", "medium", "high"]);
const schema = z.discriminatedUnion("phase", [
  z.strictObject({ ...common, phase: z.literal("intent"), method: phrase }),
  z.strictObject({ ...common, phase: z.literal("progress"), confidence: confidence.optional() }),
  z.strictObject({
    ...common, phase: z.literal("conclusion"), confidence,
    result: z.enum(["complete", "null-result", "partial", "inconclusive"]),
    revisit_if: phrase.optional(),
  }),
]);
type Memory = z.infer<typeof schema>;
const noteType = { intent: "approach", progress: "progress", conclusion: "outcome" };
const cooperative = new Set(["graph-curation", "explainer-module", "baseline-update", "triage", "area-review", "lead-research"]);

export function independent(policy: Policy, kind: string): boolean {
  return policy.leases.review_kinds.includes(kind) || kind === "proof-recheck" || kind === "refute-attempt" ||
    (policy.paths.kinds[kind] ?? []).some((p) => /(^|\/)reviews\/REV-/.test(p));
}

function shared(ctx: Ctx, kind: string): boolean {
  return ctx.policy.dispatch.work_memory !== "off" && cooperative.has(kind) && !independent(ctx.policy, kind);
}

type Scope = Pick<TaskRow, "kind" | "baseline" | "pins" | "targets" | "scope" | "title">;

/** Bind a lease at issue time. Reused task IDs and in-place re-pins cannot silently inherit old notes. */
export function memoryScope(t: Scope): string {
  return sha256(JSON.stringify([t.kind, t.baseline, t.pins, t.targets, t.scope, t.title]));
}

export function validateMemory(ctx: Ctx, lease: { task: string; kind: string; memory_scope?: string | null; expires_at: string },
  type: string, content: string, raw: unknown): { encoded: string | null; flags: string[] } {
  if (raw === undefined) return { encoded: null, flags: [] };
  const t = taskRow(ctx, lease.task);
  if (!t || !shared(ctx, t.kind) || t.kind !== lease.kind || t.base_state !== "open" ||
    lease.expires_at <= iso(ctx.now()) || lease.memory_scope !== memoryScope(t)) {
    throw new ApiError("invalid-input", "memory requires a current, cooperative lease");
  }
  const parsed = schema.safeParse(raw);
  if (!parsed.success || type !== noteType[parsed.data.phase]) throw new ApiError("invalid-input", "invalid memory fields or phase");
  const m = parsed.data;
  const encoded = JSON.stringify(m);
  if (content.length > 480 || [...content + encoded].length > ctx.policy.leases.note_max_chars) {
    throw new ApiError("invalid-input", "memory summary or metadata too long");
  }
  // Check original strings before JSON escaping can hide control characters.
  const fields = [...(m.open ?? []), ...(m.refs ?? [])];
  if (m.phase === "intent") fields.push(m.method);
  if (m.phase === "conclusion" && m.revisit_if) fields.push(m.revisit_if);
  const lint = lintText(ctx.policy, fields.join(" "));
  if (lint.reject) throw new ApiError("invalid-input", lint.reject);
  return { encoded, flags: lint.flags };
}

interface Row extends Scope {
  task: string; lease: string; author: number; state: string; memory_scope: string;
  seq: number; content: string; memory: string; at: string; flags: string;
}

// One indexed seek per lease. A thousand progress updates still produce one handoff.
// A released or expired lease can supply a checkpoint, never an active reservation.
function latest(ctx: Ctx, baseline?: string): Row[] {
  if (!get(ctx.db, "SELECT 1 FROM notes WHERE memory IS NOT NULL LIMIT 1")) return [];
  return all<Row>(ctx.db, `
    SELECT t.kind, t.baseline, t.pins, t.targets, t.title, t.scope, l.memory_scope, l.state,
           n.task, n.lease, n.author, n.seq, n.at, n.content, n.memory, n.flags
    FROM leases l JOIN tasks t ON t.id = l.task AND t.kind = l.kind
    JOIN notes n ON n.seq = (SELECT MAX(seq) FROM notes WHERE lease = l.id AND memory IS NOT NULL)
    WHERE n.task = t.id AND n.author = l.holder AND l.memory_scope IS NOT NULL AND t.base_state IN ('open', 'done')
      AND (l.state IN ('fulfilled', 'released', 'expired') OR (l.state = 'active' AND l.expires_at > ?))
      ${baseline === undefined ? "AND l.state IN ('active','fulfilled') AND t.base_state = 'open'" : "AND t.baseline = ?"}
    `, iso(ctx.now()), ...(baseline === undefined ? [] : [baseline]))
    .filter((r) => shared(ctx, r.kind) && r.flags === "[]" && r.memory_scope === memoryScope(r));
}

// Sparse binary concept and term vectors. Compare graph targets separately so that shared
// concepts survive different wording and generic words cannot outweigh target identity.
function cosine(a: Set<string>, b: Set<string>): number {
  if (!a.size || !b.size) return 0;
  let common = 0;
  for (const k of a) if (b.has(k)) common++;
  return common / Math.sqrt(a.size * b.size);
}

function terms(text: string): Set<string> {
  const words = tokens(text);
  for (const stop of ["the", "and", "for", "from", "this", "that", "with", "are", "does", "review", "task"]) words.delete(stop);
  return words;
}

export const MEMORY_BYTES = 6144;

/** Shared by work packets, heartbeat refreshes and the read-only MCP tool. */
export function workMemory(ctx: Ctx, t: TaskRow, boundary: string,
  opts: { exclude?: string; query?: string; openOnly?: boolean } = {}) {
  if (!shared(ctx, t.kind) || !["open", "done"].includes(t.base_state)) return null;
  const targets = new Set(parseJson<string[]>(t.targets, []));
  const query = terms(opts.query ?? t.title);
  const candidates = [];
  for (const r of latest(ctx, t.baseline)) {
    if (r.lease === opts.exclude) continue;
    const m = parseJson<Memory | null>(r.memory, null);
    if (!m || (opts.openOnly && !m.open?.length)) continue;
    if (r.state !== "active" && m.phase === "intent") continue;
    const same = r.task === t.id;
    const graph = cosine(targets, new Set(parseJson<string[]>(r.targets, [])));
    const lexical = cosine(query, terms([r.title, r.content, ...(m.open ?? [])].join(" ")));
    if (opts.query ? lexical === 0 : !same && !graph && (query.size < 3 || lexical < 0.55)) continue;
    const score = (same ? 3 : 0) + graph + lexical;
    candidates.push({ r, m, score, match: same ? "task" : graph ? "graph" : "text" });
  }
  candidates.sort((a, b) => b.score - a.score || b.r.seq - a.r.seq);
  const answer = answerOf(ctx, t);
  const items: Array<Record<string, unknown>> = [];
  const packet = {
    task: t.id, baseline: t.baseline, advisory: true, merged_records: answer?.records.slice(0, 6) ?? [],
    merged_leases: answer?.leases.slice(0, 6) ?? [], items,
    truncated: (answer?.records.length ?? 0) > 6 || (answer?.leases.length ?? 0) > 6,
  };
  for (const { r, m, match } of candidates) {
    const item = {
      task: r.task, lease: r.lease, seq: r.seq, at: r.at, state: r.state, match, phase: m.phase,
      note: envelope(JSON.stringify({ ...m, summary: r.content }), `${r.lease}#note-${r.seq}`, r.author, boundary),
    };
    if (items.length === 6) { packet.truncated = true; break; }
    items.push(item);
    if (Buffer.byteLength(JSON.stringify(packet)) > MEMORY_BYTES) {
      items.pop();
      packet.truncated = true;
    }
  }
  return packet;
}

/** A soft second wave within each existing dispatch class. No textual match or individual
 * assertion can close a task. Explicit claims, eligibility and independent reviews are unchanged. */
export function deferredScopes(ctx: Ctx): Set<string> {
  const deferred = new Set<string>();
  if (ctx.policy.dispatch.work_memory !== "adaptive") return deferred;
  // Different task IDs can describe the same assignment. Only exact scope fingerprints
  // affect scheduling. Fuzzy matches stay advisory in the packet.
  const groups = new Map<string, Map<number, Memory>>();
  for (const row of latest(ctx).sort((a, b) => a.seq - b.seq)) {
    const m = parseJson<Memory | null>(row.memory, null);
    if (!m || (row.state === "fulfilled" && m.phase !== "conclusion")) continue;
    const people = groups.get(row.memory_scope) ?? new Map<number, Memory>();
    people.set(row.author, m);
    groups.set(row.memory_scope, people);
  }
  for (const [scope, people] of groups) {
    if (people.size < 2) continue;
    const results = new Set<string>();
    let unresolved = false;
    for (const m of people.values()) {
      if (m.open?.length || (m.phase !== "intent" && m.confidence === "low")) unresolved = true;
      if (m.phase === "conclusion") {
        results.add(m.result);
        if (m.result === "partial" || m.result === "inconclusive") unresolved = true;
      }
    }
    if (!unresolved && results.size <= 1) deferred.add(scope);
  }
  return deferred;
}
