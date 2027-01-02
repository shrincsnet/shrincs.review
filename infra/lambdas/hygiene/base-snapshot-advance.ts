// Advancing an older base snapshot (2027-01-02, behind HYGIENE_BASE_SNAPSHOT_ADVANCE_MODE, off by default).
//
// A stored snapshot (base-snapshots.ts) serves one commit. On 2027-01-01/02 the exact commit had one for 23% of full
// reloads, while some snapshot under an hour old existed for 68%. So a cold load without its own snapshot restores the
// newest one and brings it to the commit it needs:
//   - The repo snapshot is built by the real loader over the target's checkout, which is already downloaded, with the
//     restored records as its cache. Unchanged records are reused and only changed ones are parsed, so the result is
//     what a full build gives, and the changed paths come from the content digests. No GitHub call, either direction.
//   - The validation index is advanced over those paths by `advanceBaseValidationIndex`, as a warm instance does.
//
// An advanced index holds the same facts as a built one in another layout (map order, appended follow-up owners,
// tombstones), so `surveyGraph`'s digest cannot compare them. `canonicalDigest` hashes what the state means, section by
// section, and a dedicated invocation compares an advanced base with the target's own stored snapshot.
import { createHash } from "node:crypto";
import { advanceBaseValidationIndex, type BaseValidationIndex } from "../../../checker/src/base-validation-index.ts";
import { canonicalFollowUpBaseIndex, followUpRateEnvKeyFor } from "../../../checker/src/follow-ups.ts";
import type { LeanRecordCache, LeanRecordTable, TextSpool } from "../../../checker/src/lean-records.ts";
import type { RecordCheckout } from "../../../checker/src/loader.ts";
import type { RecordFile } from "../../../checker/src/model.ts";
import type { Policy } from "../../../checker/src/policy.ts";
import { RecordCache } from "../../../checker/src/record-cache.ts";
import { buildRepoSnapshot, type RepoSnapshot } from "../../../checker/src/repo-snapshot.ts";
import { validateContent } from "../../../checker/src/validate.ts";
import { BaseSnapshotError, WALK_CHECK_EVERY, snapshotFailureReason } from "./base-snapshots.ts";

// ---------------------------------------------------------------- advance

export interface AdvanceLimits {
  readonly maxDelta: number;
  /** Called now and then while loading and before the index is advanced; may throw to stop. */
  readonly checkpoint?: () => void;
}

export interface AdvancedBase {
  readonly snapshot: RepoSnapshot;
  readonly baseIndex: BaseValidationIndex;
  /** Record paths added or changed, and paths the target no longer loads. */
  readonly changed: ReadonlySet<string>;
  readonly deleted: ReadonlySet<string>;
  readonly loadMs: number;
  readonly indexMs: number;
}

const CHECK_EVERY_RECORDS = 4096;
const STOPPED = new Error("advance stopped");

/**
 * Passes a load through to `inner` and notes every path it adds or changes. The loader turns any error from a record
 * into a parse issue, so a stop is remembered here and thrown by the caller; later records are refused unread.
 */
class TrackingCache extends RecordCache {
  readonly changed = new Set<string>();
  stopped: { error: unknown } | undefined;
  private seen = 0;

  constructor(private readonly inner: LeanRecordCache, private readonly limits: AdvanceLimits) {
    super();
  }

  override beginLoad(): void {
    this.inner.beginLoad();
  }

  override endLoad(): void {
    if (!this.stopped) this.inner.endLoad();
  }

  private track<F>(path: string, read: () => RecordFile<F>): RecordFile<F> {
    if (this.stopped) throw STOPPED;
    const before = this.inner.stats.misses;
    try {
      if (++this.seen % CHECK_EVERY_RECORDS === 0) this.limits.checkpoint?.();
    } catch (error) {
      this.stopped = { error };
      throw STOPPED;
    }
    try {
      return read();
    } finally {
      if (this.inner.stats.misses !== before) {
        this.changed.add(path);
        if (this.changed.size > this.limits.maxDelta) this.stopped = { error: new BaseSnapshotError("delta-too-large") };
      }
    }
  }

  override record<F>(path: string, text: string, parse: () => RecordFile<F>): RecordFile<F> {
    return this.track(path, () => this.inner.record(path, text, parse));
  }

  recordBytes<F>(path: string, bytes: Uint8Array, parse: () => { data: F; body: Uint8Array }): RecordFile<F> {
    return this.track(path, () => this.inner.recordBytes(path, bytes, parse));
  }
}

