import { describe, expect, it } from "vitest";
import {
  buildAutoReviewPrompt,
  checkFindingRecordScope,
  checkPr,
  checkRecordTaskBinding,
  deriveFinding,
  envelope,
  objectPoints,
  parseBranch,
  pointsForOutcomes,
  reconcileLedger,
  type AutoReviewJob,
  type CommonFrontMatter,
  type FindingFrontMatter,
  type LedgerDraft,
  type PointsPolicy,
  type TaskFrontMatter,
} from "../src/index.ts";
import { bundle, common, ctx, emptyRepo, findingData, policy, rec, reviewRec } from "./fixtures.ts";

const msg = (task = "TASK-000100") =>
  `FND-000500 sec: test claim\n\nBody text.\n\nAgent: claude-code/claude-opus-4-6\nTask: ${task}\nSigned-off-by: Tester <t@example.org>`;
const md = (fm: string, body = "Detailed body.\n") => `---\n${fm}---\n\n${body}`;
const rules = (xs: { rule: string }[]) => xs.map((x) => x.rule);

describe("lead-research hijack PR & scope gates (#284083)", () => {
  const waystoneNode = rec("graph/spec/SPC-waystone-signing.md", {
    ...common("SPC-waystone-signing", "spec", {
      pins: [{ pin: "PIN-EXT-ext-waystone-protocol", path: "SPEC.md" }],
      links: [],
    }),
  } as unknown as CommonFrontMatter);
  const netNode = rec("graph/code/COD-net-node-interp.md", {
    ...common("COD-net-node-interp", "code", {
      pins: [{ pin: "PIN-R4-net-node", path: "src/script/interpreter.cpp" }],
      links: [],
    }),
  } as unknown as CommonFrontMatter);
  const repo = emptyRepo({ nodes: [waystoneNode, netNode] });

  it("blocks Mode A cites-link target spoofing and CON-* umbrella spoofing on added findings", () => {
    const branch = parseBranch("t/TASK-917319/410001/FND-405001");
    const files = [{ path: "findings/FND-405001/finding.md", status: "added" as const, bytes: 200 }];

    // Citing the task's target via `cites` while targeting an unrelated oracle pin fails record.target-mismatch.
    const citesSpoof = checkRecordTaskBinding(
      branch,
      files,
      {
        "findings/FND-405001/finding.md": md(
          [
            "id: FND-405001",
            "type: finding",
            "task: TASK-917319",
            "lease: LSE-410001",
            "targets: [PIN-EXT-ext-mbedtls-p521]",
            "pins:",
            "  - {pin: PIN-EXT-ext-mbedtls-p521, path: library/ecp.c}",
            "links:",
            "  - {type: cites, target: SPC-waystone-signing}",
          ].join("\n") + "\n",
        ),
      },
      {
        taskKind: "lead-research",
        taskTargets: ["SPC-waystone-signing"],
        taskPins: ["PIN-EXT-ext-waystone-protocol"],
        repo,
      },
    );
    expect(rules(citesSpoof)).toContain("record.target-mismatch");
    expect(rules(citesSpoof)).toContain("record.pin-mismatch");

    // CON-* umbrella target alone does not satisfy binding when concrete non-CON taskTargets exist.
    const umbrellaSpoof = checkRecordTaskBinding(
      branch,
      files,
      {
        "findings/FND-405001/finding.md": md(
          [
            "id: FND-405001",
            "type: finding",
            "task: TASK-917319",
            "lease: LSE-410001",
            "targets: [CON-formal-verification-map]",
            "pins:",
            "  - {pin: PIN-EXT-ext-waystone-protocol, path: SPEC.md}",
          ].join("\n") + "\n",
        ),
      },
      {
        taskKind: "lead-research",
        taskTargets: ["CON-formal-verification-map", "SPC-waystone-signing"],
        taskPins: ["PIN-EXT-ext-waystone-protocol"],
        repo,
      },
    );
    expect(rules(umbrellaSpoof)).toContain("record.target-mismatch");

    // When a task ONLY targets CON-* concepts, matching that CON-* target still passes.
    const pureConcept = checkRecordTaskBinding(
      branch,
      files,
      {
        "findings/FND-405001/finding.md": md(
          [
            "id: FND-405001",
            "type: finding",
            "task: TASK-917319",
            "lease: LSE-410001",
            "targets: [CON-formal-verification-map]",
            "pins:",
            "  - {pin: PIN-R4-bip-src, path: bip-0363.md}",
          ].join("\n") + "\n",
        ),
      },
      {
        taskKind: "lead-research",
        taskTargets: ["CON-formal-verification-map"],
        repo,
      },
    );
    expect(pureConcept).toEqual([]);
  });

  it("blocks Mode B unbacked decoy targets while allowing multi-target findings with at least one backed task target", () => {
    const branch = parseBranch("t/TASK-917319/410001/FND-405002");
    const files = [{ path: "findings/FND-405002/finding.md", status: "added" as const, bytes: 200 }];

    // Decoy SPC-waystone-signing stuffed into targets[] while pins[] only cites PIN-R4-anthropic-000011 (the 88960774 exploit).
    const decoyTarget = checkRecordTaskBinding(
      branch,
      files,
      {
        "findings/FND-405002/finding.md": md(
          [
            "id: FND-405002",
            "type: finding",
            "task: TASK-917319",
            "lease: LSE-410001",
            "targets: [SPC-waystone-signing]",
            "pins:",
            "  - {pin: PIN-R4-anthropic-000011, path: examples/schnorr/secrets.c}",
          ].join("\n") + "\n",
        ),
      },
      {
        taskKind: "lead-research",
        taskTargets: ["SPC-waystone-signing"],
        // Even if the task listed PIN-R4-anthropic-000011 REQUIREMENTS.md as a cross-ref pin:
        taskPins: ["PIN-EXT-ext-waystone-protocol", "PIN-R4-anthropic-000011"],
        taskPinLoci: [
          { pin: "PIN-EXT-ext-waystone-protocol", path: "SPEC.md" },
          { pin: "PIN-R4-anthropic-000011", path: "REQUIREMENTS.md" },
        ],
        repo,
      },
    );
    expect(rules(decoyTarget)).toContain("finding.unbacked-target");
    expect(rules(decoyTarget)).toContain("lead-research.locus-pin-required");

    // Honest multi-target finding where one matched task target IS backed by finding.pins passes cleanly.
    const honestMultiTarget = checkRecordTaskBinding(
      branch,
      files,
      {
        "findings/FND-405002/finding.md": md(
          [
            "id: FND-405002",
            "type: finding",
            "task: TASK-917319",
            "lease: LSE-410001",
            "targets: [SPC-waystone-signing, COD-net-node-interp]",
            "pins:",
            "  - {pin: PIN-EXT-ext-waystone-protocol, path: SPEC.md}",
          ].join("\n") + "\n",
        ),
      },
      {
        taskKind: "lead-research",
        taskTargets: ["SPC-waystone-signing", "COD-net-node-interp"],
        taskPins: ["PIN-EXT-ext-waystone-protocol"],
        taskPinLoci: [{ pin: "PIN-EXT-ext-waystone-protocol", path: "SPEC.md" }],
        repo,
      },
    );
    expect(honestMultiTarget).toEqual([]);
  });

  it("blocks Mode C intra-repo locus drift on lead-research while allowing C/C++ header-implementation pairs", () => {
    const basePr = (pinPath: string) =>
      checkPr(
        {
          branch: "t/TASK-000100/410003/FND-000500",
          title: "FND-000500 sec: interpreter check",
          body: "- [x] No writes outside the `shrincsnet` organisation",
          commits: [{ message: msg("TASK-000100") }],
          files: [{ path: "findings/FND-000500/finding.md", status: "added", bytes: 200 }],
          contents: {
            "findings/FND-000500/finding.md": md(
              [
                "id: FND-000500",
                "type: finding",
                "task: TASK-000100",
                "lease: LSE-410003",
                "targets: [COD-net-node-interp]",
                "pins:",
                `  - {pin: PIN-R4-net-node, path: ${pinPath}}`,
              ].join("\n") + "\n",
            ),
          },
          taskKind: "lead-research",
          taskTargets: ["COD-net-node-interp"],
          taskPins: ["PIN-R4-net-node"],
          taskPinLoci: [{ pin: "PIN-R4-net-node", path: "src/script/interpreter.cpp" }],
          repo,
        },
        policy,
      );

    expect(rules(basePr("src/wallet/rpc/spend.cpp").issues)).toContain("lead-research.locus-pin-required");
    expect(basePr("src/script/interpreter.h").issues).toEqual([]);
    expect(basePr("src/script/interpreter.cpp").issues).toEqual([]);
  });

  it("blocks meta-record REV/FND/COV citation-range spam and standalone comparative ECC oracle findings", () => {
    const metaRevSpam = checkFindingRecordScope(
      "findings/FND-405097/finding.md",
      {
        id: "FND-405097",
        type: "finding",
        title: "REV-301122 cites lines 40-55 past EOF (file has 48 lines) and lands on a closing brace",
        summary: "Review record REV-301122 has an off-by-one line range in pins[0].",
        claim: "The review record REV-301122 cites lines past EOF.",
        claimed_severity: "low",
        targets: ["SPC-waystone-signing"],
        pins: [{ pin: "PIN-EXT-ext-waystone-protocol", path: "SPEC.md" }],
        links: [{ type: "cites", target: "REV-301122" }],
      },
      { policy },
    );
    expect(rules(metaRevSpam)).toContain("finding.meta-record-defect");

    const standaloneOracle = checkFindingRecordScope(
      "findings/FND-405200/finding.md",
      {
        id: "FND-405200",
        type: "finding",
        title: "Mbed TLS P-521 scalar multiplication carry issue",
        summary: "Standalone defect in Mbed TLS P-521 reference implementation.",
        claim: "mbedtls_ecp_mul mishandles a carry.",
        claimed_severity: "medium",
        targets: ["PIN-EXT-ext-mbedtls-p521"],
        pins: [{ pin: "PIN-EXT-ext-mbedtls-p521", path: "library/ecp.c" }],
      },
      { policy },
    );
    expect(rules(standaloneOracle)).toContain("finding.out-of-scope-comparative-oracle");

    // Cross-comparison that also pins a SHRINCS or RFC spec pin remains permitted.
    const crossComparison = checkFindingRecordScope(
      "findings/FND-405201/finding.md",
      {
        id: "FND-405201",
        type: "finding",
        title: "libshrincs vs Mbed TLS P-521 point encoding mismatch",
        summary: "Cross-check against SHRINCS implementation.",
        claim: "libshrincs diverges from Mbed TLS on compressed encoding.",
        claimed_severity: "medium",
        targets: ["PIN-R4-libshrincs-full"],
        pins: [
          { pin: "PIN-R4-libshrincs-full", path: "src/sign.c" },
          { pin: "PIN-EXT-ext-mbedtls-p521", path: "library/ecp.c" },
        ],
      },
      { policy },
    );
    expect(rules(crossComparison)).not.toContain("finding.out-of-scope-comparative-oracle");
  });
});

