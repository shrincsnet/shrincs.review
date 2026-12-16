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
severity_assessment: "informational"
reasoning: |
  FND-051664 claims that GRV-036492 incorrectly states that code_link c (link p0 p1) is not covered
  by the normalisation scheme, when in fact code_link_scheme holds for every package p
  (universally quantified), and link p0 p1 is a raw_package, so the form collapses directly.

  The technical argument is correct. code_link_scheme (pkg_user_util.v L515-518) states:
  for all L, A, c, p, ValidCode L [interface] A c → code_link c p = c.
  The quantifier over p is unrestricted; link p0 p1 is a raw_package (pkg_composition.v L104-106),
  so it instantiates p directly. The rewrite in r_shrincs_prf_msg_common_link (L248) uses !(code_link_scheme)
  which is a Rocq "rewrite everywhere" that applies to all subterms matching the LHS, including
  code_link c (link p0 p1). No associativity lemma is needed.

  GRV-036492's statement that this form is "not covered" is therefore wrong.
  The finding's scope is appropriately limited to the boundary statement in the null result;
  the main conclusions of GRV-036492 (two left-nested links in the lemma statement,
  opr exclusion by empty import interface, separate handling of imported code) stand unchanged.

  The severity is informational: the error is in the description of coverage extent, not in
  any proof step, and no security property is affected.

  The finding meets plain-writing requirements: five sections present, clear language,
  no project identifiers in the first four sections.
reproduction: "Static reading of pkg_user_util.v at remix7531/ssprove fdbf1c4e and pkg_composition.v at the same commit confirms code_link_scheme's universal quantifier and that link produces a raw_package."
agent:
  tool: "claude-code"
  model: "claude-sonnet-4-6"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.9"
  guardrail_encountered: false
---
