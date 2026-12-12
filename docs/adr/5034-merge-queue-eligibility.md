# 5034 — merge-queue eligibility and API calls

Status: PROPOSED
Date: 2026-12-10
Spec references: 01 REQ-751, REQ-752, REQ-753, REQ-755, REQ-762, REQ-564; 03 §2.3 D step 6, §3.2 (merge-queue row), T-31

## Context
The spec says merge-queue adds PRs "whose required checks pass" to GitHub's merge queue and never merges
platform PRs (REQ-753), while REQ-755 says CODEOWNERS-approved `baseline/` PRs are enqueued. GitHub REST has no
merge-queue endpoint.

## Decision
- A PR is enqueued only when all of these hold: it is open, not a draft, and based on `main`. It carries none of
  `hygiene:lease-unverified` (held until the reconciler links it, REQ-564), `hygiene:conflict`,
  `hygiene:superseded` or `kind:platform`. The newest `shrincs-gate` check run on the head SHA from App
  `shrincs-review-bot` is `completed/success`. It is not already in the queue. GitHub reports `mergeable: true`
  (not `dirty`), and the head SHA is unchanged since the check was read. It touches no platform path from
  `policy/paths.yaml` other than `baseline/**`.
- Enqueue uses GraphQL `enqueuePullRequest(pullRequestId, expectedHeadOid = checked SHA)`. Squash-only and
  batching (≤ 50 / 15 min) are repo merge-queue settings, not code. No approve, merge, push or ruleset call
  exists in the port.
- A typed `UNPROCESSABLE` refusal from the enqueue mutation skips only that PR. It counts toward the attempt cap.
  Other errors still surface. A refused PR never entered the queue: a relevant webhook or scheduled scan can try
  again when its missing check arrives.
- The existing queue-entry lookup also reads the PR's last two removal times. After one removal since the latest
  green gate, wait 15 minutes before retrying. After two, stop until a fresh gate passes (`queue-retry-limit`).
  This counts removals regardless of cause, including manual removals. A new head or a fresh PR evaluation can
  clear the hold. Check the group's per-PR reason codes first. PR gate runs carry `external_id: pr:<number>` so
  a different PR with the same commit cannot clear the hold. Older untagged gates remain eligible.
- Review and check webhooks target the named PRs. A fork check carries no PR numbers, and GitHub lists no
  PRs for a commit that exists only in a fork, so a gate check names its PR through `external_id: pr:<number>`
  (carried in the normalized event). The tag is only a pointer: the gate, the head SHA and every other
  condition are read from GitHub as for any other PR. A gate tagged for a merge group names no PR and ends
  the run without a further call. Untagged checks fall back to the commit's open PRs. Unresolved associations wait
  for the schedule. Destroyed groups do not trigger scans or a new gate.
- GitHub computes `mergeable` in the background, after the first read and again whenever `main` moves. PRs
  that read as unknown get one second look in the same run, after a 2-second wait, with the same checks,
  call budget and enqueue cap. Still unknown: they wait for the next run.
- The schedule is the backstop for what the webhooks miss: every 5 minutes (`merge_queue_schedule`). The
  retry wait after a removal stays 15 minutes of real time and does not follow the schedule.
- Scheduled scans walk creation-ordered pages, rotating the starting page on every scan and the starting
  row on each cycle. This spreads the default 120-call budget across the backlog even when one PR consumes
  many file pages. It is not a durable cursor: page boundaries can move; without a `last` link we start on
  page one. Each run attempts at most 50 enqueues by default.

## Consequences
- Measured on 2026-12-12 with the 15-minute schedule and about 60 record PRs opened per hour: every enqueue
  happened in a scheduled scan, because all record PRs come from forks and the commit lookup found none of
  them. Scans also skipped 14 to 23 PRs each as `mergeable-unknown`, which cost those PRs another interval.
  With the tag, a green PR is enqueued seconds after its gate; the worst case for a missed webhook is one
  5-minute scan.
- GitHub calls by merge-queue (same hour): about 300 for 4 scans and about 1,100 for 540 webhook runs that
  found nothing. Expected after: 600 to 900 for 12 scans, the same number of calls to enqueue each PR (now in
  the webhook run, not the scan), and no commit lookup for tagged gates. The bot installation's budget is
  shared with hygiene (about 3,900 calls in that hour), so a shorter schedule than 5 minutes needs a
  cheaper scan first.
- `broker-merge` must allow GraphQL with its token (contents:write + pull_requests:write are enough for
  `enqueuePullRequest`; UNVERIFIED against GitHub docs).
