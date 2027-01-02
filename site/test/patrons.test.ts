// Unit tests for Patron corpus derivation, redacted finding zero-leak attribution, `<PatronBadge />` / `NodeView.astro`
// wiring, and the zero-dependency ISO/IEC 18004 QR Code SVG generator in `site/public/js/patrons.js` (ADR 5101).
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { runInNewContext } from "node:vm";
import { describe, expect, it } from "vitest";
import { emptyRepo } from "../../checker/test/fixtures.ts";
import {
  PATRON_BOT_ID,
  PATRON_BOT_LOGIN,
  PUBLIC_PATRONS_OPEN,
  REDACTED_PATRON_RECORD_ID,
  REDACTED_PATRON_RECORD_TITLE,
  buildPatronsIndex,
  formatShareEquivalents,
  formatSharePct,
  parsePatronFunding,
  patronKindBreakdown,
  patronRecordHref,
  providerTrustLabel,
} from "../src/lib/patrons.ts";

const SITE_ROOT = join(__dirname, "..");

describe("site/src/lib/patrons.ts: provider labels, share formatting, and strict validation", () => {
  it("maps the 3 live providers to trust labels and formats basis points cleanly", () => {
    expect(providerTrustLabel("numes")).toBe("Numes.ai (Multi-Lab Frontier)");
    expect(providerTrustLabel("maple")).toBe("Maple AI (AWS Nitro Enclave TEE)");
    expect(providerTrustLabel("mesh-llm")).toBe("Mesh-LLM (P2P Lightning + Skippy Receipts)");
    expect(providerTrustLabel("future-tee")).toBe("future-tee");

    expect(formatSharePct(10_000)).toBe("100%");
    expect(formatSharePct(6_250)).toBe("62.5%");
    expect(formatSharePct(3_333)).toBe("33.33%");
    expect(formatSharePct(5)).toBe("0.05%");
    expect(formatShareEquivalents(16_000)).toBe("1.60");
  });

  it("rejects review/decision records, malformed IDs, duplicate patrons, forbidden control chars, and non-10000 sums", () => {
    const valid = {
      provider: "mesh-llm",
      patrons: [
        { patron_id: "PAT-000001", share_bps: 6250, handle: "satoshi_ally" },
        { patron_id: "PAT-000002", share_bps: 3750 },
      ],
    };
    expect(parsePatronFunding(valid, "finding")).toEqual(valid);
    expect(parsePatronFunding(valid, "review")).toBeNull();
    expect(parsePatronFunding(valid, "decision")).toBeNull();

    // Sum != 10000
    expect(
      parsePatronFunding({
        provider: "numes",
        patrons: [{ patron_id: "PAT-000001", share_bps: 9000 }],
      }),
    ).toBeNull();

    // Duplicate patron_id
    expect(
      parsePatronFunding({
        provider: "maple",
        patrons: [
          { patron_id: "PAT-000001", share_bps: 5000 },
          { patron_id: "PAT-000001", share_bps: 5000 },
        ],
      }),
    ).toBeNull();

    // Bidi override in handle rejected (REQ-576)
    expect(
      parsePatronFunding({
        provider: "numes",
        patrons: [{ patron_id: "PAT-000001", share_bps: 10000, handle: "bad\u202ehandle" }],
      }),
    ).toBeNull();
  });

  it("aggregates constructive records and sanitizes embargoed/redacted findings with zero leak", () => {
    const r = emptyRepo();
    r.findings.push(
      {
        dir: "findings/FND-000101",
        evidence: [],
        reviews: [],
        decisions: [
          {
            path: "findings/FND-000101/decisions/DEC-000101.md",
            body: "",
            data: {
              id: "DEC-000101",
              type: "decision",
              kind: "contested-adjudication",
              subject: "FND-000101",
              outcome: "accepted",
              verified_severity: "high",
              authors: [1],
              created: "2026-12-20",
              reason: "Confirmed",
            },
          } as never,
        ],
        finding: {
          path: "findings/FND-000101/finding.md",
          body: "",
          data: {
            id: "FND-000101",
            type: "finding",
            title: "Public confirmed finding",
            created: "2026-12-19",
            updated: "2026-12-20",
            claimed_severity: "critical",
            patron_funding: {
              provider: "numes",
              patrons: [{ patron_id: "PAT-000101", share_bps: 10000, handle: "alice" }],
            },
          },
        } as never,
      },
      {
        dir: "findings/FND-000999",
        evidence: [],
        reviews: [],
        decisions: [
          {
            path: "findings/FND-000999/decisions/DEC-000999.md",
            body: "",
            data: {
              id: "DEC-000999",
              type: "decision",
              kind: "redaction",
              subject: "FND-000999",
              outcome: "redacted",
              authors: [1],
              created: "2026-12-21",
              reason: "Embargoed",
            },
          } as never,
        ],
        finding: {
          path: "findings/FND-000999/finding.md",
          body: "",
          data: {
            id: "FND-000999",
            type: "finding",
            title: "EMBARGOED SECRET EXPLOIT TITLE",
            targets: ["SPC-secret-target"],
            created: "2026-12-21",
            updated: "2026-12-21",
            claimed_severity: "critical",
            patron_funding: {
              provider: "maple",
              patrons: [{ patron_id: "PAT-000999", share_bps: 10000, handle: "embargo_ally" }],
            },
          },
        } as never,
      },
    );

    const idx = buildPatronsIndex(r);
    expect(idx.totals).toEqual({
      patrons_count: 2,
      sponsored_records_count: 2,
      by_kind: { finding: 2 },
    });

    const p101 = idx.details.get("PAT-000101")!;
    expect(p101.records[0]).toMatchObject({
      id: "FND-000101",
      status: "accepted",
      severity: "high",
    });
    expect(patronRecordHref("FND-000101", "finding")).toBe("/findings/FND-000101/");

    const p999 = idx.details.get("PAT-000999")!;
    expect(p999.records_count).toBe(1);
    expect(p999.records[0]).toEqual({
      id: REDACTED_PATRON_RECORD_ID,
      kind: "finding",
      title: REDACTED_PATRON_RECORD_TITLE,
      created: "2026-12-21",
      updated: "2026-12-21",
      provider: "maple",
      share_bps: 10000,
      co_funded: false,
    });
    expect(patronRecordHref(REDACTED_PATRON_RECORD_ID, "finding")).toBeNull();
    const dumped = JSON.stringify(p999);
    expect(dumped).not.toContain("FND-000999");
    expect(dumped).not.toContain("EMBARGOED SECRET EXPLOIT TITLE");
    expect(dumped).not.toContain("SPC-secret-target");
    expect(dumped).not.toContain("critical");

    expect(
      patronKindBreakdown({
        finding: 2,
        lead: 1,
        proof: 3,
        graveyard: 4,
        coverage: 5,
        "test-vector-set": 6,
        adapter: 7,
      }),
    ).toEqual({
      findings: 2,
      leads: 1,
      proofs: 3,
      holdsCoverage: 9,
      vectorsAdapters: 13,
    });
  });
});

