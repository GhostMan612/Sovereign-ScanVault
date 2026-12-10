<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault artifact chain, adapted from ~/workspace/council-overlay/artifact-chain/review/REVIEW.md. -->
# Review guide — Sovereign-ScanVault

Written before the diff exists: review passes, severity
definitions, and merge thresholds. Tighten the thresholds for
the project's real risks — these defaults are a floor, not a
ceiling.

## Severity definitions

- **P0 — merge blocker.** Wrong behavior that ships to the
  user, a safety or data-integrity violation, a red
  verification gate, a requirement with no implementation or
  no check, document content leaving the device, a charge
  path that is not traced, a watermark or interstitial ad.
  Fix in the same PR; no merge with an open P0.
- **P1 — fix before merge unless explicitly deferred** with
  a reason recorded in the PR. Wrong-but-contained behavior,
  missing tests for new behavior, docs describing behavior
  that changed, a Data Safety declaration that does not
  match the binary.
- **P2 — fix or file.** Edge cases, hardening follow-ups,
  naming drift. If deferred, file it as a dated note in the
  PR or a new intent — never silently dropped.

## Review passes (in order)

1. **Spec trace.** Every spec requirement maps to code or a
   check; every code change maps to a requirement. Orphans
   are findings. Trace IDs: M-01…M-07, AT-01…AT-14.
2. **Safety.** Any path that mutates, deletes, moves, charges,
   or shares real data or money is traced from trigger to
   effect. Assume inputs are wrong, misheard, or adversarial.
   Billing: no weekly product, one Pro tier, restore on the
   paywall, paywall never mid-document.
3. **Privacy boundary.** Any path that could move document
   content, OCR text, filenames, or extracted fields off the
   device is a P0. Core features must work in airplane mode
   (AT-01). No analytics SDK that receives document content.
4. **Boundary.** Interface contracts match on both sides:
   function names, argument keys, constants, and error shapes
   agree. Check both sides of every boundary the change
   touches — especially `extract/` (pure text) vs `summary/`
   (model) and `billing/` (Play) vs the UI.
5. **Failure behavior.** Every new failure mode is surfaced
   in words and leaves the system usable. Silent fallbacks
   and swallowed return values are findings. OCR finding no
   text must say so plainly; a missing model must deliver
   the L2 result, never a spinner past 30 seconds.
6. **Docs.** The docs that describe the changed behavior match
   the shipped behavior. Stale wording is a P1. The Play
   listing must say "printed text" — never promise
   handwriting in v1.

## Merge thresholds

- No open P0. No red verification gate.
- Chain-consistency check passed: no orphan requirements,
  no orphan tasks.
- Verification claimed in the plan is recorded (command,
  result, and where it ran). A review alone never satisfies
  a runtime, device, or integration check. AT tests run on
  the Moto G-class reference device, results logged per
  build number.
- For high-cost changes (data mutation, money, security):
  independent review pass — reviewer pass is not the
  builder's pass.
- Standing merge rule honored: CI green on the PR head +
  MERGEABLE/CLEAN, drafts ready first, squash-merge, prune
  only after confirming the merge, never chained; red stays
  open.

## What review does not do

Review does not re-decide the intent. If review finds the
intent itself wrong, that is a reversal: record it dated in
the intent (reason, what it supersedes) and re-run the gates;
do not quietly rewrite the intent mid-review.
