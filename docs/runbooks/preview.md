# Runbook: preview sites (`https://<slug>.preview.shrincs.review/`)

Who: the **operator**, on the admin machine, for the apply and the repository variable. Anyone with push access
creates and deletes previews. Design: ADR 5097. Root: `infra/envs/preview`. Workflow: `.github/workflows/preview.yml`.

Conventions as in `docs/runbooks/deploy-first-test.md`: a fresh clone of `main`, no coding agent attached, an
MFA-backed `aws sso login` session for account `097610387654`, region `us-east-1`.

## 1. Apply the root (once, and after changes to `infra/envs/preview`)

**Never while an apply of `infra/envs/prod` (or `infra/envs/mail`) is running.** The roots have separate state, but
they share the account, the hosted zone and the state bucket; run one apply at a time.

```
cp infra/envs/preview/preview.tfvars.example infra/envs/preview/preview.tfvars   # gitignored; defaults are fine
tofu -chdir=infra/envs/preview init
tofu -chdir=infra/envs/preview plan -var-file=preview.tfvars -out=preview.plan
tofu -chdir=infra/envs/preview apply preview.plan
```

Check the plan before applying. The first plan only **creates**: the bucket and its settings, the ACM certificate,
one validation CNAME and the `*.preview.shrincs.review` A and AAAA records, the cache and response-headers policies,
the CloudFront Function and distribution, the OIDC provider, the role and its inline policy. Stop if it shows any
update, replace or destroy outside `infra/envs/preview`'s own resources, or if:

- `aws_iam_openid_connect_provider.github` fails with `EntityAlreadyExists`: the account already has a GitHub OIDC
  provider. Do not delete it. Import it instead
  (`tofu -chdir=infra/envs/preview import -var-file=preview.tfvars aws_iam_openid_connect_provider.github arn:aws:iam::097610387654:oidc-provider/token.actions.githubusercontent.com`)
  and check that its client list is `sts.amazonaws.com`.
- a Route 53 record fails because it exists (`allow_overwrite = false`): someone created
  `*.preview.shrincs.review` by hand. Find out why before removing it.

ACM validation and CloudFront propagation take 15–30 minutes.

## 2. Set the repository variable

```
tofu -chdir=infra/envs/preview output -raw preview_role_arn
```

Repository settings, Secrets and variables, Actions, **Variables** (not Secrets): `PREVIEW_ROLE_ARN` = that ARN
(`arn:aws:iam::097610387654:role/shrincs-review-preview-deployer`). It is not secret. Pushes run `preview.yml` from the pushed branch; the `delete`
job only runs once `preview.yml` is on `main` (GitHub runs `delete` workflows from the default branch).

## 3. Create or update a preview

```
git switch -c preview/my-change
git push origin preview/my-change
```

The `preview` workflow builds the fixture site (`scripts/e2e-build.sh`, fixture content and API snapshot, not live
data) with `SITE_ORIGIN=https://my-change.preview.shrincs.review`, uploads it to
`s3://shrincs-review-preview-097610387654/my-change/` and sets the commit status `preview` with the link. Each push
replaces the whole prefix (stale files are deleted); CloudFront serves the new build within 60 seconds.

Slug rule (`scripts/preview/slug.ts`): the branch name after `preview/`, lowercased; every run of characters other
than `a-z` and `0-9` becomes one hyphen; leading and trailing hyphens dropped; at most 63 characters. `preview/Fix_Nav`
→ `fix-nav`. A name that leaves nothing (`preview/___`) fails the workflow. Two branches with the same slug share a
preview. Previews are `noindex, nofollow` and carry production's CSP and security headers. Unknown paths return 403.

## 4. Delete a preview

Delete the branch (`git push origin --delete preview/my-change`). The `delete` job removes the prefix when it can get
credentials. As designed today it cannot (ADR 5097: `delete` runs as `main`, and the role trusts only
`refs/heads/preview/*`); it warns, and the objects expire 30 days after their last upload. To remove a prefix now,
from the admin machine:

```
aws s3 rm s3://shrincs-review-preview-097610387654/my-change/ --recursive
```

## 5. Cost

Cents per month at expected use. ACM, IAM and the OIDC provider are free; Route 53 alias queries to CloudFront are
free and the zone already exists. S3: a fixture build is a few MB, so even ten previews cost well under one cent per
month in storage, plus a fraction of a cent of PUT requests per push. CloudFront: preview traffic stays within the
always-free allowance (1 TB, 10 million requests, 2 million function invocations per month); beyond it, function
invocations are $0.10 per million.

## 6. One OIDC provider per account

This root owns the account's GitHub OIDC provider. Any other root that needs GitHub OIDC reads it with
`data "aws_iam_openid_connect_provider"` and never creates a second one. Before destroying `infra/envs/preview`, check
that no other role trusts the provider (`aws iam list-roles` and look for `token.actions.githubusercontent.com` in
the trust policies); destroying the root deletes it.

## 7. Remove the whole preview stack

```
tofu -chdir=infra/envs/preview plan -destroy -var-file=preview.tfvars -out=preview-destroy.plan
tofu -chdir=infra/envs/preview apply preview-destroy.plan
```

Then delete the `PREVIEW_ROLE_ARN` variable. The bucket is `force_destroy`: its objects go with it.
