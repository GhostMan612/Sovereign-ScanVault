<!-- Genesis: new file, 10 Dec 2026 — Sovereign-ScanVault artifact chain. -->
# plan/

One file per change: `plan/<slug>.md`, matching its intent's and
spec's slug.

The plan is the **how**: files to change and where, order of
work, risks, and proof per task. The agent works the plan until
the checks pass. There is no one-size-fits-all plan shape; the
plan may carry whatever structure the change needs as long as
every task names its files, its done-condition, and its proof.

Rules:

- Order tasks by dependency: foundations before the features
  that depend on them. For the MVP, the order is the spec's
  B1–B5, billing last. Note which tasks can run in parallel
  and why.
- Every task cites the requirement ID(s) it implements
  (M-01…, AT-01…). The chain-consistency check enforces this.
- No implementation is authorized by the plan alone. The
  spec's approval authorizes implementation, task by task,
  with review.
- If a task's diff grows past one reviewable change, split it.
- **No plan file exists yet.** The first plan is written at
  B1 from the approved MVP spec, not before.
