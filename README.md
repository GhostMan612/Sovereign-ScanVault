<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault foundation routing index. -->
# Sovereign-ScanVault — Foundation Pack

**Read order:** `soul.md` → `intent.md` → `memory.md` →
`brain.md` → `council/COUNCIL.md` → `artifact-chain/CHAIN.md`.
Then the governing PDFs in the Drive folder.

**Status: install-only scaffold, 10 Dec 2026. No repo exists
yet, no code, no tests, no CI, no Play listing. Gemini
scaffolds the repo from this pack + `GEMINI-HANDOFF.md`;
Phoenix works on it after. Nothing here has run, passed, or
been proven — the files install the loop, they do not run it.**

## What each file is

| File | What it is |
|---|---|
| `soul.md` | Identity + law. Who this repo is, what no agent may do here. Read-only for coding agents; `AGENTS.md` wins on conflict once the repo exists. |
| `intent.md` | North star, locked decisions, active milestone (scaffold, then B1–B5), explicit non-goals. |
| `memory.md` | Verified-state snapshot (what exists, what does not), gate numbers, open items, fleet post-mortems, decisions still Glenn's. |
| `brain.md` | Map, not encyclopedia: planned topology, modules, entry points, commands, typed knowledge links. Paths marked planned do not exist yet. |
| `council/COUNCIL.md` | The council loop: partners Phoenix + Gemini + Glenn (merge gate), roles, 8-step turn order, signing, gate rules, bounded autonomy, triggers, pilot plan. Pilot: 0 of 2 full turns — NOT run, NOT passed. |
| `artifact-chain/CHAIN.md` | The chain: intent → spec → plan → diff → PR → incident record, plus ScanVault-specific gates (AT ship gate, billing + privacy boundaries). |
| `artifact-chain/README.md` | Chain quickstart and rules. |
| `artifact-chain/intent/README.md` + `intent/scanvault-mvp.md` | Intent rules + the first real intent record (the MVP, accepted 9 Dec 2026). |
| `artifact-chain/spec/README.md` | Spec rules. No spec file here yet — the first spec is the MVP spec PDF in Drive. |
| `artifact-chain/plan/README.md` | Plan rules. No plan file yet — the first plan is written at B1. |
| `artifact-chain/review/REVIEW.md` | Review passes, P0/P1/P2 severities, merge thresholds. |
| `artifact-chain/decisions/DECISIONS.md` + `decision-template.md` | Append-only decision log + template. First entry: D-001, Glenn's 9 Dec 2026 pick. |

## Where the PDFs live

Drive folder **"Sovereign-ScanVault"** (created 10 Dec 2026):

- `offline-pdf-scanner-validation-pack.pdf` (11 pages) — why:
  competitors, complaint patterns, keywords, listing copy,
  pricing test, validation plan.
- `offline-pdf-scanner-mvp-spec.pdf` (22 pages) — the build
  contract: Must M-01 to M-07, flows F-01 to F-05, screens
  S-01 to S-08, AT-01 to AT-14, build order B1–B5, Appendix A
  test corpus.
- `GEMINI-HANDOFF.md` — Markdown routing index for Gemini
  (PDFs mangle code when agents parse them).

## The self-aware / self-healing claim, stated honestly

This pack makes the repo **self-aware and auditable**: four
root files state identity, intent, verified state, and
topology; the council file states who does what and who gates
what; the chain records every change as intent → spec → plan
→ diff → review → decision, with reversals kept as history,
not silent rewrites. Any agent arriving cold can read these
files and know what the repo is, what is decided, what is
still Glenn's, and what is UNVERIFIED.

It does **not** make the repo self-running. The loops only run
when an agent runs them:

- **Self-auditing:** `chain_check` + the AT test suite + the
  review passes — run by an agent, on a trigger (GitHub event,
  scheduled poll, or Glenn's handoff). No trigger exists for
  ScanVault yet; human handoff is the only working one.
- **Self-healing:** reviewer findings fixed in the same PR;
  a red gate stops the loop until the builder fixes it. The
  files do not fix anything by themselves.
- **Self-teaching:** post-mortems land in `memory.md` and
  decisions land in `decisions/DECISIONS.md`, so the next
  agent does not re-learn the same lesson. Teaching happens
  when an agent writes the lesson down after earning it.
- **Self-building:** the Builder role implements an approved
  plan task by task. Building happens when Gemini or Phoenix
  runs a turn, not when the files are placed.
- **Self-improving:** reconciliation — a field report or
  anomaly opens a new intent and the loop restarts. Improvement
  happens one recorded turn at a time, with Glenn as the
  merge gate at every step.

**In short:** the pack is the repo's memory and conscience.
The loop is the work. Do not claim a turn ran, a gate passed,
or a pilot cleared until the decision log says so, signed.