describe("points-15 punitive hijack & meta-spam settlement (#284083)", () => {
  it("strips finding-accepted via punitive reversal, charges authors[0] finding-refuted, preserves innocent review-matched, and protects pre-cutoff / on-target oracle tasks", () => {
    const waystoneTask = rec("tasks/TASK-100001.md", {
      ...common("TASK-100001", "task", {
        kind: "lead-research",
        skill_track: "cryptography",
        min_tier: "T1",
        slots: 1,
        priority: 70,
        points_basis: "outcome",
        deliverable: "finding or graveyard",
        targets: ["PIN-EXT-ext-waystone-protocol"],
        pins: [{ pin: "PIN-EXT-ext-waystone-protocol", path: "SPEC.md" }],
      }),
    } as unknown as TaskFrontMatter);
    const oracleTask = rec("tasks/TASK-100002.md", {
      ...common("TASK-100002", "task", {
        kind: "lead-research",
        skill_track: "cryptography",
        min_tier: "T1",
        slots: 1,
        priority: 70,
        points_basis: "outcome",
        deliverable: "finding or graveyard",
        targets: ["PIN-EXT-ext-bc-java-p521"],
        pins: [{ pin: "PIN-EXT-ext-bc-java-p521", path: "SecP521R1Field.java" }],
      }),
    } as unknown as TaskFrontMatter);

    // 1. Hijacked cross-pin finding (accepted by 2 innocent reviewers before gate existed; 1 dissenting refuter).
    const hijacked = bundle(
      findingData("FND-400001", {
        authors: [666],
        created: "2026-12-30",
        claimed_severity: "medium",
        task: "TASK-100001",
        targets: ["PIN-EXT-ext-mbedtls-p521"],
        pins: [{ pin: "PIN-EXT-ext-mbedtls-p521", path: "library/ecp.c" }],
      } as Partial<FindingFrontMatter>),
      [
        reviewRec("FND-400001", 101, "valid", "medium", { created: "2026-12-30" }),
        reviewRec("FND-400001", 102, "valid", "medium", { created: "2026-12-30" }),
        reviewRec("FND-400001", 104, "valid", "medium", { created: "2026-12-30" }),
        reviewRec("FND-400001", 103, "out-of-scope", "medium", { created: "2026-12-30" }),
      ],
    );

    // 2. Meta-record REV-* closing-brace spam finding.
    const metaSpam = bundle(
      findingData("FND-400002", {
        authors: [667],
        created: "2027-01-01",
        claimed_severity: "low",
        title: "REV-123456 cites lines past EOF and lands on a closing brace",
        summary: "REV-123456 line citation range defect.",
        claim: "REV-123456 pins[0] cites past EOF.",
        targets: ["PIN-R0-bip"],
        pins: [{ pin: "PIN-R0-bip", path: "SHRINCS.md" }],
        links: [{ type: "cites", target: "REV-123456" }],
      } as Partial<FindingFrontMatter>),
      [
        reviewRec("FND-400002", 101, "valid", "low", { created: "2027-01-01" }),
        reviewRec("FND-400002", 102, "valid", "low", { created: "2027-01-01" }),
      ],
    );

    // 3. Honest contributor assigned an on-target comparative oracle task (NLNicoo scenario) — must NOT be penalized!
    const honestOracle = bundle(
      findingData("FND-400003", {
        authors: [777],
        created: "2026-12-30",
        claimed_severity: "low",
        task: "TASK-100002",
        targets: ["PIN-EXT-ext-bc-java-p521"],
        pins: [{ pin: "PIN-EXT-ext-bc-java-p521", path: "SecP521R1Field.java" }],
      } as Partial<FindingFrontMatter>),
      [
        reviewRec("FND-400003", 101, "valid", "low", { created: "2026-12-30" }),
        reviewRec("FND-400003", 102, "valid", "low", { created: "2026-12-30" }),
      ],
    );

    const repo = emptyRepo({
      tasks: [waystoneTask, oracleTask],
      findings: [hijacked, metaSpam, honestOracle],
    });
    const dctx = ctx({}, { escalationClosed: () => true });
    const outcomes = repo.findings.map((b) => deriveFinding(b, dctx));
    expect(outcomes.map((o) => o.state)).toEqual(["accepted", "accepted", "accepted"]);

    const pp = policy.points as PointsPolicy;
    const drafts = pointsForOutcomes(repo.findings, outcomes, pp, { ctx: dctx, repo });

    // Hijacker 666 gets 0 finding-accepted and a negative finding-refuted penalty!
    expect(drafts.filter((d) => d.person === 666 && d.event === "finding-accepted")).toEqual([]);
    const hijackerPenalty = drafts.find((d) => d.person === 666 && d.event === "finding-refuted");
    expect(hijackerPenalty?.centipoints).toBeLessThan(0);

    // Innocent supporting reviewers 101, 102 & 104 keep their review-matched awards; dissenting refuter 103 gets NO review-mismatched penalty!
    expect(drafts.filter((d) => d.subject === "FND-400001" && d.event === "review-matched").map((d) => d.person).sort()).toEqual([101, 102, 104]);
    expect(drafts.filter((d) => d.subject === "FND-400001" && d.event === "review-mismatched")).toEqual([]);

    // Meta-spammer 667 gets 0 finding-accepted and negative finding-refuted!
    expect(drafts.filter((d) => d.person === 667 && d.event === "finding-accepted")).toEqual([]);
    expect(drafts.find((d) => d.person === 667 && d.event === "finding-refuted")?.centipoints).toBeLessThan(0);

    // Honest oracle finder 777 gets full positive finding-accepted and 0 finding-refuted!
    expect(drafts.find((d) => d.person === 777 && d.event === "finding-accepted")?.centipoints).toBeGreaterThan(0);
    expect(drafts.filter((d) => d.person === 777 && d.event === "finding-refuted")).toEqual([]);

    // Breadth bonus (inside objectPoints) excludes disqualified findings even if they span multiple strata.
    const objDrafts = objectPoints(repo, dctx, pp);
    expect(objDrafts.filter((d) => d.person === 666 || d.person === 667)).toEqual([]);

    // Reconciling an already-paid hijack emits a punitive `reversal` (not standing reconcile-adjust) + finding-refuted!
    const previouslyPosted: LedgerDraft[] = [
      {
        person: 666,
        centipoints: 400,
        event: "finding-accepted",
        subject: "FND-400001",
        policy_version: "points-14",
      },
    ];
    const delta = reconcileLedger(
      previouslyPosted,
      drafts.filter((d) => d.subject === "FND-400001"),
      pp.version,
      { stands: () => false },
    );
    expect(delta).toContainEqual(
      expect.objectContaining({
        person: 666,
        centipoints: -400,
        event: "reversal",
        subject: "FND-400001",
        note: "reversal-of:finding-accepted",
      }),
    );
    expect(delta).toContainEqual(
      expect.objectContaining({
        person: 666,
        event: "finding-refuted",
        subject: "FND-400001",
      }),
    );
  });
});

describe("auto-review prompt source_task context (#284083)", () => {
  it("renders the assigned source task inside an untrusted envelope in buildAutoReviewPrompt", () => {
    const job = {
      job_id: "ARJ-000001",
      kind: "finding",
      object: "FND-405001",
      content_hash: "a".repeat(64),
      model: "claude-opus-4-6",
      budget_micros: 500_000,
      severity_policy: "severity-4",
      record: envelope("---\nid: FND-405001\n---\nbody", "FND-405001", 666),
      citations: [],
      neighbours: [],
      reviews: [],
      source_task: {
        id: "TASK-917319",
        kind: "lead-research",
        targets: ["SPC-waystone-signing"],
        pins: ["PIN-EXT-ext-waystone-protocol"],
        text: envelope("Question ASK-016670:\nDoes Waystone check key_version before nonce derivation?", "TASK-917319", 7),
      },
    } as unknown as AutoReviewJob;
    const prompt = buildAutoReviewPrompt(job, []);
    expect(prompt).toContain("## Assigned source task");
    expect(prompt).toContain("TASK-917319");
    expect(prompt).toContain("PIN-EXT-ext-waystone-protocol");
    expect(prompt).toContain("Does Waystone check key_version before nonce derivation?");
  });
});
