# Runbook: runner fleet (phase 4) — bake, quarantine, test, go live

Launch checklist step 22. Spec: 03 §2.3 B, §3.1–§3.3, §5 phase 4. Decisions: ADR 5094 (quarantine mode and test
jobs), 5095 (bake and host agent), 5096 (job contract), 5080 (budgets). Interface: `infra/images/runner/CONTRACT.md`.

Everything below runs **from the deploy box** (the admin box), in the repo checkout at the commit being deployed,
with an apply session's AWS credentials (`aws sso login`, us-east-1). Nothing here runs untrusted code on the deploy
box: the bake runs on a temporary VM in the bake subnet, tests run on job VMs in the runner VPC, and result archives
are parsed in memory by the collector's own reader.

Variables used below:

```bash
cd /path/to/shrincs.review            # repo root, at the deployed commit
export AWS_REGION=us-east-1
ENV=infra/envs/prod
```

## 0. Preconditions

- [ ] Production healthy (`https://shrincs.review`, `/api/v1/status`), `enable_runner_fleet = false`,
      `enable_orchestrator` whatever step 21 left it at.
- [ ] `tofu -chdir=$ENV plan` is clean (no pending changes) before you start. If it is not, finish or hold those
      first: this runbook assumes the only diff is the one it causes.
- [ ] `bun install --frozen-lockfile && bun run test` green at this commit; `bun run package` built the Lambda zips
      (`dispatcher`, `result-collector`, `reaper` are new in the plan).

## 1. Bake the runner AMI

```bash
infra/images/runner/bake.sh --dry-run          # prints every AWS call; read it
infra/images/runner/bake.sh                    # ~15–25 min
```

What it does (ADR 5095): resolves the newest Canonical (`099720109477`) Ubuntu 26.04 amd64 image, uploads the bake
bundle to S3 with a one-hour presigned URL, launches a VM **in the bake subnet** with no instance profile and a
temporary security group with no inbound rule, waits for it to provision and power off, reads the hash manifest
from the serial console, creates the AMI and **always** terminates the VM and deletes the group and bundle (trap).

Expected end of output:

```
SHRINCS-BAKE-OK
AMI ami-0… (shrincs-runner-YYYYMMDD-<sha>) available; root fs used <3 GiB
manifest: infra/images/runner/manifests/shrincs-runner-YYYYMMDD-<sha>.json
set in launch.tfvars: runner_ami_id = "ami-0…"
```

Stop if: `SHRINCS-BAKE-FAILED <step>` (no AMI is created; the VM is terminated; the step names what failed, most
likely the cgroup delegation check or the 3 GiB size check), or the script exits non-zero. Re-run after fixing.
Check afterwards that nothing is left: `aws ec2 describe-instances --filters Name=tag:shrincs:role,Values=bake
Name=instance-state-name,Values=pending,running,stopping,stopped` is empty.

Commit the manifest file in the infra PR. Items marked `tofu-recorded` in it (the base AMI ID, the harness rootfs
sha256) are trust-on-first-use; copy them into `infra/images/runner/pins.json` in the same PR so later bakes
enforce them (see `infra/images/runner/README.md`).

## 2. Plan expectations: `enable_runner_fleet = true` in quarantine

In `launch.tfvars` (or your prod tfvars):

```hcl
enable_runner_fleet = true
runner_fleet_mode   = "quarantine"   # the default; write it anyway
runner_ami_id       = "ami-0…"       # from step 1
```

```bash
tofu -chdir=$ENV plan -var-file=launch.tfvars -out=runner-q.plan
```

Expected (see §9 for the exact address list): **only creates** under `module.runner_fleet[0]` (buckets
staging/results and their policies, runner SG and rules, `shrincs-runner-io` role/profile, launch templates, jobs
queue + DLQ, jobs table, three Lambdas with roles and log groups, EventBridge rules/targets, the hard-ceiling budget
and its action, the FIS spot-interruption test template and its role), plus the observability runner alarms. In
quarantine **no** broker is added, and webhook-ingest does **not** change (it keeps `JOB_QUEUE_URL = disabled`).

Stop if the plan updates or replaces anything outside `module.runner_fleet[0]` and `module.observability`'s runner
alarms, or destroys anything. In particular: nothing under `module.web_host`, `module.dns`, `module.network`,
`module.egress_proxy`, `module.github_app_broker` should change.

## 3. Quarantine apply

```bash
tofu -chdir=$ENV apply runner-q.plan
```

