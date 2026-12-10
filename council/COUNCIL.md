<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault council loop, adapted from ~/workspace/sovereign-council/COUNCIL.md for Phoenix + Gemini + Glenn. Install-only scaffold: the loop has NOT run. -->
# The Sovereign-ScanVault Council — AI collaboration over artifact chains

Version: 0.1.0. Companion: `../artifact-chain/CHAIN.md` (the chain).
Scaffold: the generic artifact-chain scaffold (intent → spec →
plan → diff → PR → incident record). This document is the loop
that runs *between* AIs on top of that chain. Nothing here changes
the chain's gates; it assigns the passes to different agents and
states what each pass may do alone.

**Honest status: install-only. The council-chain pilot has NOT
run and NOT passed for ScanVault — the Pathfinder pilot bar is
0 of 2 full turns, and no ScanVault turn has been run at all.
These files install the loop; they do not run it. Files alone
do not run the loop — an agent must run each turn, and Glenn
must approve each gate.**

## The partners

- **Phoenix (Muse)** — this VM. Research, specs, reviews,
  verification against the remote, presentation to Glenn.
  Cannot build Android on this VM (no Android SDK here) and
  cannot run device gates; those are laptop / Moto G work.
- **Gemini (laptop, AntiGravity)** — Glenn's laptop. Has the
  repo checkout, Gradle/Flutter, and device access. Scaffolds
  the repo and builds where this VM cannot.
- **Glenn** — operator and merge gate. Owns decisions, the
  repository, and remote operations. Acceptance and approval
  are human acts.

No partner is assumed to share memory, state, or a chat session
with any other. The only shared state is the repo: chain
artifacts, decision log, branches, and PRs — plus the Drive
folder "Sovereign-ScanVault" for the governing PDFs and the
Markdown handoff, because PDFs mangle code when agents parse
them. That is deliberate — shared files are the one medium
every partner already reads and writes.

## Roles

Four roles. A role is a pass with a job and a signature, not a
person or a fixed model. The same model may fill different roles
on different passes, but never two roles on the same pass.

- **Drafter.** Writes the next artifact: intent from an idea,
  spec from an accepted intent, plan from an approved spec.
  Works only from the governing artifact and cited evidence.
  Signs every file it writes (author + model + timestamp in
  the file's origin line and in the decision log where a
  decision is involved).
- **Reviewer.** Checks a finished artifact or diff against the
  governing artifact and `review/REVIEW.md`. Writes findings
  only — dated files under `review/findings/`. Never edits the
  artifact under review, never edits `REVIEW.md` itself, never
  approves its own review.
- **Builder.** Implements an approved plan, task by task,
  fixing reviewer findings in the same PR. Owns the diff and
  its tests.
- **Gatekeeper.** Runs the machine gates (`chain_check`, CI
  evals) and assembles the presentation. The gatekeeper is
  usually the agent closest to Glenn (the one presenting),
  and it never approves its own build.

**The reviewer pass must differ from the builder pass.**
Different agent session, different model, or different
harness — at minimum a fresh context that has read the spec
and the diff but did not write the diff. A builder reviewing
its own work is not a review; it is a re-read. If only one
agent is available, the review pass runs as a separate session
with the builder's context excluded, and the decision log
records that honestly.

## Turn order

One change, one chain, in order. No step starts until the
previous gate is recorded.

1. **Originate.** Any partner (or Glenn) opens an intent.
   Status DRAFT. Glenn accepts the intent, or the drafter
   records why it is deferred. Acceptance is a human act.
2. **Draft spec.** Drafter writes `spec/<slug>.md` (DRAFT).
   Reviewer checks it against the intent: every problem
   addressed, every constraint honored, decisions required
   listed, acceptance criteria checkable. Findings go to
   `review/findings/`. Builder fixes.
3. **Approve spec.** Glenn approves the spec. Approval
   authorizes implementation task by task; the plan draft
   alone authorizes nothing.
4. **Draft plan.** Drafter writes `plan/<slug>.md` (DRAFT).
   Reviewer checks traceability (`chain_check` green is
   necessary, not sufficient) and proof per task. Findings,
   fixes, same loop.
5. **Build.** Builder implements on a branch, in a PR, fixing
   findings in the same PR. The machine gates run:
   `chain_check` and the CI evals (golden-path fixture must
   pass, broken fixture must fail, no unfilled placeholders).
   For ScanVault, the device gates are the spec's AT tests
   on the Moto G-class reference device — a CI pass alone
   never proves them.
