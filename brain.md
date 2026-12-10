<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault repo-root cognitive file, 4-file Cognitive Root Protocol, adapted from the sovereign-nodes-engine foundation pattern. -->
# brain.md — Sovereign-ScanVault

**What this file is.** Sovereign-ScanVault's repo-root cognitive
file under the 4-file Cognitive Root Protocol. A map, not an
encyclopedia: topology, entry points, commands, and typed links
to external knowledge. Pointers only — never inline full docs.
There is no repo tree to verify paths against yet; every path
below is either in this foundation pack or in the governing
PDFs, or marked as a planned path that does not exist yet.
If this file disagrees with `AGENTS.md` once the repo exists,
`AGENTS.md` wins.

## Read order

`soul.md` → `intent.md` → `memory.md` → `brain.md`, before
touching anything.

## Topology (planned — no repo exists yet)

```
.                               # repo root — DOES NOT EXIST YET
├── soul.md / intent.md / memory.md / brain.md
│                               # THIS FOUNDATION PACK (to place at root)
├── council/COUNCIL.md          # the council loop (install-only; not run)
├── artifact-chain/             # the chain: intent → spec → plan →
│                               # diff → PR → incident record
├── GEMINI-HANDOFF.md           # scaffold routing index (Drive; copy in)
├── lib/                        # Flutter app (planned, spec §6)
│   ├── ui/                     # screens S-01 to S-08, presentation only
│   ├── capture/                # camera, edge detect, warp, filters
│   ├── ocr/                    # ML Kit wrapper, per-page text + blocks
│   ├── extract/                # rule-based field extraction (pure text)
│   ├── summary/                # model loading, fallback chain L1/L2/L3
│   ├── store/                  # Drift DB, file repo, folders, FTS search
│   ├── billing/                # Play Billing, entitlement, free counters
│   └── pdf/                    # searchable PDF assembly + share/export
├── test/                       # AT-04 fixtures + unit tests (planned)
│                               # extract/ and fallback summariser depend
│                               # only on plain text — fully unit-testable
└── docs/qa/runs/               # one JSON per QA run (QA D15, planned)
```

## Modules (planned; no code modules exist)

- `ui/` — screens S-01 Home/Library entry, S-02 Camera
  capture, S-03 Review and adjust, S-04 Fields and name,
  S-05 Library and folders, S-06 Document view, S-07 Summary,
  S-08 Paywall. No direct ML Kit, file, or billing calls
  from widgets.
- `capture/` — camera session, edge detection, perspective
  warp, filters. Outputs corrected page images only; knows
  nothing about PDFs. Fixed 5-step pipeline (spec §8):
  capture → edge detect → perspective correct → enhance →
  rotation normalise.
- `ocr/` — bundled ML Kit `16.0.1`, Latin, printed text
  only. Runs off the UI isolate path; results written to
  the database, never held only in memory.
- `extract/` — rule-based over OCR text (spec §10): total,
  date, vendor/title. Pure functions over text; AT-04 runs
  in CI against committed fixtures.
- `summary/` — model loading, prompt assembly, fallback
  chain L1/L2/L3 (spec §11). Never blocks capture or OCR;
  cancellable; reports which fallback level produced the
  result. Input cap: first 3 pages.
- `store/` — Drift, 4 tables: documents, pages, folders,
  usage. Files are the truth; the database is an index
  that can be rebuilt from files + re-OCR.
- `billing/` — Play Billing client, entitlement state,
  free-count enforcement. Entitlement and counters work
  fully offline from cached Play state.
- `pdf/` — searchable PDF assembly (image layer + invisible
  text layer), share/export. Text positions come from OCR
  blocks.
- `artifact-chain/` — the working system. Intent → spec →
  plan → diff + tests → review → next intent. The chain is
  the repo's memory; the four root files point at it, they
  do not replace it.

## Entry points

