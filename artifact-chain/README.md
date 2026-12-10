<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault artifact chain README, adapted from ~/workspace/council-overlay/artifact-chain/README.md. -->
# Artifact Chain — Sovereign-ScanVault

Intent → spec → plan → diff + tests → review → next intent.
Every stage produces a version-controlled, human-readable,
machine-actionable Markdown artifact; acceptance of one artifact
triggers the next stage; human judgment concentrates at the
gates instead of spreading across every step.

**Status: install-only scaffold. No repo exists yet, no chain
has run, no `chain_check` has passed. The first real record is
`intent/scanvault-mvp.md` and `decisions/DECISIONS.md` D-001.**

## Quickstart (once the repo is scaffolded)

1. Place this folder at the repo root as `artifact-chain/`.
2. Read `soul.md`, `intent.md`, `memory.md`, `brain.md` at
   the repo root, then `council/COUNCIL.md`, then this file.
3. Start a chain: talk through the change, then save the
   result as `intent/<slug>.md` using
   `decisions/decision-template.md` for any decision it
   records.
4. Work the gates in `CHAIN.md`. Nothing is implemented
   until the spec is approved; nothing merges until the
   review thresholds pass and the standing merge rule is
   met (CI green on the head + MERGEABLE/CLEAN, drafts
   ready first, squash-merge, prune only after confirming).

## What's inside

| Path | What it is |
|---|---|
| `CHAIN.md` | The loop: stages, artifacts, gates, ScanVault-specific gates, reversal rule, evals. |
| `intent/` | One file per change. The *why*. Nothing else lives here. First record: `scanvault-mvp.md`. |
| `spec/` | One file per change. The *what*: requirements and expected behavior. README only in this pack — the first spec is the MVP spec PDF in Drive. |
| `plan/` | One file per change. The *how*: files, order of work, proof per task. README only in this pack — the first plan is written at B1. |
| `review/REVIEW.md` | Review passes, severity definitions (P0/P1/P2), merge thresholds. Written before the diff exists. |
| `decisions/` | Append-only decision log (`DECISIONS.md`), entry template. Reversals are events with a history, not silent rewrites. First entry: D-001. |

## Rules of the scaffold

- One intent per change. One spec per intent. One plan per spec.
- Acceptance is a gate, not a formality: intent accepted →
  spec; spec approved → plan and implementation; review
  passed → merge.
- A reversal is an event, not an edit: if an intent changes
  after the first spec commit, append a dated reversal entry
  (date, author, reason, what it supersedes) to
  `decisions/DECISIONS.md`. Never silently rewrite the old line.
- No artifact authorizes what it doesn't say. An intent never
  authorizes implementation; a plan never authorizes a merge.
- Claims need the check named in the plan. A code review alone
  never proves behavior that only a run, test, or device can
  prove.
- Mark unknowns UNVERIFIED, not PASS. No placeholder `PASS`
  values anywhere in the chain.