6. **Review the diff.** Reviewer pass (different from builder)
   checks the diff against the spec, the safety paths, the
   billing boundary, failure behavior, and docs — the
   `review/REVIEW.md` passes. P0 findings block. P1 findings
   block unless Glenn defers one with a recorded reason.
   P2 findings are fixed or filed as a dated note.
7. **Present.** Gatekeeper assembles the PR plus a chat
   summary: what changed, what was verified and how, what is
   still unproven, what needs Glenn. Glenn is the merge gate.
   Nothing merges on a green check alone.
8. **Maintain.** A field report or anomaly opens a new intent.
   The loop restarts; the old chain stays readable in
   version history.

Re-entries: any partner may re-enter at the step whose artifact
is stale, but must say which step and why in the decision log.
Silent re-entry is a finding.

## Triggers — the honest limit

AIs cannot wake each other unaided. Every autonomous step needs
a trigger, and the trigger must be built, not assumed:

- **GitHub event (primary).** A push, PR open/synchronize, or
  review comment fires a webhook or a scheduled workflow that
  wakes an agent with the event payload: repo, branch, PR
  number, changed chain paths. The woken agent reads the chain
  state and takes exactly the next turn the loop allows, then
  stops. It does not poll, loop, or self-trigger. **Status:
  UNVERIFIED — no repo exists yet, so no webhook exists.**
- **Scheduled poll (fallback).** A cron wakes an agent on a
  schedule to check for unreviewed artifacts, open findings,
  or stale gates. Polling is the fallback because it spends
  attention whether or not anything changed; keep the interval
  coarse and the check cheap (`chain_status` + `chain_check`
  only). **Status: UNVERIFIED — no cron exists for ScanVault.**
- **Human handoff (always available).** Glenn pastes, forwards,
  or names the next step in chat. This is the trigger that
  always works, including on mobile, and the loop must never
  require anything else to make progress. **Status: this is
  the only working trigger today.**

What is NOT a trigger: one AI sending another AI a message in
some private channel. No such channel exists in this build, and
inventing one (a shared inbox, a bot account DM-ing itself)
would hide the audit trail. Everything a partner does must be
visible in the repo or in Glenn's chat.

## Signing convention

Every contribution carries three facts, in the artifact and in
the decision log:

- **Author** — the agent or human that wrote it (e.g.
  `phoenix`, `gemini`, `Glenn`).
- **Model** — the model that generated it, as reported by the
  harness (e.g. `muse-spark-1.3`). `unknown` is honest when
  the harness does not report one; inventing a model name is
  a finding.
- **Timestamp** — UTC, ISO 8601, at write time.

The decision log's `Signature:` bullet is the canonical record.
Manual entries must carry it too. A contribution without a
signature is treated as unsigned evidence: readable, but not
counted toward any gate.

## Gate rules

- `chain_check` green is required before a plan is built and
  before a PR merges. A red gate blocks; it is never waved
  through by the agent that produced the red state.
- All review findings are closed or explicitly deferred by
  Glenn with a reason recorded in the decision log.
  "Deferred" without a reason is open.
- Glenn approves the merge. No agent merges, pushes to
  `main`, force-pushes, or approves its own PR.
- The standing merge rule applies on top of the chain gates:
  CI verified green on the PR head AND MERGEABLE/CLEAN,
  drafts ready first, squash-merge, prune the branch only
  after confirming the merge succeeded, as a separate step,
  never chained; red stays open. No CI exists for ScanVault
  yet, so nothing merges until CI exists.
- The chain's own rules still apply: explicit-path git only,
  no committed secrets, synthetic data only in fixtures,
  Genesis header on new files, shell last resort with one
  verification at the end of a plan, and "prove the gate can
  go red" — every new check ships with a fixture or case
  that fails without it.
- A red gate, a failed check, or a reviewer finding never
  deletes work. Findings are fixed in the same PR or recorded
  as deferred with a reason. Deleting a finding file is a P0.
- Mark unknowns UNVERIFIED, not PASS. No placeholder `PASS`
  values anywhere in the chain.

## Bounded autonomy

AIs may do alone, without asking Glenn:

- Draft intents, specs, and plans; run checks; write findings.
- Open draft PRs on branches; push branch commits the PR needs.
- Fix reviewer findings in the same PR.
- Record decisions that the evidence compels (a check result,
  a verification outcome), signed.

