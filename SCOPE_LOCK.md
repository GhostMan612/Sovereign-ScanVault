# Sovereign-ScanVault — Scope Lock & Scaffold Contract

Name: `Sovereign ScanVault` (locked 10 Dec 2026, D-002; package
`com.sovereign.scanvault`, behind `kAppName` in `lib/core/constants.dart`).
Companion documents: `offline-pdf-scanner-validation-pack.pdf` (11 pages), `offline-pdf-scanner-mvp-spec.pdf` (22 pages), `GEMINI-HANDOFF.md`.

## Must Ship in v1 (M-01 to M-07)

| ID | Feature | Gate |
|---|---|---|
| M-01 | Camera scan, auto edge detect, perspective fix, Original / Colour / B&W filters | AT-03 |
| M-02 | Multi-page PDF, zero watermark, share + save to user-visible local folder | AT-02 |
| M-03 | Offline OCR (printed text only, bundled ML Kit 16.0.1), searchable PDF + text view | AT-01, AT-04 |
| M-04 | Rule-based field extraction (total, date, vendor/title), always editable on S-04 | AT-04 |
| M-05 | On-device AI summary (Pro + 3 free/mo), L1/L2/L3 fallback, 3-page cap, 30s ceiling | AT-05, AT-06 |
| M-06 | Local library: folders, FTS5 search over OCR text, smart filename suggestion | AT-08 |
| M-07 | Honest paywall, Google Play Billing, restore purchases on paywall (Milestone B5 only) | AT-07, AT-09 |

## Should (v1.1 Only — Deferred)

- Batch scan mode
- ID / card two-sided layout
- Import existing photo from gallery
- PDF merge and split
- Password-protect PDF
- User-initiated per-file export to Drive/Dropbox (never background sync)

## Cut (Refusal List for v1)

- Cloud sync, accounts, sign-in
- E-signature, fax
- Handwriting recognition promises
- Translation, Word / Excel export
- Team sharing, iOS target
- Weekly subscription SKUs

## Build Order (Milestones B1–B5)

1. **B1**: Capture pipeline (`lib/capture/`) + PDF assembly (`lib/pdf/`) + local save (`lib/store/`). Exit: AT-02, AT-03.
2. **B2**: Bundled ML Kit OCR (`lib/ocr/`), invisible text layer, text view, library + FTS5 search. Exit: AT-01 (scan/OCR), AT-08, AT-10, AT-11, AT-14.
3. **B3**: Field extraction (`lib/extract/`) + smart naming + S-04. Exit: AT-04 green in CI and on device.
4. **B4**: Summary chain L1/L2/L3 (`lib/summary/`) + model loading + 30s hard ceiling. Exit: AT-05, AT-06, Section 15 budgets.
5. **B5**: Play Billing (`lib/billing/`), free counters, paywall S-08, Data Safety + privacy policy, Play listing assets. Exit: AT-07, AT-09, full AT-01..AT-14 green.

## No-Waiver Release Blockers

`AT-01`, `AT-04`, `AT-05`, `AT-07`

## Open Decisions (Owner's Call — Not Settled in Scaffold)

1. Specific GGUF summary model + delivery route (`Documents/.Sovereign_GGUFs` first, in-app download fallback).
2. Final shipping app name (`kAppName` single constant).
3. Google Play Console trader-status review before production application.
