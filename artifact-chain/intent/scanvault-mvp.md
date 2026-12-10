<!-- Genesis: new file, 10 Dec 2026 — first intent record, Sovereign-ScanVault. Governing artifacts: validation pack (11 pp) + MVP spec (22 pp), Drive folder "Sovereign-ScanVault", Dec 2026. Accepted by Glenn, 9 Dec 2026 (D-001). -->
# Intent: scanvault-mvp — Offline PDF Scanner + AI (MVP)

**Status:** ACCEPTED (Glenn, 9 Dec 2026 — see
`decisions/DECISIONS.md` D-001). This intent authorizes the
spec stage; it does not authorize implementation. The spec is
the MVP spec PDF in Drive; the plan is written at B1 from the
approved spec.

## Problem

Microsoft Lens — the free scanner people recommended when they
did not want a subscription fight — was removed from Google
Play on 9 February 2026 and new scans stopped on 9 March 2026.
Its replacement, OneDrive, saves scans only to the cloud.
Lens users now have to choose something, and the official
choice will not do what many of them want: keep scans on the
phone, with no account and no watermark.

Meanwhile every leading scanner earns the same 1-star reviews:
the paywall arrives after the work (scan 10–12 pages, then
discover OCR, export, or even sending is paid); free exports
carry a watermark or full-screen ads; OCR collapses on
handwriting and non-English text; cloud sync loses documents
on sign-out, reinstall, or account switch; and users cannot
check where their scans went.

## Proposed outcome

An offline Android scanner (Flutter, v1) that turns paper into
a clean searchable PDF on the phone itself, extracts the fields
people actually need (total, date, vendor/title), and — for Pro
— summarises the document on-device, with nothing uploaded and
no account required.

Positioning to test: "The offline Lens alternative. Scan to
PDF, search the text, get a summary — nothing leaves your
phone, no account, no watermark."

## Affected users

Weekly scanners, not one-off scanners. A person who scans once
will use the scanner already installed (Google Drive, Samsung
Camera) and will never pay. The three weekly jobs (spec §2):

- Trades and solo business owners — capture receipts/invoices
  on site, often with poor signal, find the total again at
  tax time.
- Students and job applicants — clean multi-page PDFs that
  can be sent without embarrassment, no watermark.
- Household administrators — contracts, school forms, and
  letters searchable and private, summary without re-reading
  three pages.

Explicit non-users for v1: teams needing shared folders,
book scanners needing curved-page flattening, handwriting-first
users (OCR is printed text only).

## Constraints (hard)

- **Scope lock:** Must M-01 to M-07 only, until every Must
  passes its acceptance test. Should list is v1.1. Cut list
  is a refusal list for v1. Adding a Must requires removing
  a Must of equal or larger size, in writing, in the spec.
- **Offline promise:** every core feature works in airplane
  mode (AT-01). OCR is bundled ML Kit 16.0.1, Latin, printed
  text only. No account, no upload, no watermark, no
  interstitial ads, ever.
- **Honest limit:** Free 10 scans/mo + 3 summaries/mo,
  counter visible from first launch; paywall before scan 11,
  never mid-document. Existing documents stay fully usable.
- **Billing:** one Pro tier only. Pro $4.99/mo, Pro Yearly
  $39.99/yr hero, Lifetime $79.99 one-time in test Cell B
  only. SKUs `pro_monthly`, `pro_yearly`, `pro_lifetime`.
  No weekly product is created at all. Billing is last
  (milestone B5).
- **Performance:** summary of a 3-page document under
  20 seconds on a Moto G-class phone, hard 30-second ceiling
  delivering the L2 extractive result. Install under 80 MB
  before the optional model download.
- **Privacy:** no analytics SDK that receives document
  content, OCR text, filenames, or extracted fields. Play
  Data Safety answers must match the binary exactly.
- **Ship gate:** AT-01 to AT-14 pass on the reference device
  before the closed-test build is uploaded. AT-01, AT-04,
  AT-05, AT-07 are release blockers with no waiver.
- **Launch gate:** 12 testers opted in continuously for
  14 days on a closed track before production application.

## Open questions (Glenn's, do not settle in a PR body)

1. Which small GGUF summary model, and its size/speed
   trade-off on the reference device? Delivery: shared
   store at `Documents/.Sovereign_GGUFs` first, in-app
   one-time download as fallback.
2. Final shipping name — "ScanVault" is a placeholder
   pending Play listing search and trademark check.
3. Trader status — account currently declared non-trader;
   revisit before the production application.

## Non-goals (v1 Cut list)

Cloud sync, accounts, sign-in. E-signature, fax. Handwriting
recognition promise. Translation, Word/Excel export. Team
sharing. iOS version. Weekly billing. A second paid tier.

## Success criteria

- All 14 acceptance tests pass on the reference device
  (AT-01…AT-14, spec §16).
- Field extraction on the fixed 20-receipt corpus: total
  correct on at least 16 of 20, date correct on at least
  17 of 20 (AT-04).
- Closed test: at least 8 of 12 testers scan again
  unprompted in week 2, at least 4 say they would pay
  $39.99/yr, OCR field accuracy passes AT-04. Otherwise
  fix-and-retest, or stop (validation pack, p. 11).