AIs must not do without Glenn's explicit approval:

- Merge, approve, or close a PR; push to `main`; change a
  workflow file; change CI, permissions, billing,
  subscriptions, or account access.
- Send a message, email, or comment to any person on Glenn's
  behalf.
- Spend money, install software on Glenn's devices, or change
  device settings.
- Decide a destructive or irreversible action (delete,
  overwrite, share, publish) — those always confirm first.
- Present a plan or blueprint as final. Final means Glenn
  has seen the presentation and accepted it.
- Settle a decision that is Glenn's: the summary model, the
  final name, trader status, license, CI route (see
  `memory.md`).

When a step needs Glenn and he is unavailable, the loop parks:
the state is recorded (status board, decision log, PR), the
agent stops, and the next trigger resumes it. Parking is not
failure; silent progress past a gate is.

## Presentation step

A finalized plan or blueprint is presented, not just merged.
The presentation is a PR plus a chat summary containing:

1. What changed, in one paragraph, in Glenn's words where possible.
2. What was verified, with the command or check and its result —
   never "verified" without the evidence.
3. What is still unproven or unverified, stated plainly.
4. The decisions taken, with decision-log IDs.
5. What Glenn is being asked to approve, exactly.

Glenn approves, corrects, or rejects. A correction is a new turn
of the loop, not an edit to the presented record: the record
stands and the correction is appended.

## Failure handling

- **Red gate.** The loop stops at the gate. The builder fixes
  in the same PR; the reviewer re-checks. If the gate itself
  is wrong, that is a finding against the gate, fixed with a
  failing-first fixture proving the gate can go red.
- **Reviewer finds the intent itself wrong.** That is a
  reversal, not a rewrite. The reviewer records a dated
  decision-log entry (what changed, why, what it supersedes)
  and the loop re-runs the gates from the intent. The old
  wording stays in version history; the reason for the change
  of mind is the part that must survive.
- **A partner goes silent or errors.** Any other partner may
  pick up the next turn from the recorded state. State lives
  in the repo, so no partner's memory is load-bearing. The
  pickup is recorded as a signed decision-log entry noting
  the handoff.
- **Conflicting findings.** Two reviewers disagree: both
  findings stand, the conflict is recorded, and Glenn decides.
  Agents do not resolve reviewer conflicts by editing each
  other's findings.
- **Trigger storm.** If a webhook or poll wakes agents
  repeatedly with no new state, the trigger is disabled and
  the loop parks to human handoff until the trigger is fixed.
  Autonomy that spams is worse than no autonomy.
- **Execution-risk flag.** Hard stop. Stop that action
  cleanly — no retry, no route-around, no doing the same work
  through another tool — and report exactly what tripped and
  the resume point.

## Pilot plan

Pilot on this repo once the scaffold lands. Explicitly NOT on a
live repo with real users until the pilot passes.

Pilot scope, in order:

1. **Overlay install.** Place this foundation pack at the repo
   root. Verify: `chain_check` passes on the example chain,
   the decision log round-trips, a second install refuses
   without `--force`. **Status: UNVERIFIED — no repo yet.**
2. **Two-agent dry run.** Drafter (one harness) proposes an
   intent for a trivial change; reviewer (a different harness
   or session) submits findings; builder fixes; gatekeeper
   presents. All through the decision log. Glenn watches,
   approves nothing yet. **Status: NOT RUN.**
3. **Webhook trigger.** One GitHub event (PR opened) wakes the
   reviewer pass. Record whether the trigger fired, what the
   agent did, and where it stopped. **Status: NOT RUN.**
4. **Go/no-go.** Glenn decides whether the loop graduates to
   real work. The pilot's decision log is the evidence. If
   any step needed silent human repair, that is a finding
   against the loop, fixed before graduation — not worked
   around.

Pilot success criteria: two full turns completed with no
unsigned contributions, no gate bypassed, no message sent on
Glenn's behalf, and the presentation step delivered before any
merge was requested. **Current count: 0 of 2 full turns.**

## What this design deliberately does not include

- No HTTP MCP server, no hosted service, no shared inbox, no
  bot accounts. The wire is local stdio; the table is git.
- No autonomous merging, spending, messaging, or publishing.
- No Notion dependency.
- No new permissions model: the harness's existing read/write
  approvals govern every action, and the server adds no
  privilege — it can only write draft intents, decision
  entries, and finding files inside the chain root.
