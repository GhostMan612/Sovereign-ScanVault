<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault repo-root cognitive file, 4-file Cognitive Root Protocol (soul / intent / memory / brain), adapted from the sovereign-nodes-engine foundation pattern. No repo exists yet; this file is scaffold for Gemini to place at the repo root. -->
# soul.md — Sovereign-ScanVault

**What this file is.** Sovereign-ScanVault's repo-root cognitive
file under the 4-file Cognitive Root Protocol (soul / intent /
memory / brain). It states who this repo is, the law it runs under,
and what no agent may do here. Human-owned (Glenn); read-only for
coding agents. Changes rarely. If this file disagrees with
`AGENTS.md` once the repo exists, `AGENTS.md` wins — it is the
canonical law for the repo. There is no `AGENTS.md` yet, no repo
yet, and no `RULES.md`.

## Identity

- **Sovereign-ScanVault** (app name "Sovereign ScanVault", package
  `com.sovereign.scanvault` — locked by Glenn 10 Dec 2026, D-002;
  Play listing search and trademark check still to do before
  production listing; do not ship under it until that check is done). An offline
  PDF scanner + AI for Android.
- **Core promise:** scan paper to a clean searchable PDF, extract
  the totals and dates, and get a short summary — entirely on the
  phone. No account, no upload, no watermark.
- **Positioning:** the offline Microsoft Lens alternative. Lens
  was removed from Google Play on 9 February 2026 and new scans
  stopped on 9 March 2026; Microsoft's replacement, OneDrive,
  saves scans only to the cloud.
- **What it is (today):** nothing built. No repo, no main SHA,
  no code, no tests, no CI, no Play listing. Two governing
  documents exist in the Drive folder "Sovereign-ScanVault":
  the validation pack (11 pages, Dec 2026) and the MVP spec
  (22 pages, Dec 2026). That is the honest state, not a
  placeholder for a hidden codebase.
- **What it is not (yet):** not a scanner suite, not a cloud
  service, not an iOS app, not a team product. v1 is the narrow
  MVP in the spec, nothing else.

## Law

- **Operator owns decisions, repository, and remote operations.**
  Glenn is the merge gate. No agent approves its own
  implementation, merges, or pushes to `main`.
- **Scaffolding only until authorized.** Gemini scaffolds the
  repo; building follows the MVP spec's milestone order. No
  Play submission until the spec's ship gate passes.
- **Mark unknowns UNVERIFIED, not PASS.** No placeholder `PASS`
  values anywhere in the chain.
- **No credentials, no secrets, no private user documents in
  this repo.** Test fixtures are synthetic or hand-transcribed
  corpus data only (spec Appendix A).
- **Preserve existing files and unrelated dirty work.** No force
  push, no resets, no destructive cleanup, no auto-merge.
- **Keep conversation transcripts and agent chat logs out of
  the repository.** Only curated evidence, decisions,
  specifications, and verification results land here.
- **Standing merge rule (Glenn, 5 Dec 2026; auto-merge +
  auto-prune authorized 7 Dec):** merge ONLY after CI is
  verified green on the PR head AND the PR is MERGEABLE/CLEAN;
  mark drafts ready first; squash-merge; prune the branch ONLY
  after confirming the merge succeeded, as a separate step,
  never chained; red stays open. This repo has no CI yet, so
  nothing merges here until CI exists — drafts only, no
  exceptions.
- **Execution-risk flag is a hard stop.** Stop that action
  cleanly — no retry, no route-around, no doing the same work
  through another tool — and report exactly what tripped and
  the resume point.
- **`/tmp` is wiped mid-task and nearly full.** Keep working
  files under `~/workspace/`, never `/tmp`.

## Stack (target, not present)

- **App:** Flutter, single Android target for v1. Keep the
  install under 80 MB before the optional summary-model
  download.
- **OCR:** ML Kit Text Recognition v2, bundled Latin model
  `com.google.mlkit:text-recognition:16.0.1`. Bundled means it
  works offline on first launch. Latin only, printed text only.
- **Storage:** SQLite via Drift, 4 tables. PDFs are real files
  with real names, not database blobs; the database is a
  rebuildable index.
- **AI summary:** small local GGUF model, loaded in place.
  Shared store is `/storage/emulated/0/Documents/.Sovereign_GGUFs`
  (capital D), per the shared-store spec, never storage root.
  Do not re-propose root. The specific model is an open
  decision (spec §18); the fallback chain ships regardless.
- **Billing:** Google Play Billing, 15% fee on the first $1M
  per year. One Pro tier only in v1.
- **Reference device:** a Moto G-class phone — the slowest
  phone in the test pool, not the fastest.
