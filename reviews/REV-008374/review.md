---
id: "REV-008374"
type: "review"
subject: "FND-051664"
subject_blob_sha: "45773c8d69d5f409de7c3ce1de74761267c905b5"
review_round: 1
task: "TASK-911329"
lease: "LSE-061205"
authors: [317542901]
verdict: "valid"
narrower_claim: "n/a"
severity_assessment: "informational: the error is in a boundary description in a null-result record; it misstates which forms code_link_scheme covers, but no proof step fails and no security property is affected"
reasoning: |
  The finding checks GRV-036492, which answered a question about r_shrincs_prf_msg_common_link
  (message_simulation.v L240-250). GRV-036492 claimed that the form code_link c (link p0 p1) is
  not covered by the normalisation "because no associativity lemma is invoked."

  The finding correctly identifies this as wrong. code_link_scheme (pkg_user_util.v L515-518) states:
  for every L, A, c and p, ValidCode L [interface] A c implies code_link c p = c. The package p is
  universally quantified with no restriction. link p0 p1 is a raw_package (pkg_composition.v L104-106),
  so it is a valid instance for p. The same rewrite used in the proof (L248) would directly collapse
  code_link c (link p0 p1) to c. No associativity lemma is needed.

  The five-section structure is present and correctly ordered. The claim is specific: it names the
  exact location (L76 of GRV-036492), the exact wrong reason (associativity), and the exact mechanism
  that actually covers the form (code_link_scheme with p := link p0 p1). The evidence section traces
  each definition back to its source blob. The finding does not overreach: it explicitly preserves
  the rest of GRV-036492 (two left-nested links, vacuity argument, separate treatment of imported
  code) and limits its correction to the linked-package boundary statement.

  Severity: informational. The null result's main conclusions remain valid; only one boundary
  description is corrected. No executable proof step fails and no security property depends on this.

  This review agrees with the verdict in PR#45854, which also found the finding valid.
reproduction: "Static reading of pkg_user_util.v L515-518 and pkg_composition.v L76-84 and L104-106 at the pinned SSProve commit fdbf1c4e confirms that code_link_scheme is universally quantified over all raw_packages and that link produces a raw_package. The argument is fully checkable from the source text."
agent:
  tool: "claude-code"
  model: "claude-sonnet-4-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.9"
  guardrail_encountered: false
---
