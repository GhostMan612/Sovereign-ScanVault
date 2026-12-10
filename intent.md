<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault repo-root cognitive file, 4-file Cognitive Root Protocol, adapted from the sovereign-nodes-engine foundation pattern. -->
# intent.md — Sovereign-ScanVault

**What this file is.** Sovereign-ScanVault's repo-root cognitive
file under the 4-file Cognitive Root Protocol. The north star, the
locked decisions, the active milestone, and the explicit non-goals.
Updated per milestone or decision lock; finished phases move to
history, not to the bin. If this file disagrees with `AGENTS.md`
once the repo exists, `AGENTS.md` wins.

## North star

An offline scanner that weekly scanners trust with their paper:
scan in seconds, find it again by a word inside it, know the total
and the date without re-reading, and get a first-pass summary —
with nothing leaving the phone, no account, and no watermark.
Nothing is claimed that the acceptance tests did not prove, and
nothing is built before its milestone is authorized.

## Where the product stands (verified 10 Dec 2026)

- **No repo exists.** No main SHA, no commits, no PRs, no
  issues, no CI, no license, no Play listing. Scaffold is
  pending Gemini.
- **Governing artifacts (Drive folder "Sovereign-ScanVault"):**
  `offline-pdf-scanner-validation-pack.pdf` (11 pages) and
  `offline-pdf-scanner-mvp-spec.pdf` (22 pages), both Dec 2026,
  plus `GEMINI-HANDOFF.md` (Markdown routing index).
- **Verdict from the validation pack:** build a narrow MVP and
  test it. Do not build a full scanner suite. The category is
  crowded at the top and hated in the middle; the opening is
  doing the opposite of the leaders on four points (paywall
  after the scan, watermark, cloud loss, unverifiable privacy).
  It does not have a guaranteed income.

## Locked decisions

- **D-001 (9 Dec 2026, Glenn):** build Offline PDF Scanner +
  AI. Recorded in `artifact-chain/decisions/DECISIONS.md`.
  The validation pack and MVP spec are the governing artifacts.
- **Scope lock — Must M-01 to M-07, nothing else until every
  Must passes its acceptance test.** M-01 camera scan with auto
  edge detect, perspective fix, B/W + colour filters; M-02
  multi-page PDF, no watermark, share/save to a local folder;
  M-03 offline OCR for printed text, searchable PDF + copyable
  text view; M-04 field extraction (total, date, vendor/title),
  always shown editable; M-05 on-device AI summary (Pro) with
  the L1/L2/L3 fallback chain; M-06 local library, folders,
  full-text search over OCR text, smart rename; M-07 honest
  paywall, Play Billing, restore purchases on the paywall.
  Scope-change rule: adding a Must requires removing a Must
  of equal or larger size, in writing, in the spec.
- **The four inversions (enforceable in code and listing):**
  free limit visible from first launch, paywall only before a
  new scan starts, never mid-document; no watermark, no
  interstitial ads, ever; local files only, no sync, no
  account, no server copy; every core feature demonstrably
  works in airplane mode.
- **Pricing:** Free 10 scans/mo, full OCR, no watermark,
  3 AI summaries/mo. Pro $4.99/mo; Pro Yearly $39.99/yr is
  the hero, shown first; Lifetime $79.99 one-time is test
  Cell B only, not the default. SKUs `pro_monthly`,
  `pro_yearly`, `pro_lifetime`. **No weekly product is created
  at all.**
- **GGUF store — `/storage/emulated/0/Documents/.Sovereign_GGUFs`,
  never storage root.** Canonical for ALL Sovereign AI apps.
  Shared store first for the summary model, in-app one-time
  download as fallback.
- **QA D15 — one JSON file per QA run** at
  `docs/qa/runs/<date>_<sha>.json`; status `pass | fail |
  flaky | quarantined`. Settled by Glenn, 6 Dec 2026. No
  `docs/qa/` exists yet.
- **Standing merge rule:** green CI on the PR head +
  MERGEABLE/CLEAN, drafts ready first, squash-merge, prune
  only after confirming the merge, as a separate step, never
  chained; red stays open. No CI here yet, so the rule
  currently merges nothing.

## Active milestone — scaffold, then B1–B5

- **Scaffold (Gemini, laptop):** new Flutter repo following
  the spec's module layout and dependency rules. Scaffold
  only — no Play submission, no billing wiring until
  milestone B5, no cloud sync, no account system.
- **B1** Capture pipeline + PDF assembly + local save.
  Exit: AT-02 and AT-03 pass with image-only PDFs.
- **B2** Bundled ML Kit OCR, text layer, text view, library
  + FTS search. Exit: AT-01 (scan/OCR parts), AT-08, AT-10,
  AT-11, AT-14 pass.
- **B3** Field extraction + smart naming + S-04. Exit: AT-04
  passes in CI and on device.
- **B4** Summary chain L1/L2/L3 with model loading and the
  30-second ceiling. Exit: AT-05 and AT-06 pass; §15 budgets
  re-measured.
- **B5** Play Billing, free counters, paywall S-08, Data
  Safety + privacy policy, listing assets. Exit: AT-07 and
  AT-09 pass; full suite green; closed-test build uploaded.
  Billing is deliberately last.
- **Ship gate:** all 14 acceptance tests AT-01 to AT-14 pass
  on the Moto G-class reference device before the closed-test
  build is uploaded. AT-01, AT-04, AT-05, AT-07 are release
  blockers with no waiver.
- **Launch gate (later):** personal Play account created
  after 13 Nov 2023 needs a closed test — at least 12 testers
  opted in continuously for 14 days, still opted in on
  application day, on a closed track. Invite 15–20.

## Explicit non-goals (v1 Cut list — a refusal list, not a backlog)

- No cloud sync, accounts, or sign-in. No e-signature, no fax.
- No handwriting recognition promise. OCR is printed text
  only, and the listing says so.
- No translation, no Word/Excel export. No team sharing.
- No iOS version until the Android MVP proves retention and
  conversion.
- No weekly billing. No second paid tier (no VIP / Plus split).
- No license claim until Glenn names one. No CI until the
  workflow route is settled (token lacks workflow scope; CI
  creation is Glenn's browser / laptop step).