- `soul.md` (this pack) — identity and law. Read first.
- `GEMINI-HANDOFF.md` (Drive folder "Sovereign-ScanVault")
  — scaffold routing index for Gemini.
- `offline-pdf-scanner-mvp-spec.pdf` (Drive) — the build
  contract: §3 scope, §4 flows F-01–F-05, §5 screens,
  §6–7 architecture/data model, §8–11 pipeline/OCR/
  extraction/summary, §12–14 storage/billing/privacy,
  §15–16 budgets/acceptance tests, §17 build order B1–B5,
  §18 risks/open decisions, Appendix A test corpus.
- `offline-pdf-scanner-validation-pack.pdf` (Drive) — why:
  competitors, complaint patterns, keywords, listing copy,
  pricing test, validation plan.
- `artifact-chain/intent/scanvault-mvp.md` (this pack) —
  the first intent record.
- `artifact-chain/decisions/DECISIONS.md` (this pack) —
  D-001, Glenn's 9 Dec 2026 pick.

## Commands (exact; there is no build to run)

- **No build, test, or gate command exists.** No repo, no
  `gradlew`, no `flutter` project, no CI workflow. Do not
  invent one and do not claim a gate ran.
- **Document review (this VM):** read the artifact-chain
  record for the work order in question; check its evidence
  links, verification record, and acceptance state.
  Unknowns stay UNVERIFIED.
- **Scaffold (Gemini, laptop):** new Flutter repo following
  the spec's module layout and dependency rules. Scaffold
  only — no Play submission, no billing wiring until B5.
- **Flutter SDK (UNVERIFIED):** the spec fixes Flutter as
  the stack but names no SDK path or version. Re-check
  at scaffold time; do not record a version here until
  the scaffold proves it.
  Flutter tests need `TMPDIR` under `~/workspace/` (never
  `/tmp`) and `--concurrency=1` on this loaded VM.
- **Device gate (laptop / Moto G):** acceptance tests
  AT-01 to AT-14 run on the Moto G-class reference device
  for every release candidate, results logged per build
  number. A failed blocker test stops the release.

## Knowledge links (typed)

- **Governing PDFs** (Drive folder "Sovereign-ScanVault"):
  validation pack (11 pp) + MVP spec (22 pp). Prices and
  library versions verified Dec 2026; re-check at B5
  before the listing is submitted.
- **Competitors** (validation pack, pp. 2–5): Adobe Scan,
  CamScanner, Genius Scan, SwiftScan, Google Drive Scanner,
  TapScanner, iScanner, Tiny Scanner, TurboScan, vFlat.
  Closest model: Genius Scan (on-device, generous free
  tier). Do not copy their paywall-after-scan, watermark,
  or cloud-loss patterns.
- **Keywords** (validation pack, p. 6): Tier 1 — pdf scanner,
  document scanner, scan to pdf, offline scanner, scanner
  app. Title 30 chars, short description 80 chars, full
  description 4,000 chars. Do not use competitor names in
  the title or as stuffed keywords.
- **ML Kit** — bundled Latin model
  `com.google.mlkit:text-recognition:16.0.1`, about 4 MB
  per script. Add other scripts only on demand.
- **GGUF shared store spec** (workspace, not in this repo):
  `~/workspace/shared-gguf-store/SPEC.md` — Documents/
  `.Sovereign_GGUFs`, lease/refcount deletion guard.
- **Closeout decisions** (workspace, not in this repo):
  QA D15, Flutter D1/C9, and the other 6 Dec 2026
  closeout decisions — carry-forward rules, not copies.

## Pending — planned, NOT built (do not cite as existing paths)

- The entire `lib/` tree, `test/` tree, `docs/qa/`,
  `.github/` workflows, `LICENSE`, Play listing — none
  exist. The scaffold creates the tree; B1–B5 fill it.
- `artifact-chain/spec/` and `artifact-chain/plan/` —
  READMEs only in this pack. The first spec record is the
  MVP spec PDF itself; the first plan is written at B1
  from the approved spec, not before.
