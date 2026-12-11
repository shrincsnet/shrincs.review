# 5097 — Preview sites per branch, and the first AWS credential reachable from CI (GitHub OIDC)

Status: PROPOSED (needs owner approval: it changes the "no cloud credentials in CI" rule of 03 §2.3 D/E)
Date: 2026-12-11
Spec references: 03 §2.3 D ("no cloud credentials"), §2.3 E (workflows), §4.2 (roots), §5 (apply from the admin
box); ADR 5051 (site deploy mechanics), ADR 5052 (workflows), ADR 5072 (site 404), ADR 5083 (separate roots)

## Context
Site changes can only be seen on staging after they merge and the attested release reaches the site-deployer
Lambda. Reviewers want to look at a branch before that. The goal: pushing `preview/<name>` serves that branch's
fixture build (the same build e2e uses, `scripts/e2e-build.sh`) at `https://<slug>.preview.shrincs.review/`.

Until now no workflow could reach AWS at all: `scripts/test/workflows.test.ts` rejected any `AWS_` text, and the only
`id-token: write` was the attestation job. A preview upload from CI needs a credential.

## Options considered
1. **Build previews through the production path** (attested release, site-deployer Lambda). Keeps CI credential-free,
   but the deployer is built to move `main` forward only; teaching it branches widens the most sensitive path.
2. **Long-lived IAM user keys as Actions secrets.** Rejected: static secrets in GitHub, no branch scoping.
3. **GitHub OIDC to a narrow role in a separate root.** Short-lived credentials (15 minutes), trust tied to one
   repository and one branch pattern, permissions on one bucket.

## Decision
Option 3.

1. **Separate root `infra/envs/preview`** (state key `preview/terraform.tfstate`, like `envs/mail`, ADR 5083): a
   private SSE-S3 bucket `shrincs-review-preview-097610387654` (objects expire after 30 days), a wildcard
   certificate and wildcard A/AAAA aliases for `*.preview.shrincs.review` (new names only, `allow_overwrite = false`),
   one CloudFront distribution with OAC, 60-second TTLs, production's security headers and CSP (copied from
   `modules/web-host`, with a test that keeps them equal) plus `X-Robots-Tag: noindex, nofollow`. A viewer-request
   CloudFront Function maps the host label to the key prefix `/<slug>`, rewrites directory URIs to `index.html`
   exactly as production does, and answers 404 for any other host. Nothing in `envs/prod` or `modules/*` changes.
2. **The first AWS credential reachable from CI.** The root creates the account's GitHub OIDC provider
   (`token.actions.githubusercontent.com`) and the role `shrincs-review-preview-deployer`:
   - trust: `aud = sts.amazonaws.com` and `sub` StringLike `repo:shrincsnet/shrincs.review:ref:refs/heads/preview/*`,
     nothing else (no pull requests, no tags, no environments, no other repository or branch);
   - permissions: `s3:PutObject` and `s3:DeleteObject` on `<bucket>/*`, `s3:ListBucket` on the bucket. No
     CloudFront, no IAM, no other bucket.
3. **Workflow `.github/workflows/preview.yml`.** Only `push` to `preview/**` and `delete`. It gets the OIDC token with
   `curl` and calls `aws sts assume-role-with-web-identity` (no `aws-actions/*` action: none is on the reviewed pin
   list, and a new pin needs its own review). The repository build runs before the credential exists; the
   credential lives only inside the upload step's shell. Content types and cache headers come from the
   site-deployer's own `contentType()`/`cacheControl()`. The role ARN is the repository variable `PREVIEW_ROLE_ARN`.
4. **Slug rule** (`scripts/preview/slug.ts`): branch minus `preview/`, lowercased, runs of other characters become one
   hyphen, hyphens trimmed, at most 63 characters, empty fails. The CloudFront Function accepts exactly these labels;
   one test runs both.

### Why this is safe enough
- **Who can trigger it.** The `sub` claim is the pushed ref. Creating or pushing a branch in
  `shrincsnet/shrincs.review` needs write access, which only maintainers have; forks and pull requests never get a
  token with a `refs/heads/preview/*` subject. Anyone who can push a `preview/` branch can already change the code
  that runs in CI, so the role adds no new trust in people, only in AWS.
- **Blast radius.** One disposable bucket that serves only previews under a name that search engines are told not
  to index. The worst case is defacing or deleting previews, or storing up to the bucket's 30-day expiry. The
  production site, its bucket, the Task API, state, secrets and the deployer are out of reach. TLS-only bucket
  policy; CloudFront reads by OAC only.
- **Same headers as production**, so a preview cannot be used to show content with a weaker CSP under our domain.

### Why production stays on the attested-release path
Production content must be exactly what `main` built and attested (ADR 5051, 5091): the site-deployer verifies the
Sigstore bundle and moves only forward along `main`. A CI credential that could write the production bucket would
bypass that check for anyone with push access to any branch. Previews give no such right, and this ADR gives the
preview role nothing in the production bucket or distribution.

### One OIDC provider per account
IAM allows one OpenID Connect provider per URL per account. `envs/preview` owns it. Any later root that needs GitHub
OIDC must read it with `data "aws_iam_openid_connect_provider" { url = "https://token.actions.githubusercontent.com" }`
and must not declare a second `aws_iam_openid_connect_provider` (the apply would fail with `EntityAlreadyExists`,
and two roots would fight over it). `infra/tests/policy/preview.test.ts` checks that only `envs/preview` declares it.
Destroying `envs/preview` destroys the provider; move it first if another root depends on it by then.

## Consequences
- 03 §2.3 D/E's "no cloud credentials" now has one listed exception; `scripts/test/workflows.test.ts` names the two
  preview jobs and their scopes, and still forbids secrets, `aws-actions/*` and AWS text in every other workflow.
- **Branch deletion cannot get credentials as designed.** GitHub runs `delete` workflows from the default branch, so
  their OIDC subject is `ref:refs/heads/main`, which the trust above does not accept. The `delete` job tries, then
  warns and leaves the prefix to the 30-day expiry (or to an operator, runbook). Making deletes work needs an owner
  decision: for example a second, delete-only role trusting `ref:refs/heads/main` with `event_name` in a customised
  `sub`, or pruning orphaned prefixes from a later preview push.
- Missing paths on a preview return S3's 403 (OAC has no `s3:ListBucket`), not the site's 404 page: production's
  404 handling (ADR 5072) is a Lambda@Edge function in `modules/web-host` and is not copied here.
- Two branches whose names sanitise to the same slug share one prefix; the last push wins.
- Cost: cents per month (runbook).
