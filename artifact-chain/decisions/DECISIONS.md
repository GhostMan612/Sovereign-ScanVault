<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault artifact chain decision log. -->
# Decision log — Sovereign-ScanVault

Append-only. New entries go at the end, in `D-####` order.
Never edit, reorder, or delete an existing entry — correct one
by appending a new entry that references it. Format:
`decisions/decision-template.md`.

## D-001 — 2026-12-09 — Glenn

- **Artifact / gate:** `intent/scanvault-mvp.md` (this chain);
  governing artifacts: `offline-pdf-scanner-validation-pack.pdf`
  (11 pages) and `offline-pdf-scanner-mvp-spec.pdf` (22 pages),
  Drive folder "Sovereign-ScanVault", Dec 2026.
- **Question:** Which money-making app do we build first?
- **Previous decision:** None — first decision.
- **New decision:** Build Offline PDF Scanner + AI (working
  name "ScanVault", placeholder pending Play/trademark check).
  Narrow MVP only: Must M-01 to M-07, Flutter, bundled ML Kit
  OCR 16.0.1, on-device AI summary with L1/L2/L3 fallback,
  Free 10 scans/mo + 3 summaries/mo with no watermark, Pro
  $4.99/mo / $39.99/yr hero / $79.99 lifetime in test Cell B
  only, no weekly billing.
- **Reason:** Microsoft Lens was removed from Play 9 Feb 2026
  and new scans stopped 9 Mar 2026; its replacement OneDrive
  saves only to the cloud. Every leading scanner earns the same
  1-star reviews (paywall after the scan, watermark, cloud
  loss, unverifiable privacy); an offline app that inverts all
  four has a real, specific opening. The validation pack's
  verdict was "build a narrow MVP and test it, do not build a
  full scanner suite" — no guaranteed income claimed.
- **Supersedes:** none.
- **Signature:** Author: Glenn — Model: n/a (human decision) —
  Timestamp: 2026-12-09 (date only; exact time not recorded).

## D-002 — 2026-12-10 — Glenn

- **Artifact / gate:** `lib/core/constants.dart`,
  `android_overlay/app/build.gradle.kts`,
  `android_overlay/app/src/main/AndroidManifest.xml`,
  `bootstrap.ps1`; `SCOPE_LOCK.md`, `soul.md`, `memory.md`,
  `GEMINI-HANDOFF.md` updated to match.
- **Question:** What is the app's name and Android package ID
  before running `bootstrap.ps1`?
- **Previous decision:** D-001 — working name "ScanVault",
  placeholder pending Play/trademark check; scaffold package
  ID `com.toxiccreationz.scanvault` (Gemini's choice, not in
  the spec).
- **New decision:** App name **Sovereign ScanVault**, package
  ID **com.sovereign.scanvault** (matching `com.sovereign.mantle`).
  Play permanently locks the applicationId on first upload, so
  this is decided before bootstrap, not after.
- **Reason:** Glenn: "I said Sovereign ScanVault." The
  fleet-aligned ID keeps the Play URL brand-neutral if the
  display name ever changes, and matches the Sovereign fleet
  naming (`com.sovereign.*`).
- **Supersedes:** D-001 on the name only (the rest of D-001
  stands). Play listing search and trademark check for
  "Sovereign ScanVault" remain open before the production
  listing — the name is locked for the repo and bootstrap,
  not yet cleared for the store.
- **Signature:** Author: Glenn — Model: n/a (human decision) —
  Timestamp: 2026-12-10 (date only; exact time not recorded).