/**
 * Brings a restored base, whose records `records` has adopted, to the tree in `files`. `root` must be the root the
 * base was restored with. Throws BaseSnapshotError("delta-too-large") past `limits.maxDelta`, or what `checkpoint`
 * throws; `records` then still holds valid, content-addressed records. After any other error the caller clears it.
 *
 * Only record paths go into the delta: the index reads nothing else through it. Governance, campaigns, the current
 * baseline and evidence come from the loader, and the index recomputes what depends on them on every advance.
 */
export function advanceRestoredBase(
  base: { snapshot: RepoSnapshot; baseIndex: BaseValidationIndex; table: Pick<LeanRecordTable, "paths"> },
  root: string,
  files: RecordCheckout,
  records: LeanRecordCache,
  policy: Policy,
  limits: AdvanceLimits,
): AdvancedBase {
  if (base.snapshot.root !== root) throw new BaseSnapshotError("root-mismatch");
  const t0 = performance.now();
  const tracker = new TrackingCache(records, limits);
  const snapshot = buildRepoSnapshot(root, files, tracker);
  if (tracker.stopped) throw tracker.stopped.error;
  const changed = tracker.changed;
  const deleted = new Set<string>();
  for (const p of base.table.paths) if (!records.has(p)) deleted.add(p);
  if (changed.size + deleted.size > limits.maxDelta) throw new BaseSnapshotError("delta-too-large");
  const t1 = performance.now();
  limits.checkpoint?.();
  // Advanced even when no record changed: the rate-limit cache follows governance.
  const baseIndex = advanceBaseValidationIndex(base.baseIndex, base.snapshot.repo, snapshot.repo, { addedOrModified: changed, deleted }, policy);
  return { snapshot, baseIndex, changed, deleted, loadMs: t1 - t0, indexMs: performance.now() - t1 };
}

// ---------------------------------------------------------------- canonical digest

/** 128-bit non-cryptographic hash in four 32-bit lanes. Both sides of a comparison are computed by this process. */
class Lanes {
  a = 0x9e3779b9 | 0;
  b = 0x85ebca6b | 0;
  c = 0xc2b2ae35 | 0;
  d = 0x27d4eb2f | 0;

  word(x: number): void {
    let a = Math.imul(this.a ^ x, 0x85ebca6b);
    a = (a << 13) | (a >>> 19);
    let b = Math.imul(this.b ^ a, 0xc2b2ae35);
    b = (b << 11) | (b >>> 21);
    let c = Math.imul(this.c ^ b ^ x, 0x27d4eb2f);
    c = (c << 15) | (c >>> 17);
    let d = Math.imul((this.d + x) ^ c, 0x165667b1);
    d = (d << 7) | (d >>> 25);
    this.a = a;
    this.b = b;
    this.c = c;
    this.d = d;
  }

  str(s: string): void {
    const n = s.length;
    this.word(n);
    let i = 0;
    for (; i + 1 < n; i += 2) this.word(s.charCodeAt(i) | (s.charCodeAt(i + 1) << 16));
    if (i < n) this.word(s.charCodeAt(i));
  }

  bytes(v: Uint8Array): void {
    const n = v.length;
    this.word(n);
    let i = 0;
    for (; i + 3 < n; i += 4) this.word(v[i]! | (v[i + 1]! << 8) | (v[i + 2]! << 16) | (v[i + 3]! << 24));
    for (; i < n; i++) this.word(v[i]!);
  }

  reset(): void {
    this.a = 0x9e3779b9 | 0;
    this.b = 0x85ebca6b | 0;
    this.c = 0xc2b2ae35 | 0;
    this.d = 0x27d4eb2f | 0;
  }

  finish(): void {
    for (let r = 0; r < 2; r++) {
      this.a = fmix(this.a ^ this.d);
      this.b = fmix(this.b ^ this.a);
      this.c = fmix(this.c ^ this.b);
      this.d = fmix(this.d ^ this.c);
    }
  }

  hex(): string {
    this.finish();
    return [this.a, this.b, this.c, this.d].map((x) => (x >>> 0).toString(16).padStart(8, "0")).join("");
  }
}

function fmix(x: number): number {
  x = Math.imul(x ^ (x >>> 16), 0x85ebca6b);
  x = Math.imul(x ^ (x >>> 13), 0xc2b2ae35);
  return x ^ (x >>> 16);
}

const Tag = { Str: 1, Num: 2, True: 3, False: 4, Undef: 5, Null: 6, Big: 7, Arr: 8, Map: 9, Set: 10, View: 11, Obj: 12, Ref: 13, End: 14 } as const;
const MAX_DEPTH = 200;

