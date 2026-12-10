<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault artifact chain, adapted from ~/workspace/council-overlay/artifact-chain/CHAIN.md. -->
# The artifact chain — Sovereign-ScanVault

Adapted from Anthropic's AI-native SDLC playbook: each stage
produces a version-controlled, human-readable, machine-actionable
Markdown artifact, acceptance of one artifact triggers the next
stage, and human judgment concentrates at the decision gates.

## Stages

| Stage | Input | Output artifact | Gate |
|---|---|---|---|
| Plan | Idea, ticket, or alert | `intent/<slug>.md` | Originator accepts the intent |
| Design | Accepted `intent/<slug>.md` | `spec/<slug>.md` | Spec approved |
| Build | Approved `spec/<slug>.md` | `plan/<slug>.md` + diff / PR | Approval authorizes implementation |
| Test | Code changes | Verified diff | Tests / checks named in the plan pass |
| Deploy | PR | Merged commit + record | Review thresholds pass |
| Maintain | Field report / anomaly | New `intent/<slug>.md` | Anomaly exceeds the control band |

Six artifacts in all: intent, spec, plan, the diff with its tests,
the PR with its review findings, and the incident record that
opens the next intent. Version history is the audit trail.

## What each artifact is

- **Intent — the why.** Problem, proposed outcomes, affected
  users, constraints, open questions, non-goals. Anyone can
  originate one. One per change.
- **Spec — the what.** Technical requirements and expected
  behavior, decisions required, acceptance criteria, risks,
  explicit non-changes. Generated from the intent, applying
  the project's constraints as hard generation requirements.
  For ScanVault, the first spec is the MVP spec PDF in the
  Drive folder (22 pages, Dec 2026); later specs live here
  as `spec/<slug>.md`.
- **Plan — the how.** Files to change and where, order of
  work, proof per task. The agent works the plan until the
  checks pass. For ScanVault, the plan follows the spec's
  milestone order B1–B5, billing last.

## ScanVault-specific gates (on top of the generic chain)

- **Acceptance tests are the ship gate.** AT-01 to AT-14
  (spec §16) must pass on the Moto G-class reference device
  before the closed-test build is uploaded. AT-01, AT-04,
  AT-05, AT-07 are release blockers with no waiver. A CI
  pass alone never proves a device test.
- **AT-04 runs in CI** against committed OCR-text fixtures
  on every `extract/` change. A failed blocker test stops
  the release; it does not get reclassified as a known issue.
- **Standing merge rule:** CI verified green on the PR head
  AND MERGEABLE/CLEAN, drafts ready first, squash-merge,
  prune only after confirming the merge, never chained; red
  stays open. No CI exists yet, so nothing merges until CI
  exists.
- **Billing boundary:** any path that charges money is
  traced from trigger to effect in review. No weekly
  product is created at all (spec §13).
- **Privacy boundary:** any path that could move document
  content, OCR text, filenames, or extracted fields off
  the device is a P0 finding. Core features must work in
  airplane mode (AT-01).

## Evals: does the chain still work?

- **Chain-consistency check** (run before any merge): every
  spec requirement traces to at least one plan task and one
  check; every plan task traces to a spec requirement.
  Orphans on either side are findings.
- **Reversal rule:** an intent edit made after the first
  spec commit is a reversal. Append a dated entry to
  `decisions/DECISIONS.md` (date, author, reason, what it
  supersedes). Do not silently rewrite the old line — the
  reason for the change of mind is the part that gets lost.
- **Verification rule:** a claim is only as strong as the
  check named for it in the plan. Code review alone never
  proves runtime, device, or integration behavior.
- **Prove the gate can go red:** every new check ships with
  a fixture or case that fails without it.

## Adapting this scaffold

- The chain lives at the repo root as `artifact-chain/`.
  Pick one place; don't split the chain.
- Tighten `review/REVIEW.md` thresholds for the project's
  real risks (data loss, money, privacy) — the defaults
  here are a floor, not a ceiling.
- Hooks propose; humans dispose. Nothing here auto-commits,
  auto-pushes, or auto-merges.
