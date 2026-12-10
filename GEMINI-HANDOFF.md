# Sovereign-ScanVault — Gemini Handoff

**Read this first. Then read the two PDFs in this folder in order.**
1. `offline-pdf-scanner-validation-pack.pdf` (11 pages) — why this app, competitors, keywords, pricing test.
2. `offline-pdf-scanner-mvp-spec.pdf` (22 pages) — the build contract. This handoff is a routing index to it, not a replacement.

**Name:** "Sovereign ScanVault", package `com.sovereign.scanvault` — locked 10 Dec 2026 (D-002). Play listing search and trademark check still to do before the production listing.

## What to build

An offline PDF scanner + AI for Android, Flutter. Point the camera, scan to a clean searchable PDF, extract totals/dates, get a short on-device AI summary. Nothing leaves the phone.

**Positioning:** "The offline Lens alternative. Scan to PDF, search the text, get a summary — nothing leaves your phone, no account, no watermark."
Microsoft Lens was removed from Play 9 Feb 2026 and new scans stopped 9 Mar 2026. Its replacement, OneDrive, saves only to the cloud. That is the opening.

**Target user:** people who scan weekly — receipts, contracts, school forms, job-site paperwork — and care where those files go, need the text extracted, or work with poor signal. Not one-off scanners; Google Drive / Notes already win those.

## Scope lock — do not expand

**Must ship in v1 (M-01 to M-07, each with an acceptance test in the spec):**
- M-01 Camera scan, auto edge detect, perspective fix, B/W + colour filters. Receipt on a dark table in under 10 seconds; edges correct without manual drag 8 of 10 tries.
- M-02 Multi-page PDF, no watermark, share / save to a local folder. 12-page document exports as one PDF, visible in the Files app.
- M-03 Offline OCR (printed text only), searchable PDF + copyable text view. Works in airplane mode.
- M-04 Field extraction: total, date, vendor/title. On 20 sample receipts, total correct on at least 16, dates on at least 17. Wrong fields shown as editable, never hidden.
- M-05 On-device AI summary (Pro). 3-page contract summarises in under 20 sec on a Moto G-class phone. Fallback chain L1 model summary / L2 extractive / L3 refuse-to-fabricate, 3-page input cap, hard 30-second ceiling that delivers L2 instead of spinning. Scanning never blocks on the model.
- M-06 Local library: folders, search by OCR text, rename with smart suggestion. Find a scan by a word inside it.
- M-07 Honest paywall, Play Billing, restore purchases. Free limit visible on home screen from first launch; paywall appears before scan 11, never mid-document.

**Should (v1.1 only):** batch scan, ID/card layout, import from photos, PDF merge/split, password-protect a PDF, optional user-initiated export to Drive/Dropbox.

**Cut — do not build for v1:** cloud sync or accounts, e-signature, fax, handwriting promise, translation, Office (Word/Excel) export, team sharing, iOS version. Adding a Must requires removing one.

**Four rules from the leaders' 1-star reviews, enforceable in v1:**
1. Show the free limit before the first scan, never after the last page.
2. No watermark, no interstitial ads, ever. Limit count, not dignity.
3. Say "printed text" in the listing. Never promise handwriting in v1.
4. Files live in a normal local folder the user can see, copy, and back up. No account, no upload, airplane-mode demo.

## Stack

- **App:** Flutter (existing SDK at `~/workspace/flutter-sdk/flutter`, 3.47.7). Keep the app under 80 MB download if possible.
- **OCR:** ML Kit Text Recognition v2, bundled Latin model `com.google.mlkit:text-recognition:16.0.1`. Bundled = works offline on first launch. Image prep first: edge detect, warp flat, grayscale/contrast, then OCR. Correct rotation — top bug source, test portrait and landscape.
- **Storage:** Drift data model, 4 tables. PDFs are real files with real names (`date_vendor_total.pdf` from OCR), not database blobs. DB is a rebuildable index. App-private folder mirrored to a user-visible local folder on export.
- **AI summary:** small local model via the shared GGUF approach, loaded in place. If the model is not downloaded or the phone is too slow, show extracted text + fields and offer summary as an optional download. Never block scanning on the LLM.
- **Billing:** Google Play Billing, 15% fee on first $1M/year. One Pro tier only in v1. Restore purchases on the paywall itself. Billing is deliberately last in the build order.

## Pricing (test, do not hard-code as settled)

- Free: 10 scans/mo, full OCR, no watermark, 3 AI summaries/mo.
- Pro Monthly: $4.99/mo. Pro Yearly (hero, show first): $39.99/yr. Lifetime $79.99 one-time — test Cell B only, do not default to it.
- SKUs: `pro_monthly`, `pro_yearly`, `pro_lifetime`. Create all three, surface lifetime only in Cell B. **Do not create any weekly product.**
- Paywall timing: after the user has had a win — after summary 3 or scan 10 — never before the first successful export.

## Ship gate

14 acceptance tests AT-01 to AT-14 in the spec. **No-waiver blockers: AT-01, AT-04, AT-05, AT-07.**
Test corpus (Appendix A): 20 receipts, 5 letters, 5 contracts, 5 edge cases.
Performance gate: test on the slowest phone, not the fastest. If summary takes over 30 seconds or the app heats/drains noticeably in a 10-scan session, shrink the model or make summary async.

Build order (5 milestones, spec Sec. 15-16): scan + PDF first, OCR + library next, field extraction, AI summary, billing last.

## Gemini: scaffold task

Scaffold a new Flutter repo for this app following the spec's module layout and dependency rules. Scaffold only — no Play submission, no billing wiring until milestone 5, no cloud sync, no account system. Commit the scaffold with the spec's scope lock and the test corpus fixtures in place, so Phoenix can pick up the build from the repo.

## Open decisions (do not settle inside a PR or commit message)

1. Specific GGUF summary model + delivery route (shared store at `Documents/.Sovereign_GGUFs` first, in-app download as fallback).
2. Trader-status review before the production application — Glenn declared non-trader in Play Console; revisit if this becomes a business.
3. Trader-status review before the production application — Glenn declared non-trader in Play Console; revisit if this becomes a business.

## Launch gate (for later, not the scaffold)

Personal Play account created after 13 Nov 2023 needs a closed test: at least 12 testers opted in continuously for 14 days, still opted in on application day, on a closed track. Invite 15-20. Day 12: ask "Would you pay $39.99 a year for unlimited? Why or why not?" Go if at least 8 of 12 scan again unprompted in week 2, at least 4 say they would pay, and OCR field accuracy passes.
