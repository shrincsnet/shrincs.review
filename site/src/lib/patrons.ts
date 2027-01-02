// Corpus-derived Patron attribution helpers (ADR 5101): mirrors `rust-api/src/http_patrons.rs` 1:1
// so build-time static tables, `<PatronBadge />`, and live `/api/v1/patrons` JSON share one contract.
import type { FindingBundle, RepoContent } from "@shrincs/checker";

export const PATRON_BOT_ID = 371287061;
export const PATRON_BOT_LOGIN = "shrincs-patron-bot[bot]";

/**
 * Closed-preview launch gate: keep false while maintainers run private real-money burn-in tests
 * (hides public site CTAs, sets `noindex` on `/patrons/`, and locks checkout UI behind `?preview=1` +
 * `X-Patron-Preview-Key`). Flip to `true` when public Bitcoin & Lightning sponsorship is greenlit.
 */
export const PUBLIC_PATRONS_OPEN = false;

export const ELIGIBLE_PATRON_TASK_KINDS = [
  "area-review",
  "crosstest-vectors",
  "crosstest-adapter",
  "lead-research",
  "proof-new",
  "proof-recheck",
] as const;

export const CONSTRUCTIVE_PATRON_RECORD_KINDS = [
  "finding",
  "graveyard",
  "lead",
  "proof",
  "test-vector-set",
  "adapter",
  "coverage",
] as const;

export type ConstructivePatronRecordKind = (typeof CONSTRUCTIVE_PATRON_RECORD_KINDS)[number];

export const REDACTED_PATRON_RECORD_ID = "REDACTED";
export const REDACTED_PATRON_RECORD_TITLE =
  "Embargoed security finding (under coordinated disclosure)";

const PATRON_ID_RE = /^PAT-\d{6,}$/;
const PROVIDER_RE = /^[a-z0-9][a-z0-9-]{1,31}$/;
// Control characters, DEL, zero-width / BOM, and Unicode bidi override/isolate controls (REQ-576).
// eslint-disable-next-line no-control-regex
const FORBIDDEN_CHARS_RE = /[\x00-\x08\x0b\x0c\x0e-\x1f\x7f\u200b-\u200f\u2028-\u202f\u2060\u2066-\u2069\ufeff]/;

export interface ParsedPatronShare {
  patron_id: string;
  share_bps: number;
  handle?: string;
}

export interface ParsedPatronFunding {
  provider: string;
  patrons: ParsedPatronShare[];
}

export interface PatronsTotals {
  patrons_count: number;
  sponsored_records_count: number;
  by_kind: Record<string, number>;
}

export interface PatronSummary {
  patron_id: string;
  handle: string | null;
  records_count: number;
  total_share_bps: number;
  providers: string[];
  by_kind: Record<string, number>;
}

export interface PatronRecord {
  id: string;
  kind: string;
  title: string;
  created: string;
  updated: string;
  provider: string;
  share_bps: number;
  co_funded: boolean;
  status?: string;
  severity?: string;
}

export interface PatronDetail extends PatronSummary {
  records: PatronRecord[];
}

export interface PatronsIndex {
  totals: PatronsTotals;
  patrons: PatronSummary[];
  details: Map<string, PatronDetail>;
}

export interface PatronKindBreakdown {
  findings: number;
  leads: number;
  proofs: number;
  holdsCoverage: number;
  vectorsAdapters: number;
}

export function isValidPatronId(id: unknown): id is string {
  return typeof id === "string" && PATRON_ID_RE.test(id);
}

export function isValidProvider(provider: unknown): provider is string {
  return typeof provider === "string" && PROVIDER_RE.test(provider);
}

export function hasForbiddenPatronChars(s: string): boolean {
  return FORBIDDEN_CHARS_RE.test(s);
}

export function providerTrustLabel(provider: string): string {
  switch (provider) {
    case "numes":
      return "Numes.ai (Multi-Lab Frontier)";
    case "maple":
      return "Maple AI (AWS Nitro Enclave TEE)";
    case "mesh-llm":
      return "Mesh-LLM (P2P Lightning + Skippy Receipts)";
    default:
      return provider;
  }
}

export function formatSharePct(shareBps: number): string {
  const bps = Math.trunc(shareBps);
  if (bps % 100 === 0) return `${bps / 100}%`;
  if (bps % 10 === 0) return `${Math.trunc(bps / 100)}.${Math.trunc((bps % 100) / 10)}%`;
  return `${Math.trunc(bps / 100)}.${String(Math.abs(bps % 100)).padStart(2, "0")}%`;
}

export function formatShareEquivalents(totalShareBps: number): string {
  return (totalShareBps / 10_000).toFixed(2);
}

