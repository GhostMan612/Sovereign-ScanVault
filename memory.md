<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault repo-root cognitive file, 4-file Cognitive Root Protocol, adapted from the sovereign-nodes-engine foundation pattern. -->
# memory.md — Sovereign-ScanVault

**What this file is.** Sovereign-ScanVault's repo-root cognitive
file under the 4-file Cognitive Root Protocol. A compact snapshot
of verified state: what exists, what does not, open items, and
durable lessons. Updated post-merge or on a milestone — not on
every PR. If this file disagrees with `AGENTS.md` once the repo
exists, `AGENTS.md` wins.

**Snapshot date:** 10 Dec 2026. No repo exists to verify live.

**For changing state, read the live PR list and `docs/state/`
when they land.** This file carries only the slow-moving facts.

## Verified state: what exists

- **Validation pack** (11 pages, Dec 2026, Drive folder
  "Sovereign-ScanVault"): top 10 competitors with US listing
  prices checked Nov–Dec 2026, five complaint patterns from
  1- and 2-star reviews, keywords, listing copy, MVP sketch,
  pricing test, 12-tester validation plan.
- **MVP spec** (22 pages, Dec 2026, same Drive folder): the
  build contract — Must M-01 to M-07, flows F-01 to F-05,
  screens S-01 to S-08, architecture, Drift data model,
  camera pipeline, OCR, field extraction, AI summary
  fallback chain, billing, privacy, performance budgets,
  acceptance tests AT-01 to AT-14, build order B1–B5,
  Appendix A test corpus.
- **`GEMINI-HANDOFF.md`** (same Drive folder): Markdown
  routing index for Gemini to scaffold the repo.
- **This foundation pack** (`foundation/`): soul, intent,
  memory, brain, council chain, artifact chain. Install-only
  scaffold; the council loop has NOT run (see
  `council/COUNCIL.md`).

## Verified state: what does NOT exist

- **No repo, no main SHA, no commits, no PRs, no issues.**
- **No code, no tests, no test runs.** A "green" claim about
  this repo means nothing until CI exists — there is no run
  to be green.
- **No CI, no workflow, no LICENSE, no Play listing.**
- **No summary model chosen.** The GGUF model and its
  delivery route are open decisions (spec §18).
- **Name decided 10 Dec 2026 (D-002).** "Sovereign ScanVault",
  package `com.sovereign.scanvault`. Play listing search and
  trademark check still open before the production listing.

## Numbers that are gates (from the spec, untested until built)

- Field extraction on the fixed 20-receipt corpus: total
  correct on at least 16 of 20, date correct on at least
  17 of 20 (AT-04, runs in CI against committed fixtures).
- Capture: receipt on a dark table, edges correct without
  a manual corner drag, under 10 seconds, at least 8 of
  10 tries (AT-03).
- Summary: 3-page contract, L1 path, under 20 seconds on
  the Moto G-class reference device; hard 30-second ceiling
  delivers the L2 extractive result instead of spinning
  (AT-05, AT-06).
- OCR per page under 4 seconds; capture to review under
  3 seconds; cold start under 2.5 seconds; install under
  80 MB before the optional model download.
- Test corpus (Appendix A): 20 receipts R-01–R-20, 5 letters
  L-01–L-05, 5 contracts C-01–C-05, 5 edge cases E-01–E-05.
  Changing a fixture requires a note in the commit saying
  why.
- Pricing math (validation pack, after Google's 15%):
  1,000 payers = $2,833/mo on yearly, $4,241/mo on monthly.
  At 2% free-to-paid conversion, 1,000 payers needs about
  50,000 active free users.

## Open items

- **Scaffold** — Gemini, laptop. No repo yet.
- **Summary model** — which small GGUF model, size/speed
  trade-off on the reference device; delivery: shared store
  first, in-app download as fallback.
- **Play + trademark checks for "Sovereign ScanVault"**
  before the production listing.
- **Trader status** — account currently declared non-trader;
  revisit before the production application if this becomes
  a business.
- **Pricing cells** — Cell A (no lifetime) first 50 paywall
  views, then Cell B (lifetime anchor).
- **CI route** — workflow creation is Glenn's browser /
  laptop step (token lacks workflow scope).

## Post-mortems (durable lessons, earned the hard way — fleet-wide)

1. **Never chain a branch delete after a merge.** 4 Dec 2026:
   a failed draft-PR merge was followed by the chained delete,
   which removed the PR's head branch and auto-closed the PR.
   Prune only after confirming the merge succeeded, as a
   separate step.
2. **Never merge on a fabricated SHA.** Copy SHAs verbatim
   from tool output only.
3. **Handbook merges collide on the README.** Sequential
   merges with rebases, preserving every section.
4. **Draft PRs cannot merge via the API.** Mark ready first
   (`gh pr ready N`), then squash-merge (`gh pr merge
   --squash`). The raw REST merge/ready endpoints 404 on
   this token.
5. **The token lacks workflow scope.** It cannot create or
   edit `.github/workflows/*` (verified: tree creation 404s
   on those entries). CI creation is Glenn's browser / laptop
   step; do not route around it.
6. **Execution-risk flag is a hard stop.** Stop that action
   cleanly — no retry, no route-around, no doing the same
   work through another tool — and report exactly what
   tripped and the resume point.
7. **`/tmp` is wiped mid-task and nearly full.** Keep working
   files under `~/workspace/`, never `/tmp`.
8. **PDFs mangle code and waste tokens when agents parse
   them.** Markdown with a tight routing index is the agent
   handoff format; PDFs are the human-readable record.
   (Glenn, 8 Dec 2026 — hence `GEMINI-HANDOFF.md`.)

## Decisions still Glenn's (do not settle in a PR body)

- **Summary model + delivery route** (spec §18).
- **Final shipping name** (spec §18).
- **Trader status** before production application (spec §18).
- **License:** none on file. Gates any distribution.
- **CI route:** which workflow, who creates it.
- Full list with options: the MVP spec §18, not this file.

## Standing rules (pointers, not copies)

- Shared GGUF store: `/storage/emulated/0/Documents/.Sovereign_GGUFs`,
  never storage root.
- Merge rule: green CI on the head + MERGEABLE/CLEAN, drafts
  ready first, squash-merge, prune after confirming, red
  stays open. No CI here, so the rule currently merges
  nothing.
- QA D15: one JSON per run, `docs/qa/runs/<date>_<sha>.json`.
- Unknowns are UNVERIFIED, never PASS. Full code only, no
  TODO stubs — when code eventually lands.