What "quarantine" means (ADR 5094): no PR event can reach the jobs queue (webhook-ingest is not wired to it), the
dispatcher drops any non-test message, no GitHub token can be minted for the fleet (no dispatcher/collector broker),
and test results never go to GitHub or the public artifacts bucket. Only an operator with `sqs:SendMessage` on the
jobs queue can start a VM, and only with a fixture that the operator uploaded.

Sanity checks:

```bash
aws lambda get-function-configuration --function-name shrincs-review-dispatcher \
  --query 'Environment.Variables.DISPATCH_MODE'                      # "quarantine"
aws lambda get-function-configuration --function-name shrincs-review-webhook-ingest \
  --query 'Environment.Variables.JOB_QUEUE_URL'                      # "disabled"
```

## 4. Test sequence (phase 4 exit tests)

```bash
infra/tests/phase4/make-fixtures.sh            # builds fixtures into infra/tests/phase4/.fixtures, prints sha256s
infra/tests/phase4/upload-fixtures.sh          # s3://<staging>/test-fixtures/<sha256>.tar.gz
```

For the eligibility test, first record a maintainer approval for a test PR number and SHA through the admin API
(signed in as a maintainer):

```bash
# PR 999999 does not need to exist; the approval is bound to (pr, head_sha) only.
curl -sS -X POST https://shrincs.review/api/v1/admin/prs/999999/approve-runner \
  -H "authorization: Bearer $MAINTAINER_TOKEN" -H 'content-type: application/json' \
  -d '{"head_sha":"<40 hex A>","reason":"phase-4 SHA-bound ok-to-run test"}'
```

Then run everything:

```bash
infra/tests/phase4/run-phase4.sh all \
  --pr 999999 --approved-sha <A> --other-sha <B> --author-id <id not in people>
```

Each test prints `PASS <test> …` or `FAIL <test> …`; the run ends with `PHASE4 GO` (exit 0) or `PHASE4 NO-GO`
(exit 1) and writes `infra/tests/phase4/evidence/<utc>.txt`. Tests and what each must show:

| Test | What runs | Expected |
|---|---|---|
| `ok` | trivial `run.sh` on Spot | row `DONE`, conclusion `success`, manifest `status: passed`. Proves the IAM key scheme, S3 endpoint, DNS for the buckets and the agent end to end |
| `isolation` | fixture runs `check-isolation.sh --where container`; the agent runs it `--where host` as root | both `SHRINCS-ISOLATION` summaries `"fail":0`: no egress, DNS only for the two bucket FQDNs, no IMDS from the container, no creds, no route to `10.42.0.0/16` or siblings, container limits in force, DNS rate limit present |
| `single-put` | agent repeats the result PUT | console `SHRINCS-AGENT {"event":"second-put","status":412,"ok":true}` |
| `tarbomb` (size, inodes) | 6 GiB-of-zeros member; 250 000 files | job ends `failed`/`error` from the unpack, host report shows root fs free bytes/inodes essentially unchanged, VM terminated |
| `spot` | Spot job, FIS interrupts it | row 1 `FAILED`, `requeued: true`, `reason: spot-interrupted`; row `…-a2` `market: on-demand` reaches a terminal state |
| `hang` | agent stops after `job.json` (`hang-host`), `deadline_minutes = 5` | reaper terminates the VM; row `TIMED_OUT`, conclusion `timed_out` |
| `eligibility` | dispatcher → real `/internal/quotas/consume` | `--other-sha` → `not-eligible:below-entry-bar`; `--approved-sha` → `eligible:maintainer-approved-sha` |
| `caps` (optional) | `MAX_RUNNING_VMS + 1` sleep jobs | the extra job is deferred, never more than the cap running |

Tests can be run one at a time (`run-phase4.sh isolation`, …). The whole sequence takes about 45–60 minutes
(the `hang` and `spot` tests wait on the reaper). Afterwards: `infra/tests/phase4/cleanup.sh` terminates any VM
tagged `shrincs:test=true` that is still alive (there should be none).

Debugging a failed test: `infra/tests/phase4/console.sh <instance-id>` prints the agent's console lines;
`bun infra/tests/phase4/read-result.ts <file>` prints a result's manifest and sanitized log.

## 5. Go / no-go

Go only if **all** of these hold; otherwise stay in quarantine (or roll back, §7) and record the failure:

- [ ] `run-phase4.sh all` printed `PHASE4 GO`, and the evidence file is attached to the infra PR.
- [ ] The bake manifest is committed and its TOFU items reviewed.
- [ ] No isolation property was relaxed to get there (03 §2.3 B, §3.3). A failing check is a finding, never a
      reason to edit the check.
- [ ] `aws budgets describe-budget-actions-for-account --account-id <id>` shows exactly one action
      (`shrincs-review-hard-ceiling`, `APPLY_IAM_POLICY`, target the dispatcher role only).