export function patronRecordHref(id: string, kind: string): string | null {
  if (!id || id === REDACTED_PATRON_RECORD_ID || !/^[A-Z]+-[A-Za-z0-9-]+$/.test(id)) {
    return null;
  }
  if (kind === "finding") return `/findings/${encodeURIComponent(id)}/`;
  if (kind === "lead") return `/leads/${encodeURIComponent(id)}/`;
  return `/node/${encodeURIComponent(id)}/`;
}

export function patronKindBreakdown(byKind: Readonly<Record<string, number>> | undefined): PatronKindBreakdown {
  const k = byKind ?? {};
  return {
    findings: k.finding ?? 0,
    leads: k.lead ?? 0,
    proofs: k.proof ?? 0,
    holdsCoverage: (k.graveyard ?? 0) + (k.coverage ?? 0),
    vectorsAdapters: (k["test-vector-set"] ?? 0) + (k.adapter ?? 0),
  };
}

export function parsePatronFunding(raw: unknown, recordType?: string): ParsedPatronFunding | null {
  if (recordType === "review" || recordType === "decision") return null;
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) return null;
  const pf = raw as Record<string, unknown>;
  const keys = Object.keys(pf);
  if (!keys.every((k) => k === "provider" || k === "patrons")) return null;
  if (!isValidProvider(pf.provider)) return null;
  if (!Array.isArray(pf.patrons) || pf.patrons.length < 1 || pf.patrons.length > 32) return null;

  const seen = new Set<string>();
  let sum = 0;
  const patrons: ParsedPatronShare[] = [];
  for (const entry of pf.patrons) {
    if (!entry || typeof entry !== "object" || Array.isArray(entry)) return null;
    const rec = entry as Record<string, unknown>;
    if (!Object.keys(rec).every((k) => k === "patron_id" || k === "share_bps" || k === "handle")) {
      return null;
    }
    if (!isValidPatronId(rec.patron_id) || seen.has(rec.patron_id)) return null;
    seen.add(rec.patron_id);

    if (typeof rec.share_bps !== "number" || !Number.isInteger(rec.share_bps)) return null;
    if (rec.share_bps < 1 || rec.share_bps > 10_000) return null;
    sum += rec.share_bps;

    let handle: string | undefined;
    if (rec.handle !== undefined && rec.handle !== null) {
      if (typeof rec.handle !== "string") return null;
      const codePoints = [...rec.handle].length;
      if (rec.handle.trim().length === 0 || codePoints > 64 || hasForbiddenPatronChars(rec.handle)) {
        return null;
      }
      handle = rec.handle;
    }
    patrons.push({
      patron_id: rec.patron_id,
      share_bps: rec.share_bps,
      ...(handle !== undefined ? { handle } : {}),
    });
  }
  if (sum !== 10_000) return null;
  return { provider: pf.provider, patrons };
}

function isRedactedFinding(b: FindingBundle): boolean {
  const fData = b.finding.data as unknown as Record<string, unknown>;
  if (fData.status === "redacted" || fData.state === "redacted") return true;
  return b.decisions.some((d) => d.data.kind === "redaction" || d.data.outcome === "redacted");
}

function nonEmptyField(data: Record<string, unknown>, keys: readonly string[]): string | undefined {
  for (const k of keys) {
    const v = data[k];
    if (typeof v === "string" && v.trim().length > 0 && !hasForbiddenPatronChars(v)) {
      return v;
    }
  }
  return undefined;
}

function findingStatusAndSeverity(b: FindingBundle): { status?: string; severity?: string } {
  const fData = b.finding.data as unknown as Record<string, unknown>;
  let status: string | undefined;
  if (b.withdrawal) {
    status = "withdrawn";
  } else {
    for (let i = b.decisions.length - 1; i >= 0; i--) {
      const out = b.decisions[i]?.data.outcome;
      if (typeof out === "string" && out.trim().length > 0 && !hasForbiddenPatronChars(out)) {
        status = out;
        break;
      }
    }
    if (!status) status = nonEmptyField(fData, ["status", "state"]);
  }

  let severity: string | undefined;
  for (let i = b.decisions.length - 1; i >= 0; i--) {
    const vs = b.decisions[i]?.data.verified_severity;
    if (typeof vs === "string" && vs.trim().length > 0 && !hasForbiddenPatronChars(vs)) {
      severity = vs;
      break;
    }
  }
  if (!severity) severity = nonEmptyField(fData, ["verified_severity", "claimed_severity", "severity"]);
  return { status, severity };
}

interface PatronAcc {
  latestHandle: { updated: string; id: string; handle: string } | null;
  totalShareBps: number;
  providers: Set<string>;
  byKind: Record<string, number>;
  records: PatronRecord[];
}