describe("NodeView.astro, findings/[id].astro, and people/[key].astro Patron wiring", () => {
  it("skips raw patron_funding JSON in NodeView Facts and renders <PatronBadge />", () => {
    const nodeView = readFileSync(join(SITE_ROOT, "src/components/NodeView.astro"), "utf8");
    expect(nodeView).toContain('"patron_funding"');
    expect(nodeView).toContain("<PatronBadge");

    const findingPage = readFileSync(join(SITE_ROOT, "src/pages/findings/[id].astro"), "utf8");
    expect(findingPage).toContain("<PatronBadge");

    const peoplePage = readFileSync(join(SITE_ROOT, "src/pages/people/[key].astro"), "utf8");
    expect(peoplePage).toContain("data-patron-bot-callout");
    expect(PATRON_BOT_ID).toBe(371287061);
    expect(PATRON_BOT_LOGIN).toBe("shrincs-patron-bot[bot]");
  });
});

describe("site/public/js/patrons.js: zero-dependency ISO/IEC 18004 QR Code SVG generator", () => {
  const patronsJs = readFileSync(join(SITE_ROOT, "public/js/patrons.js"), "utf8");
  const sandbox: Record<string, unknown> = {};
  runInNewContext(patronsJs, { globalThis: sandbox, TextEncoder });
  const qrApi = sandbox.ShrincsPatronsQr as {
    encodeQrMatrix: (text: string) => { version: number; size: number; modules: boolean[][] } | null;
    qrSvgDataUri: (text: string) => string | null;
    resolveInvoicePollTransition: (
      stateRaw: string,
      data?: Record<string, unknown>,
    ) => { phase: string; badgeState: string; badgeText: string };
  };

  it("encodes BIP21 on-chain URIs and long BOLT11 Lightning invoices with valid finder/timing patterns and zero inline styles", () => {
    expect(qrApi.encodeQrMatrix("")).toBeNull();

    const bip21 = "bitcoin:bc1qar0srrr7xfkvy5l643lydnw9re59gtzzwf5mdq?amount=0.00025000";
    const mBtc = qrApi.encodeQrMatrix(bip21)!;
    expect(mBtc).not.toBeNull();
    expect(mBtc.size).toBe(mBtc.version * 4 + 17);
    // Top-left, top-right, and bottom-left 7x7 finder corners and centers must be dark.
    for (const [cx, cy] of [
      [3, 3],
      [mBtc.size - 4, 3],
      [3, mBtc.size - 4],
    ] as const) {
      expect(mBtc.modules[cy]![cx]).toBe(true);
      expect(mBtc.modules[cy - 3]![cx - 3]).toBe(true);
      expect(mBtc.modules[cy + 3]![cx + 3]).toBe(true);
      expect(mBtc.modules[cy - 2]![cx]).toBe(false); // inner white ring of 7x7 finder
    }
    // Fixed dark module at (8, size - 8)
    expect(mBtc.modules[mBtc.size - 8]![8]).toBe(true);

    // Long 320-char BOLT11 invoice auto-uppercases into compact QR Alphanumeric mode
    const bolt11 = "lnbc250u1p" + "q9x2z7v8w3k4m5n6p7r8s9t0a2c3d4e5f6g7h8j9".repeat(7);
    const mLn = qrApi.encodeQrMatrix(bolt11)!;
    expect(mLn).not.toBeNull();
    expect(mLn.version).toBeLessThanOrEqual(10);

    const uri = qrApi.qrSvgDataUri(bolt11)!;
    expect(uri.startsWith("data:image/svg+xml;charset=utf-8,")).toBe(true);
    const decodedSvg = decodeURIComponent(uri.slice("data:image/svg+xml;charset=utf-8,".length));
    expect(decodedSvg).toContain("<svg ");
    expect(decodedSvg).toContain('fill="#ffffff"');
    expect(decodedSvg).toContain('fill="#000000"');
    expect(decodedSvg).not.toContain("style=");
    expect(decodedSvg).not.toContain("<script");
  });

  it("distinguishes settled payment awaiting grant credit from active credited grant and quarantined review receipts", () => {
    // Settled on BTCPay before intake webhook finishes -> never prematurely claim grant active!
    expect(qrApi.resolveInvoicePollTransition("settled", { status: "settled", grant_credited: false })).toEqual({
      phase: "settling_grant",
      badgeState: "pending",
      badgeText: "Payment settled · confirming grant…",
    });

    // Settled and quarantined -> explicit review status without claiming active grant
    expect(
      qrApi.resolveInvoicePollTransition("settled", {
        status: "settled",
        grant_credited: false,
        quarantined: true,
        quarantine_id: "QRN-123",
      }),
    ).toEqual({
      phase: "quarantined",
      badgeState: "standby",
      badgeText: "Settled · queued for review",
    });

    // Settled AND grant_credited === true -> grant active!
    expect(
      qrApi.resolveInvoicePollTransition("settled", {
        status: "settled",
        grant_credited: true,
        grant_id: "GRT-123",
      }),
    ).toEqual({
      phase: "credited",
      badgeState: "settled",
      badgeText: "Settled · grant active",
    });

    expect(PUBLIC_PATRONS_OPEN).toBe(false);
    const patronsAstro = readFileSync(join(SITE_ROOT, "src/pages/patrons/index.astro"), "utf8");
    expect(patronsAstro).not.toContain("zero contributor centipoints");
    expect(patronsAstro).toContain("governance/unranked.yaml");
    expect(patronsAstro).toContain("even when topping up an existing ID");
    expect(patronsAstro).toContain("data-checkout-preview-gate");
    expect(patronsAstro).toContain("noindex={!PUBLIC_PATRONS_OPEN}");
  });
});