/** Hashes values by content: object keys sorted, Map and Set entries in any order, arrays in order. */
class CanonicalHasher {
  readonly h = new Lanes();
  /** Objects hashed once already (records and their data): offset of their four lanes in `known`. */
  readonly refs = new Map<object, number>();
  known = new Int32Array(0);
  private readonly num = new Float64Array(1);
  private readonly numWords = new Int32Array(this.num.buffer);
  private visited = 0;

  constructor(private readonly root: string, private readonly checkpoint?: () => void) {}

  digest(v: unknown): string {
    this.h.reset();
    this.value(v, 0);
    return this.h.hex();
  }

  value(v: unknown, depth: number): void {
    const h = this.h;
    switch (typeof v) {
      case "string":
        h.word(Tag.Str);
        h.str(this.root !== "" && v.includes(this.root) ? v.split(this.root).join("\u0000ROOT\u0000") : v);
        return;
      case "number":
        h.word(Tag.Num);
        this.num[0] = v === 0 ? 0 : v;
        h.word(this.numWords[0]!);
        h.word(this.numWords[1]!);
        return;
      case "boolean":
        h.word(v ? Tag.True : Tag.False);
        return;
      case "undefined":
        h.word(Tag.Undef);
        return;
      case "bigint":
        h.word(Tag.Big);
        h.str(String(v));
        return;
      case "symbol":
      case "function":
        throw new BaseSnapshotError("unsupported-graph", typeof v);
    }
    if (v === null) {
      h.word(Tag.Null);
      return;
    }
    if (this.checkpoint && ++this.visited >= WALK_CHECK_EVERY) {
      this.visited = 0;
      this.checkpoint();
    }
    const obj = v as object;
    const ref = this.refs.get(obj);
    if (ref !== undefined) {
      h.word(Tag.Ref);
      for (let i = 0; i < 4; i++) h.word(this.known[ref + i]!);
      return;
    }
    if (depth > MAX_DEPTH) throw new BaseSnapshotError("unsupported-graph", "depth");
    const next = depth + 1;
    if (Array.isArray(obj)) {
      h.word(Tag.Arr);
      h.word(obj.length);
      for (let i = 0; i < obj.length; i++) this.value(obj[i], next);
    } else if (obj instanceof Map) {
      this.unordered(Tag.Map, obj.size, obj.entries(), next);
    } else if (obj instanceof Set) {
      this.unordered(Tag.Set, obj.size, obj.values(), next);
    } else if (ArrayBuffer.isView(obj)) {
      h.word(Tag.View);
      h.str(Object.prototype.toString.call(obj));
      h.bytes(new Uint8Array(obj.buffer, obj.byteOffset, obj.byteLength));
    } else {
      const proto = Object.getPrototypeOf(obj) as object | null;
      if (proto !== Object.prototype && proto !== null) throw new BaseSnapshotError("unsupported-graph", "class");
      h.word(Tag.Obj);
      const rec = obj as Record<string, unknown>;
      // Own names include the hidden ones (`FindingBundle.witnessRaw`).
      for (const k of Object.getOwnPropertyNames(obj).sort()) {
        h.str(k);
        this.value(rec[k], next);
      }
    }
    h.word(Tag.End);
  }

  /** Each entry is hashed on its own and the results are summed, so the order of entries does not matter. */
  private unordered(tag: number, size: number, items: Iterable<unknown>, depth: number): void {
    const h = this.h;
    h.word(tag);
    h.word(size);
    const a0 = h.a, b0 = h.b, c0 = h.c, d0 = h.d;
    let a = 0, b = 0, c = 0, d = 0;
    for (const item of items) {
      h.reset();
      if (tag === Tag.Map) {
        const [k, x] = item as [unknown, unknown];
        this.value(k, depth);
        this.value(x, depth);
      } else this.value(item, depth);
      h.finish();
      a = (a + h.a) | 0;
      b = (b + h.b) | 0;
      c = (c ^ h.c) | 0;
      d = (d + h.d) | 0;
    }
    h.a = a0; h.b = b0; h.c = c0; h.d = d0;
    h.word(a); h.word(b); h.word(c); h.word(d);
  }
}

/** Canonical digest of one value (tests). */
export function canonicalValueDigest(v: unknown, root = ""): string {
  return new CanonicalHasher(root).digest(v);
}

export interface BaseState {
  readonly snapshot: RepoSnapshot;
  readonly baseIndex: BaseValidationIndex;
  readonly table: Omit<LeanRecordTable, "spool">;
  readonly spool: TextSpool;
}

export interface CanonicalDigest {
  /** Digest per section, named after the field it covers. */
  readonly sections: Record<string, string>;
  /** Whether the cached rate-limit issues were computed under this policy. */
  readonly rateCurrent: boolean;
}

