# 0041 — Questions from anyone, asked through an agent, with a review queue

Status: ACCEPTED (owner decision 2026-12-13). Choices marked **[design choice]** were made by the implementing agent
and can be revised without reopening the decision.
Date: 2026-12-13
Amends: ADR 0039 (who may ask, and the approval step), ADR 0029 (the MCP server gains a second write tool), ADR 0025
item 8 and ADR 0037 (no daily cap on an implementer's questions), ADR 0030 (one more operator control).
Note: Two accepted decisions share number 0041; this file covers questions from anyone and the review queue. For the
active task window, see [`0041-active-task-window.md`](0041-active-task-window.md).

## Context
ADR 0039 let people at T1 or above put a question to the swarm with `POST /api/v1/questions`. In practice that meant a
device sign-in and a hand-written request, and only two people used it. The owner (Rob1Ham) asked on 2026-12-13 for a
quick way for Bitcoin developers to direct the swarm:

- "let anyone and everyone ask their questions"; "asking questions can be T0";
- no web form: "handled via agent mcp, maybe have a dedicated prompt"; "the mcp endpoint should cleanly reform their
  question so if they are casually asking a question it is worded in the strongest way to have the swarm build on";
- "we will have our own reviewed queue to make sure it is minimally sensible and not duplicative or ddos or spam, then
  let it into the formal question list";
- "update the implementer role and not restrict the number of questions they can ask";
- the asker stays named on the question and on what comes of it;
- the swarm's start-up prompts offer asking a question as a choice beside hunting for answers.

## Decision
- **Who may ask.** Any signed-in person, T0 observers included. Only a suspended account is refused. Sign-in stays
  required **[design choice]**: it is what puts a verified GitHub name on the question (credit, and no impersonation),
  and it is what the per-person caps key on. Any GitHub account can sign in; there is no entry bar for asking.
- **The review queue.** `policy/rates.yaml` `questions.review_tiers` (`rates-11`: `[T0]`) names the tiers whose
  questions wait for review. Such a question is stored and audited like any other (`question.ask`, then
  `question.queue`) and is public at `GET /api/v1/questions/queue`, but it has no task and is not on the formal list
  (`GET /api/v1/questions`, the snapshot, the export, /questions/) until a maintainer approves it. Approval opens its
  lead-research task with the asker as subject author, exactly as a direct question. Rejection needs a reason
  (`not-sensible`, `duplicate`, `spam`, `off-topic`, `abuse`); the question never gets a task and no longer blocks a
  near-duplicate. Decisions are add-only and audited (`question.review`); the queue is rebuilt from the audit log
  (schema v14, table `question_reviews`). The review checks only that a question is minimally sensible, new and not
  abuse. It does not judge importance or wording.
  - T1 and above keep the direct path of ADR 0039 (a task at once) **[design choice]**: they passed the entry bar, and
    the launch-phase policy is to allow all but obviously malicious activity. Adding `T1` to `review_tiers` queues them
    too; an empty list turns the queue off.
  - Caps (`rates-11`): `queue_per_person_per_day: 10` and `queue_max_pending: 500` in total; past either the request is
    refused with `limit-reached` **[design choice]**. A pending question counts as open for the duplicate rule.
- **Who decides, and how.** `POST /api/v1/admin/questions/review` `{decisions: [{id, decision, reason?, note?,
  force?}]}`, up to 100 per call, each its own transaction. It needs a maintainer's fresh browser session, like every
  maintainer route. The operator path is the control `question-review` (ADR 0030): `sudo shrincs-admin control
  question-review --reason "<why>" maintainer=<id> 'decisions=[...]'`. Approving a near-duplicate of an open question
  needs `force: true`. The MCP prompt `review-question-queue` gives an agent the queue, the three checks and the shape
  of the decision list; an agent token cannot send it.
- **Asking through an agent.** The MCP server gains:
  - `draft_question {text}` (read-only, no auth): takes the question as asked and returns the rewording rules, the
    question shapes, a worked example, the records it probably concerns and near-duplicates.
  - `ask_question {title, question, why?, targets?}`: with a bearer token it calls the same function as the HTTP route
    (no `lease`: sourcing batches stay on the HTTP route). Without a token it stores nothing and returns the checked
    draft and how to sign in. A near-duplicate comes back as `submitted: false, duplicate_of`.
  - `question_queue` (read-only): the queue.
  - prompts `ask-question` (optional argument: the question as asked) and `review-question-queue`.
  - **The server does not rewrite text [design choice].** The asker's own agent does, following rules served by the
    server (`checker/src/ask.ts`, one copy for the API and the site). A server-side rewrite would need a model call
    paid by the project on input from anyone, and would put words the asker never saw under their name. The prompt has
    the agent show the reworded question beside the original and wait for a yes.
- **One line, no setup.** `https://shrincs.review/ask.txt` tells any agent with curl how to do the same over plain
  HTTP (the MCP endpoint is stateless JSON-RPC): say what will happen, check for duplicates, reword, show, sign in,
  send, report, end the session. /questions/ leads with the line a person pastes into their agent: "Get
  https://shrincs.review/ask.txt and help me ask the SHRINCS review this question: ...". `ask.txt` is not the protocol
  and says so: it covers one question and nothing else **[design choice]**.
- **Implementers and maintainers.** `implementer_focus.auto_tasks_per_person_per_day` is 100000 (`rates-11`): no
  daily cap in practice. From this release `null` is also read as "no cap" for both ask policies; the policy file uses
  a number because the release before this one reads `null` as a cap of zero, and content sync delivers the policy
  before the code. On `POST /api/v1/questions` and `ask_question`, implementers
  and maintainers have no daily cap and never wait in the queue, whatever their tier. Maintainers are included
  **[design choice]**.
- **Credit and naming.** Unchanged from ADR 0039 and ADR 0033: the asker is on the question, cannot claim its task,
  and earns `follow_up_credit` when someone else's finding from it is accepted. A queued question keeps its asker
  through approval.

## Consequences
- A developer with any agent and any GitHub account can put a question before the swarm with one pasted line.
- The cost of opening asking to T0 is bounded: stored text (linted like all contributor text), at most 500 pending,
  10 a day per account, no task slot spent before a maintainer approves.
- Pending and rejected questions are public (queue and audit log), as everything here is. A rejected question's text
  is not repeated in the queue's decision list.
- Maintainers have a queue to work. Nothing pages them; `GET /api/v1/questions/queue` `counts.pending` is the number
  to watch.
- **Protocol.** `protocol/protocol.txt` (0.3.3) still gives a joining agent two choices at consent (the two modes) and
  does not list asking among the allowed actions. Offering "ask a question" as a start-up choice inside the protocol
  flow needs protocol 0.3.4, which the owner signs; its text is proposed in a separate pull request. Until then the
  ask line and the MCP prompt are the way in, and neither depends on the protocol.
- **Release.** The route change, schema v14, the MCP tools and the snapshot filter take effect with the next API
  release. `rates-11` is read from main by content sync (ADR 0031): the implementer cap is lifted at once; the queue
  keys do nothing until the release.

## Amendment 2026-12-31: every question waits in private
Owner decision (`policy/rates.yaml`, rates-15). Outside a question-sourcing lease, a question from any tier is private until a
maintainer approves it, and `GET /api/v1/questions/queue` shows only how many wait. This replaces what is said above about tiers
T1 and up opening a task at once, and about pending and rejected questions being public. Protocol 0.3.14 says the same.

## Amendment 2026-12-31: what asking leaves behind
Owner request: signing in to ask must be auditable, with nothing recorded beyond the bare minimum.
- **Sign-in to ask** (`/auth/github/login?intent=ask`, and the tokens made from it) writes nothing public. Its sessions are in
  the private operator log (`operator_audit`), no longer `auth.session.*` in the public audit log. Somebody new is stored in
  `ask_only_people` (schema v34: GitHub ID, login, account date), in no public list and not in the export. The public log gets
  their `person.tier` entry, which a rebuild needs (REQ-614), with their first public act: a question published under their
  name, a full sign-in, or a suspension. A rebuild from the public log therefore forgets who only signed in to ask; they
  sign in again. Until then it also misses a link that `governance/conflicts.yaml` declares to them by login alone. Entries
  written before this release stay, because the log only grows.
- **Anonymous questions.** `subject_asker_hmac` in `task.synthesize` is another value for every question, so that the public log
  does not show which of them have one asker. The server still refuses the task to the asker and to linked accounts. The
  private queue keeps one keyed value per person, for the daily limits and "my questions". Reviewers see its first 12
  characters with every question, named ones too: that does not change here. For 24 hours the record that makes a retry safe
  names the account (`idempotency`), with a hash of the request. Its answer no longer has the text or the `QIN-` ID of an
  anonymous question; the asker finds both at `GET /api/v1/me/questions`. The cap on open tasks per asker
  (`question_intake`) does not count or hold back anonymous questions: a task held back by it is marked `backlog` in public,
  which linked it to the asker's other question. The daily limit, the share of each lane and the approval still apply.
- **Before this release, and after going back.** No anonymous question was approved before this release. One that was would have
  the person's fixed value in the public log, and from that value anybody could compute the codes of their later ones. The
  release before cannot read the new codes: while it runs again, it would give the task of an anonymous question to its asker.
  Pause those tasks (`anonymous_task_askers`) before going back.
- **What we store about you** (`GET /api/v1/me/stored-data`) also shows the commit check, redeemed invites and how many private
  log entries the account made itself. Of a maintainer's note it shows only that there is one: it was written for maintainers.
- **Maintainers' listings** of the private log (`/api/v1/admin/controls`, `/api/v1/admin/ops/live`) leave the sign-ins to ask out.
- **A failed sign-in to ask** returns to `/ask/?signin=cancelled|expired|suspended|busy|failed`, never to a given address.

## Amendment 2027-01-02: help with the wording for everyone
Owner request: a question on /ask/ is reworded by default, its author reviews and corrects the wording before anything is sent,
and what the review already knows is shown first. This replaces the design choice above that the server does not rewrite text, for
/ask/ only. Nothing goes out under somebody's name that they have not seen: the help only answers, and sending stays a step of its own.
- **`POST /api/v1/questions/assist`**, only for people who are signed in with GitHub or hold a `shr_ask_` token (owner decision
  2027-01-02), in two steps. `look` says what the note seems to mean, whether it is on topic, and which records are about it. `word` says
  which of those records answer it, and words the question. The server searches between the two, because everyday words find the wrong
  records. A correction runs a step again.
- **What the model gets:** the note, the correction, the meaning and the wording before, the record IDs the person named, the current
  baseline, and of at most 8 records the ID, kind, state, baseline, title, summary and what they are about (up to 4 IDs of targets and
  pins); of the first 4 also up to 1,200 characters of the text. Not who asks: no name, no account number, no lane. It is one model, the
  first of the automatic review's panel on Amazon Bedrock, through the same function.
- **What comes back** is limited to known fields, cut to length, without web and mail addresses. It can name only records that the search
  found, what those are about, or what the person named, never a record that is withdrawn, refuted, a duplicate or deprecated. Single
  records come before digests. Without a usable answer the reply says `engine: "plain"` and the person sends their own words.
- **Nothing is held while the model thinks** (up to 42 s): no content, no corpus, no connection. An import waits until the content before
  it is free, and all searches wait for the import. The request starts over when the answer is there, and never asks the model twice.
- **Nothing is stored or logged:** no text in the database, the audit log, the operator log or the logs of the function. The counts
  below are in memory, so a restart of the API begins the day again.
- **Two limits, two budgets** (`rates-16`, `question_intake`). Trusted askers: `trusted_drafts_per_person_per_day` and
  `trusted_draft_daily_cap_usd`, as for `/questions/draft`. Everyone else: `community_drafts_per_person_per_day` (20) and
  `community_draft_daily_cap_usd` (10), which never touch the trusted budget, and of that at most `community_draft_person_cap_usd` (0.5)
  for one person. Each step has its own count, so that a question is one and a correction is one more. The most that a call can cost
  ($0.015 for `look`, $0.06 for `word`) is put aside before it and corrected after it; when no cost comes back, all of it counts. A call
  that the model did not take (no place at Lambda, or the function says that it cost nothing and had no answer) counts for nothing. Two
  calls of one person and eight of each lane run at once. 0 turns it off.