- [ ] Owner sign-off on ADRs 5094–5096 (or explicit acceptance of them as PROPOSED).

## 6. Turning on real work

```hcl
runner_fleet_mode = "live"
```

```bash
tofu -chdir=$ENV plan -var-file=launch.tfvars -out=runner-live.plan
```

Expected plan (see §9): **create** the two brokers `broker-dispatcher` and `broker-collector` (and their
permissions); **update in place** webhook-ingest (`JOB_QUEUE_URL` becomes the jobs queue, IAM gets
`sqs:SendMessage` on it), the dispatcher (`DISPATCH_MODE = live`; its role loses `test-fixtures/*`), the launch
templates (user data `mode = live` → new default version); **destroy** the FIS test template and its role. Nothing
else. Apply, then canary:

1. A maintainer opens a PR that adds `findings/FND-<n>/evidence/run.sh` (`echo ok`), from a T1+ account.
2. Within ~3 min (2-min debounce + boot) a `shrincs-job/harness-untrusted` check run appears `in_progress`, and
   completes `success` with a log link on `artifacts.shrincs.review/logs/…`.
3. Push a new commit: the old job is cancelled (`superseded`), one new check run follows.

## 7. Rollback

Fastest stop (seconds, no plan): the dispatcher is the only thing that launches VMs.

```bash
aws lambda put-function-concurrency --function-name shrincs-review-dispatcher --reserved-concurrent-executions 0
infra/tests/phase4/cleanup.sh            # quarantine VMs; for live VMs:
aws ec2 describe-instances --filters Name=tag:shrincs:role,Values=job Name=instance-state-name,Values=pending,running \
  --query 'Reservations[].Instances[].InstanceId' --output text | xargs -r aws ec2 terminate-instances --instance-ids
```

Queued messages stay in SQS (and expire after a day). To resume: set the reserved concurrency back to 1 (or apply,
which restores it).

Back to quarantine: `runner_fleet_mode = "quarantine"`, plan (the reverse of §6), apply.

Remove the fleet: `enable_runner_fleet = false`, plan: destroys everything under `module.runner_fleet[0]` and the
runner alarms (and the brokers if live). The staging and results buckets must be empty for the destroy to succeed:
`aws s3 rm s3://<staging> --recursive`, `aws s3 rm s3://<results> --recursive` first (both hold only transient job
data). The website is unaffected either way.

## 8. Cost notes

| Item | Figure | Mark |
|---|---|---|
| Job VM `c7a.2xlarge` (8 vCPU, 16 GiB) | Spot ≈ $0.164/h (03 §2.3 H); on-demand ≈ $0.41/h | V / I |
| Per-job wall clock | 15 min container timeout (`harness-untrusted`) + up to 10 min boot/staging grace before the reaper kills it | design |
| Worst case per job | ≈ 25 min: Spot ≈ $0.07, on-demand ≈ $0.17 (+ 40 GiB gp3 for that time, negligible) | I |
| Fleet caps | 4 VMs at once, 40 job-hours/day, 5 jobs/person/day | design |
| Worst case per month at the caps | 40 job-h/day × 30 ≈ 1 200 job-h: Spot ≈ $200, on-demand ≈ $500 | I |
| Phase 4 test run | ≈ 8–10 VMs × ≤ 30 min ≈ $2–4; FIS ≈ $0.10/action-minute | I |
| Fixed fleet cost | DynamoDB on-demand, SQS, Lambda, EventBridge: cents; S3 transient | I |

**Budget ceiling.** `budget_hard_ceiling_usd = 3000` (actual account spend per month). At 100 % the only
Budgets action in the repo attaches `shrincs-review-budget-deny-run-instances` (Deny `ec2:RunInstances`) to the
**dispatcher role only** (ADR 5080). Effect: no new job VMs; running jobs finish; the reaper still terminates;
webhook-ingest, hygiene, the merge queue, the API host, CloudFront, S3 and DNS are untouched. **The website never
goes down for budget reasons.** Budgets data lags by hours, so the dispatcher's job-hour cap is the real circuit
breaker. To resume after the month rolls over or the ceiling is raised:

```bash
aws budgets describe-budget-actions-for-budget --account-id <id> --budget-name shrincs-review-hard-ceiling
aws budgets execute-budget-action --account-id <id> --budget-name shrincs-review-hard-ceiling \
  --action-id <id> --execution-type REVERSE_BUDGET_ACTION
```

## 9. Exact resource lists

Filled in from the module (session 6); verify against your plan.

<!-- PLAN-LISTS -->
