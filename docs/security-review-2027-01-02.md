# Infrastructure and platform security review — 2027-01-02

## Scope and method

Window: **2027-01-01 04:25:00 UTC–2027-01-02 04:25:00 UTC**.
Frozen main snapshot: `203476128ce92a1a53b47f32cc3056a9253e482c`.

Four parallel reviewers covered release/build delivery, infrastructure IAM/network/storage/hosts,
train/hygiene/CI/checker, and API/site authorization and input boundaries. GitHub path-filtered
commit APIs returned 18 infrastructure commits and 30 distinct platform commits overall, with
complete per-commit patches covering 352 distinct changed paths. No commit-file response was
truncated; all queried path lists were below the 100-item page size. Related configuration and
root build/test files added no further commits.

The review screened the changes and traced security-sensitive paths into the current implementation.
It excludes research records and cryptographic algorithm analysis, live penetration testing,
production IAM/configuration drift, and commits after the cutoff. In particular, `62a4eddd443fb1bb6e99c94a98247f9f0e3c6aea`
landed afterward; its app.rs hunks do not overlap the scope fix. Shell GitHub networking was
unavailable, so the existing sparse-worktree helper was used with its refresh omitted against a
cached snapshot verified through GitHub. No production changes, merge, or deployment were performed.

## Findings

| Priority | Finding | Status |
| --- | --- | --- |
| P1 | Backend release publication does not require successful complete CI for its exact commit | Fixed |
| P1 | Automatic API restarts omit backup/restore readiness preflight | **Open — release safety follow-up required** |
| P2 | Ask-only credentials reach holder-only lease data and presubmit | Fixed |
| P2 | Compressed hygiene archives can fall back to oversized loose-file extraction | Fixed |
| P2 | Replacement-host restore publishes a database with the maintenance-only group | Fixed |

### P1: Require complete platform CI before publishing a backend release

