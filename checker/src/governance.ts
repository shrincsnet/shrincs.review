// `unverified: true` on maintainer/badge entries marks values awaiting owner confirmation (ADR 0006).
// Governance roster YAML (governance/*.yaml): maintainers, badge grants, eligibility exceptions, conflicts register.
import { array, bool, checkControlChars, date, int, object, oneOf, opt, req, str, type VCtx } from "./fields.ts";
import { err, type Issue } from "./issues.ts";
import { TIERS, type GovernanceRoster, type TierException } from "./model.ts";

const LOGIN = str;

const SPECS = {
  maintainers: object({ id: req(int(1)), login: req(LOGIN), since: req(date), reason: req(str), granted_by: req(str), unverified: opt(bool) }, { closed: true }),
  badges: object(
    { id: req(int(1)), login: req(LOGIN), path: req(int(1, 4)), reason: req(str), granted_by: req(str), date: req(date), revoked: opt(date), unverified: opt(bool) },
    { closed: true },
  ),
  exceptions: object(
    {
      id: req(int(1)), login: req(LOGIN), tier: req(oneOf(TIERS)), reason: req(str), issue: req(int(1)),
      granted_by: req(str), granted_at: req(date), expires: req(date),
    },
    { closed: true },
  ),
  conflicts: object(
    { id: opt(int(1)), login: opt(LOGIN), name: opt(str), relationship: req(str), source: req(str), date: req(date) },
    { closed: true },
  ),
} as const;

export function validateGovernance(g: GovernanceRoster): Issue[] {
  const out: Issue[] = [];
  for (const [key, v] of Object.entries(SPECS) as [keyof GovernanceRoster, (typeof SPECS)[keyof typeof SPECS]][]) {
    const c: VCtx = { path: `governance/${key.replace("_", "-")}.yaml`, out };
    const list = g[key] as unknown;
    checkControlChars(list, c, key);
    array(v)(list, c, key);
    if (key === "exceptions" && Array.isArray(list)) out.push(...exceptionIssues(list as TierException[], c.path));
    if (key === "conflicts" && Array.isArray(list)) {
      list.forEach((e: Record<string, unknown>, i) => {
        if (e && e.id === undefined && e.login === undefined && e.name === undefined) {
          out.push(err(c.path, "governance.conflict-party", `conflicts[${i}]: needs an id, login or name`));
        }
      });
    }
  }
  return out;
}

/** Exceptions (ADR 0019): expiry after the grant date, one entry per GitHub ID. Field types are checked by SPECS. */
function exceptionIssues(list: TierException[], path: string): Issue[] {
  const out: Issue[] = [];
  const seen = new Map<number, number>();
  list.forEach((e, i) => {
    if (!e || typeof e !== "object") return;
    if (typeof e.expires === "string" && typeof e.granted_at === "string" && e.expires <= e.granted_at) {
      out.push(err(path, "governance.exception-expiry", `exceptions[${i}]: expires must be after granted_at`));
    }
    if (typeof e.id === "number") {
      const prior = seen.get(e.id);
      if (prior !== undefined) out.push(err(path, "governance.exception-duplicate", `exceptions[${i}]: id ${e.id} already has an entry (exceptions[${prior}]); edit that entry instead`));
      else seen.set(e.id, i);
    }
  });
  return out;
}

/** The exception in force for `id` on `now` (granted_at <= today < expires, UTC dates), if any. */
export function activeException(g: Pick<GovernanceRoster, "exceptions">, id: number, now: Date): TierException | undefined {
  const today = now.toISOString().slice(0, 10);
  return (g.exceptions ?? []).find((e) => e.id === id && e.granted_at <= today && today < e.expires);
}