export function buildPatronsIndex(content: RepoContent): PatronsIndex {
  const totals: PatronsTotals = {
    patrons_count: 0,
    sponsored_records_count: 0,
    by_kind: {},
  };
  const accById = new Map<string, PatronAcc>();

  const visit = (
    data: Record<string, unknown>,
    kind: ConstructivePatronRecordKind,
    redacted: boolean,
    overrideMeta?: { status?: string; severity?: string },
  ) => {
    const recordedType = typeof data.type === "string" ? data.type : undefined;
    if (recordedType === "review" || recordedType === "decision") return;
    const validKind = kind === "coverage" ? recordedType === undefined || recordedType === "coverage" : recordedType === kind;
    if (!validKind) return;

    const rawId = typeof data.id === "string" ? data.id : "";
    if (!rawId || hasForbiddenPatronChars(rawId)) return;

    const pf = parsePatronFunding(data.patron_funding, kind);
    if (!pf) return;

    const created = typeof data.created === "string" ? data.created : "";
    const updated = typeof data.updated === "string" && data.updated.length > 0 ? data.updated : created;

    const publicId = redacted ? REDACTED_PATRON_RECORD_ID : rawId;
    const title = redacted
      ? REDACTED_PATRON_RECORD_TITLE
      : typeof data.title === "string" && data.title.trim().length > 0
        ? data.title
        : rawId;
    const meta = redacted
      ? {}
      : (overrideMeta ?? {
          status: nonEmptyField(data, ["status", "state"]),
          severity: nonEmptyField(data, ["verified_severity", "claimed_severity", "severity"]),
        });
    const coFunded = pf.patrons.length > 1;

    totals.sponsored_records_count += 1;
    totals.by_kind[kind] = (totals.by_kind[kind] ?? 0) + 1;

    for (const share of pf.patrons) {
      let acc = accById.get(share.patron_id);
      if (!acc) {
        acc = {
          latestHandle: null,
          totalShareBps: 0,
          providers: new Set<string>(),
          byKind: {},
          records: [],
        };
        accById.set(share.patron_id, acc);
      }
      acc.totalShareBps += share.share_bps;
      acc.providers.add(pf.provider);
      acc.byKind[kind] = (acc.byKind[kind] ?? 0) + 1;
      if (share.handle !== undefined) {
        const wins =
          acc.latestHandle === null ||
          updated > acc.latestHandle.updated ||
          (updated === acc.latestHandle.updated && publicId >= acc.latestHandle.id);
        if (wins) {
          acc.latestHandle = { updated, id: publicId, handle: share.handle };
        }
      }
      acc.records.push({
        id: publicId,
        kind,
        title,
        created,
        updated,
        provider: pf.provider,
        share_bps: share.share_bps,
        co_funded: coFunded,
        ...(meta.status ? { status: meta.status } : {}),
        ...(meta.severity ? { severity: meta.severity } : {}),
      });
    }
  };

  for (const b of content.findings) {
    const redacted = isRedactedFinding(b);
    const meta = redacted ? undefined : findingStatusAndSeverity(b);
    visit(b.finding.data as unknown as Record<string, unknown>, "finding", redacted, meta);
  }
  for (const r of content.graveyard) {
    visit(r.data as unknown as Record<string, unknown>, "graveyard", false);
  }
  for (const r of content.leads ?? []) {
    visit(r.data as unknown as Record<string, unknown>, "lead", false);
  }
  for (const r of content.nodes) {
    const d = r.data as unknown as Record<string, unknown>;
    if (d.type === "proof" || d.type === "test-vector-set" || d.type === "adapter") {
      visit(d, d.type, false);
    }
  }
  for (const r of content.coverage) {
    visit(r.data as unknown as Record<string, unknown>, "coverage", false);
  }

  totals.patrons_count = accById.size;
  const patrons: PatronSummary[] = [];
  const details = new Map<string, PatronDetail>();

  for (const [patronId, acc] of accById.entries()) {
    acc.records.sort((a, b) => (b.created < a.created ? -1 : b.created > a.created ? 1 : a.id < b.id ? -1 : a.id > b.id ? 1 : 0));
    const handle = acc.latestHandle?.handle ?? null;
    const providers = [...acc.providers].sort();
    const byKind = Object.fromEntries(Object.entries(acc.byKind).sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0)));
    const summary: PatronSummary = {
      patron_id: patronId,
      handle,
      records_count: acc.records.length,
      total_share_bps: acc.totalShareBps,
      providers,
      by_kind: byKind,
    };
    patrons.push(summary);
    details.set(patronId, { ...summary, records: acc.records });
  }

  patrons.sort((a, b) => {
    if (b.total_share_bps !== a.total_share_bps) return b.total_share_bps - a.total_share_bps;
    if (b.records_count !== a.records_count) return b.records_count - a.records_count;
    return a.patron_id < b.patron_id ? -1 : a.patron_id > b.patron_id ? 1 : 0;
  });

  totals.by_kind = Object.fromEntries(Object.entries(totals.by_kind).sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0)));
  return { totals, patrons, details };
}