Introduced in [#278010](https://github.com/shrincsnet/shrincs.review/pull/278010).
The new `.github/workflows/release.yml` publisher depended only on its packaging job.
An approved release could therefore publish an attested production bundle even if the same
commit's CI was failing, still running, or limited to skipped platform lanes. Attestation binds
the artifact to its build; it does not establish that tests succeeded.

The new read-only `verify-ci` job requires the latest matching upstream main-push `ci.yml`
run for the exact SHA to succeed, then checks the complete job list for that run attempt.
Every matching shard of `check-unit`, `check-rust`, `check-e2e`, `infra`, and `check`
must complete successfully. Missing, skipped, failed, cancelled, incomplete, and unrelated
results fail closed. The publisher depends on this gate before Environment approval.
Neither the gate nor publisher checks out or executes repository code.

Regression tests execute the actual workflow shell against controlled GitHub responses,
including later-page failures and an older successful run followed by a failed run.

### P1: Restore pre-restart recovery checks in the automatic deployer (unresolved)

Introduced in [#278010](https://github.com/shrincsnet/shrincs.review/pull/278010).
`infra/lambdas/release-deployer/handler.ts` calls `hosts.installRelease` when the API archive
changes; `main.ts` sends the installer directly through SSM. Neither that path nor the
installer establishes the old operator flow's recent nonempty active-generation WAL upload,
retained recent snapshot, idle/successful snapshot jobs, or recent isolated restore drill.

A release can consequently restart the API while backups are unhealthy or busy. A failed
migration or host transition can have an unbounded recovery gap. Post-restart health and binary
rollback do not prove pre-transition recoverability. This is a missing source-level control,
not evidence that production backups are failing or data has been lost.

Before relying on automatic API restarts, add a trusted read-only readiness gate before the
first host mutation: verify WAL/snapshot freshness, backup job state, and a recent isolated-restore
receipt. Define the receipt producer and authenticated validation, plus retry/defer behavior.
The prior backup wait permits 42 minutes, exceeding Lambda's 15-minute invocation timeout, so
copying its blocking loop is unsafe. This PR does not invent or weaken that recovery protocol;
the finding remains explicitly open.

### P2: Enforce Ask-only session scope on private lease handlers

Related to [#273652](https://github.com/shrincsnet/shrincs.review/pull/273652) and
[#278751](https://github.com/shrincsnet/shrincs.review/pull/278751).
The holder-only `mine`, notes, and packet reads authenticated users without enforcing their
session channel. The newly added presubmit handler repeated the omission. Ask-only bearer or
browser credentials belonging to an account with leases could access private worker data.
Cross-account ownership checks remained intact. The holder-read omission predates the window;
the expanded Ask browser flow and new presubmit endpoint bring it into this review.

All four handlers now check channel scope after authentication. Presubmit also checks the session
before processing the request body. Tests cover bearer and cookie rejection, worker access, and
unchanged public browsing.

### P2: Keep spooled hygiene archives within their intended resource bounds

Introduced in [#276641](https://github.com/shrincsnet/shrincs.review/pull/276641).
Spooling permits 16 GiB of kept decompressed content, but a long path or metadata-entry overflow
could trigger the old whole-tree loose-file fallback on a Lambda with 10 GiB scratch space.
An untrusted archive could defeat the compression assumption and consume gate disk/capacity.

Spooled checkouts now reject metadata overflow before spilling. Small nonspooled checkouts
retain their existing behavior. Both regression cases failed before the fix and pass afterward,
without generating a large archive. The frozen index contains 429,975 tracked paths; none exceed
512 characters including a representative hygiene checkout prefix.

### P2: Assign shared database access before publishing a restored inode

Interaction of [#273875](https://github.com/shrincsnet/shrincs.review/pull/273875) and
[#275435](https://github.com/shrincsnet/shrincs.review/pull/275435).
After removing setgid from the database directory, restore as `shrincs-maint` creates an inode
owned by the maintenance-only group. Mode 0660 and a hard link preserve that group, preventing
the API's `shrincs-db` group from opening the recovered database.

The installer now assigns `shrincs-db` as the unprivileged maintenance identity after invalidating
restored authentication and before chmod/publication. Failure aborts before publication. The fix
retains the identity split, absence of setgid, and no-overwrite hard-link publication.

## Validation and limits

- Passed: lint; typecheck; fixture site build (`bash scripts/e2e-build.sh`); `git diff --check`.
- Passed: 18 release-gate/deployer tests; 3 focused workflow permission/release checks.
  The broader workflow run passed 48 tests, with one existing Git subprocess test blocked by `EPERM`.
- Passed: 8 focused Rust tests across `lease_token_scope`, `kg_compounding`, and `sec_hardening_plat`.
- Passed: 174 focused archive/train/gate tests; another 153 archive/snapshot/webhook/checker tests
  (overlapping suites, not a unique combined count); 62 infrastructure policy/restored-auth tests.
- Passed: installer shell syntax and isolated restore publication success/failure checks using
  disposable files and mapped identities. No host users or services were changed.
- Full JavaScript platform test command was interrupted after repeated subprocess/socket denials
  and resulting timeouts. Full Rust tests compiled, then stopped in `tests/clients.rs`: 27 tests
  failed because the shared test server's `TcpListener::bind` returned `Operation not permitted`.
  Local subprocess/socket restrictions prevent a clean full platform run.
  Host-boot tests cannot initialize their local proxy (`listen EPERM`); some existing tests fail
  `spawnSync git/bash/bun EPERM`. New host integration cases still require unrestricted CI;
  the different-group success case skips if no assignable supplementary test group exists.
- No live record validation/build, OpenTofu plan/apply, production recovery drill, or runtime
  security assurance is claimed. Existing heavy CI runner placement and the ci.yml workflow blob
  remain unchanged.

## Commit inventory

The following is the deduplicated platform inventory. Infrastructure-bearing commits are marked.

| Commit | Infrastructure | Subject |
| --- | --- | --- |
| [`adaaa70df0`](https://github.com/shrincsnet/shrincs.review/commit/adaaa70df002ed92d80ffcce6cfbefdb8bf3b758) | Yes | perf(train,site): ~3x faster train checks by skipping redundant seed-baseline; atlas step 8b from quadratic to linear (#279003) |
| [`fb9c1e4530`](https://github.com/shrincsnet/shrincs.review/commit/fb9c1e4530c8457a7a9d436cce71659abde68a5d) | Yes | fix(release-deployer): raise archive untar limits to 2 GiB and unpack host tarballs sequentially (#279094) |
| [`f012a9f9cf`](https://github.com/shrincsnet/shrincs.review/commit/f012a9f9cf399e2da982083b03658bf205db10c3) | Yes | fix(release): stage SHA-256 verified litestream-writer from backend-current & add live OIDC thumbprint (#278596) |
| [`de06626aa9`](https://github.com/shrincsnet/shrincs.review/commit/de06626aa94ed80fe851ad6946392ba3e24aa8b2) | Yes | feat(infra,release): unified Sigstore-attested GitHub Actions backend release pipeline & bootstrap OIDC (#278010) |
| [`c1ff413556`](https://github.com/shrincsnet/shrincs.review/commit/c1ff413556e9f64dfcb74f3b1e23424e88239cf5) | Yes | perf(api,hygiene): warm site snapshots and zstd-spooled gate tarballs (#276641) |
| [`de9a15376d`](https://github.com/shrincsnet/shrincs.review/commit/de9a15376d47127ce10da233b30df7b794f5a333) | Yes | perf(ci,site): daily live-pack-v2, O(1) rules shard, quiet validate, and sharded/sampled site builds (#276197) |
| [`8cc9a22942`](https://github.com/shrincsnet/shrincs.review/commit/8cc9a229420d80bbf0819388f127c5d184ce24f2) | Yes | fix(infra): harden protocol-signing CMK policy, WAFv2 body limit, edge redirects, and bucket lifecycle (#275564) |
| [`b7c4960862`](https://github.com/shrincsnet/shrincs.review/commit/b7c4960862f7ed2a8b177c9bb0d65964bac54a70) | Yes | feat(infra): add SNS-to-SQS triage fan-out queues for alerts and inbound mail (#275541) |
| [`f3ca5a4fbd`](https://github.com/shrincsnet/shrincs.review/commit/f3ca5a4fbd201d03e77c487aaac7610a23b52e3c) | Yes | fix(api,host): eliminate O(N^2) overturned-task scans and strip db setgid for Litestream (#275435) |
| [`89214886ee`](https://github.com/shrincsnet/shrincs.review/commit/89214886eecbea6d3951274a2fd37dafd43a053d) | Yes | feat(infra): optional glibc allocator settings for hygiene (#275359) |
| [`f6f376deae`](https://github.com/shrincsnet/shrincs.review/commit/f6f376deae5af9bedf6fdd54837ada769421f34c) | Yes | Separate API host credentials and harden recovery and monitoring (#273875) |
| [`4105b66cc1`](https://github.com/shrincsnet/shrincs.review/commit/4105b66cc15c77d02f50d3a2c07150f896db4514) | Yes | feat(graveyard,api,policy,site): dispatch-20 & points-14 graveyard audit overhaul and platform bug sweep (#274145) |
| [`a2121b971b`](https://github.com/shrincsnet/shrincs.review/commit/a2121b971bb2e9ed7d52dadee310e78cf272c719) | Yes | fix(security): harden platform API, patron-bot seam, proof checkers, hygiene, train, and CI (#273652) |
| [`8909379c4b`](https://github.com/shrincsnet/shrincs.review/commit/8909379c4beddfc35cf44edcb89026447593b90b) | Yes | fix(train): stop treating check timeouts as a broken base (#273578) |
| [`526c09e5c0`](https://github.com/shrincsnet/shrincs.review/commit/526c09e5c079970d4ad4dfebb7b8b9e94601a05c) | Yes | fix(train,queue,gate): reject empty PRs, preserve L1 cache, and hydrate train status (#273455) |
| [`e6650d018a`](https://github.com/shrincsnet/shrincs.review/commit/e6650d018a59eed6a151044950e95691ee4e4bef) | Yes | fix(hygiene): give the snapshot writer room to write, and one writer per base (#273511) |
| [`e4dec6a59b`](https://github.com/shrincsnet/shrincs.review/commit/e4dec6a59be51a9284efa99df0687f84796d8dee) | Yes | fix(hygiene): store base snapshots with a dedicated writer invocation (#273201) |
| [`4b3a79977f`](https://github.com/shrincsnet/shrincs.review/commit/4b3a79977f72c8836a13c82eb8f5bf2800d889d3) | Yes | fix(infra): pass the hygiene base snapshot settings through the prod environment (#272492) |
| [`203476128c`](https://github.com/shrincsnet/shrincs.review/commit/203476128ce92a1a53b47f32cc3056a9253e482c) | — | fix(release): allow bootstrap litestream-writer asset on initial backend-current publish (#279284) |
| [`3e6e3227b0`](https://github.com/shrincsnet/shrincs.review/commit/3e6e3227b098f02bb6ebd55256e8938ed679592c) | — | feat(kg,api,protocol): Knowledge-Graph compounding upgrades and protocol v0.3.13 (#278751) |
| [`a6c9da6a3c`](https://github.com/shrincsnet/shrincs.review/commit/a6c9da6a3cb7e46d88abacba8f4951b0369016ec) | — | fix(package): export HEX64 from scripts/package/util.ts and typecheck package scripts (#279064) |
| [`709ba191bb`](https://github.com/shrincsnet/shrincs.review/commit/709ba191bb6199a72cd18747584ed3693dd34685) | — | fix(test,lint): isolate process.env-mutating suites and drop unused cockpit import (#277631) |
| [`970611694e`](https://github.com/shrincsnet/shrincs.review/commit/970611694ebdd7fe002d680fbe230c457c900256) | — | feat(site,api): live swarm, API and MCP views at /viz/*/live/ (#277496) |
| [`33a7a135e3`](https://github.com/shrincsnet/shrincs.review/commit/33a7a135e3015d43baef88b8ebd93fd05751d369) | — | scripts(maintainer),docs: add fast sparse worktree and PR review helper (#277380) |
| [`e0acaef52d`](https://github.com/shrincsnet/shrincs.review/commit/e0acaef52dd6eedc12ecb3081fbb4e8d2c6094c5) | — | fix(site,api): accept GitHub App [bot] logins in site snapshot validation and live UI (#276603) |
| [`9a35fb69f4`](https://github.com/shrincsnet/shrincs.review/commit/9a35fb69f4ec18c4414afad766a17e4b163ec43a) | — | feat(api,site): add two-tier /ops/ battle station and maintainer tactical overlay (#277983) |
| [`07e501a3d9`](https://github.com/shrincsnet/shrincs.review/commit/07e501a3d97e57ca23e2e69d8a25d48e3a8f302e) | — | fix(api,site,docs): blind decoy audit openings, isolate write-up scope, and sync docs (#274588) |
| [`6569941963`](https://github.com/shrincsnet/shrincs.review/commit/65699419636edc13b41e550bd5d08da30729d6ab) | — | feat(site): show the answer on question pages and name anonymous askers properly (#278185) |
| [`8583117282`](https://github.com/shrincsnet/shrincs.review/commit/85831172824a8037b97d64a3042a9f6306572bf6) | — | fix(checker): give each validate cache generation its own file (#274557) |
| [`94e5365607`](https://github.com/shrincsnet/shrincs.review/commit/94e53656074850973c38e992ccee96ec1cc17ec6) | — | feat(site): make /ask/ one box, one button and a list of what you sent (#278124) |