export const RATE_SECTION = "followUps.rate";

/**
 * Digest of a base's content, independent of whether it was built or advanced and of its checkout root. Each record
 * is hashed once, body bytes included, and stands for that hash wherever the state refers to it.
 */
export function canonicalDigest(state: BaseState, policy: Policy, checkpoint?: () => void): CanonicalDigest {
  const { snapshot, baseIndex, table, spool } = state;
  const hasher = new CanonicalHasher(snapshot.root, checkpoint);
  const n = table.paths.length;
  hasher.known = new Int32Array(n * 8);
  const entries = new Map<string, unknown>();
  let buf = Buffer.allocUnsafe(1 << 16);
  const keep = (o: unknown, at: number) => {
    const h = hasher.h;
    h.finish();
    hasher.known.set([h.a, h.b, h.c, h.d], at);
    if (o !== null && typeof o === "object") hasher.refs.set(o, at);
  };
  // In spool order, so bodies are read front to back.
  const order = Array.from({ length: n }, (_, i) => i).sort((x, y) => table.at[x]! - table.at[y]!);
  for (const i of order) {
    const rec = table.recs[i];
    const h = hasher.h;
    if (rec) {
      h.reset();
      hasher.value(rec.data, 0);
      keep(rec.data, i * 8);
      const len = table.length[i]!;
      if (len > buf.length) buf = Buffer.allocUnsafe(len);
      if (len > 0) spool.readInto(table.at[i]!, len, buf);
      h.reset();
      hasher.value(rec.path, 0);
      hasher.value(rec.data, 0);
      h.bytes(buf.subarray(0, len));
      keep(rec, i * 8 + 4);
    }
    entries.set(table.paths[i]!, [table.digests[i], rec ?? null, table.errors[i] ?? null]);
  }
  const sections: Record<string, string> = { records: hasher.digest(entries) };
  for (const [k, v] of Object.entries(snapshot.repo)) if (k !== "root") sections[`repo.${k}`] = hasher.digest(v);
  for (const [k, v] of Object.entries(snapshot)) if (k !== "root" && k !== "repo") sections[`snapshot.${k}`] = hasher.digest(v);
  for (const [k, v] of Object.entries(baseIndex)) if (k !== "followUps") sections[`index.${k}`] = hasher.digest(v);
  for (const [k, v] of Object.entries(canonicalFollowUpBaseIndex(baseIndex.followUps))) sections[`followUps.${k}`] = hasher.digest(v);
  return { sections, rateCurrent: baseIndex.followUps.rateEnvKey === followUpRateEnvKeyFor(snapshot.repo, policy) };
}

/**
 * Sections in which `advanced` differs from `reference`. An advance recomputes the cached rate-limit issues under the
 * current policy, so they count unless the reference was stored under another one.
 */
export function differingSections(advanced: CanonicalDigest, reference: CanonicalDigest): string[] {
  const names = new Set([...Object.keys(advanced.sections), ...Object.keys(reference.sections)]);
  if (!reference.rateCurrent) names.delete(RATE_SECTION);
  return [...names].filter((k) => advanced.sections[k] !== reference.sections[k]).sort();
}

/** Most changed paths whose scoped validation a comparison runs. */
export const PROBE_PATHS = 100;

/** Up to PROBE_PATHS of `paths`, spread evenly over their sorted order so that every kind of record is likely in. */
export function probePaths(paths: Iterable<string>): string[] {
  const all = [...paths].sort();
  if (all.length <= PROBE_PATHS) return all;
  return Array.from({ length: PROBE_PATHS }, (_, i) => all[Math.floor((i * all.length) / PROBE_PATHS)]!);
}

/**
 * Digest of the issues a scoped validation of `paths` reports through the state's index, as the gate runs it. It
 * covers what a content digest cannot: anything that depends on the layout. An error is digested by its reason, with
 * `issues` -1.
 */
export function probeDigest(state: Pick<BaseState, "snapshot" | "baseIndex">, policy: Policy, paths: readonly string[], day: string): { digest: string; issues: number } {
  const scope = new Set(paths);
  let out: unknown;
  let count = -1;
  try {
    const issues = validateContent(state.snapshot.repo, policy, {
      submissionDate: day,
      now: new Date(`${day}T00:00:00Z`),
      onlyPaths: scope,
      baseIndex: state.baseIndex,
      deltaPaths: scope,
    });
    count = issues.length;
    out = issues;
  } catch (e) {
    out = { error: snapshotFailureReason(e) };
  }
  return { digest: createHash("sha256").update(JSON.stringify(out).split(state.snapshot.root).join("ROOT")).digest("hex"), issues: count };
}
