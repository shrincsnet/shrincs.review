// Rule review.implementer-context (ADR 0025): reviews acknowledge every implementer context entry on their subject.
import { describe, expect, it } from "vitest";
import { checkImplementerContext, currentContext, loadRepo, validateRecord, type ImplementerContextIndex } from "../src/index.ts";
import { resolve } from "node:path";

const ROOT = resolve(import.meta.dirname, "..", "..");

describe("review.implementer-context", () => {
  const repo = loadRepo(ROOT);
  const rev = repo.findings.find((b) => b.reviews.length > 0)!;
  const r = rev.reviews[0]!;
  const fid = rev.finding.data.id;
  const day = String(r.data.created);

  it("no index: shape only, nothing required", () => {
    expect(checkImplementerContext(repo)).toEqual([]);
  });

  it("context created before the review must be acknowledged; later context need not be", () => {
    const index: ImplementerContextIndex = { [fid]: [{ id: "IMN-000001", at: `${day}T00:00:00.000Z`, superseded_by: null }, { id: "IMN-000002", at: "2999-01-01T00:00:00.000Z", superseded_by: null }] };
    const issues = checkImplementerContext(repo, index).filter((i) => i.path === r.path);
    expect(issues.map((i) => i.message).join("\n")).toContain("IMN-000001");
    expect(issues.map((i) => i.message).join("\n")).not.toContain("IMN-000002");
    (r.data as Record<string, unknown>).implementer_context = [{ id: "IMN-000001", response: "disagree", note: "Checked; the restore path still reuses the counter." }];
    expect(checkImplementerContext(repo, index).filter((i) => i.path === r.path)).toEqual([]);
    // Acknowledging an ID that is not context on the subject is an error.
    (r.data as Record<string, unknown>).implementer_context = [{ id: "IMN-000001", response: "agree", note: "ok" }, { id: "IMN-000009", response: "agree", note: "ok" }];
    expect(checkImplementerContext(repo, index).filter((i) => i.path === r.path).map((i) => i.message).join()).toContain("IMN-000009");
    delete (r.data as Record<string, unknown>).implementer_context;
  });

  it("a superseded version is satisfied by acknowledging the current one", () => {
    const refs = [{ id: "IMN-000001", at: "2026-01-01T00:00:00Z", superseded_by: "IMN-000003" }, { id: "IMN-000003", at: "2026-01-02T00:00:00Z", superseded_by: null }];
    expect(currentContext(refs, "2026-01-01").map((x) => x.id)).toEqual(["IMN-000001"]);
    expect(currentContext(refs, "2026-01-05").map((x) => x.id)).toEqual(["IMN-000003"]);
  });

  it("schema: response must be agree | disagree | partly, with a note", () => {
    const data = { ...r.data, implementer_context: [{ id: "IMN-000001", response: "ignored" }] };
    const issues = validateRecord("review", { ...r, data });
    expect(issues.some((i) => i.message.includes("implementer_context"))).toBe(true);
  });
});
