# Review

## Who reviews, and when

| When | Who | What it gets |
| --- | --- | --- |
| Every round | The lead (or the supervisor seat), by proof | Gate exit code, claimed numbers, diff, enforcement points ([`round.md`](round.md#3-verify-by-proof)) |
| Each milestone merge, once | A fresh reviewer in its own worktree and Herdr tab, never saw the rounds, **different family** from the workers | The definition-of-done lines of the milestone, the diff from base, the gate commands |
| After the milestone's fix round, once | Closing pass (same or fresh reviewer) | Only the fixed findings |
| Trunk, or a final pass the lead will defend | [`code-review`](../../code-review/SKILL.md), within the same budget | As above |

The worker never reviews its own work. Independence beats raw power: a reviewer that runs the command
outranks a stronger one reading the author's summary.

## Milestone review brief

- Scope: the milestone's definition-of-done lines and the diff from base. Not "find everything".
- Every finding carries a severity, `file:line`, a user scenario, and a **repro** (a command, a throwaway
  script against the project's own modules, or a screenshot sequence). A finding without a repro is a
  question, not a finding.
- Severity scale (from [`../SKILL.md`](../SKILL.md#3-budgets-and-stopping-rules-defaults)): **high** = user-visible wrong
  result, data loss or corruption, security exposure, crash in a main flow. Everything else is medium or low.
- Verdict line up front: `APPROVE` or `REJECT — N high, M medium, K low`. The quorum is written in the brief:
  `APPROVE` means zero highs; mediums never block a merge.
- The reviewer writes `state/review-<milestone>.md`, read-only everywhere else.
- If the reviewer cannot install the toolchain, it still owes a repro: scripts against an in-memory store
  or fake transport, plus one mutation per finding.

## After the review

1. Highs → one fix round, briefed with each high as an acceptance criterion and a mutation check ("restore
   the bug, the new test goes red").
2. Mediums and lows → the debt list, one line each, and `LIMITS` when the user can hit them.
3. Closing pass: send the previous findings file, the diff and the gate commands; require one line per high,
   `F1 closed` / `partial` / `open`, each with the enforcement point and the probe that fails without the fix.
   New findings from the closing pass that are not regressions go to the debt list.
4. Merge. A high still open after the closing pass is a scope decision: cut the feature behind a refusal, or
   escalate the cut. It does not buy another review cycle.

If the reviewer's harness refuses the brief (a provider safety filter, a quota), rerun the brief unchanged
on the fallback the owner named; never reword a brief to get past a filter.

## Same finding twice

A finding that survives two rounds unchanged is a brief defect, not a worker defect. When one invariant (one
purchase, one charge, one saved password) can be reached from two entry points, fixing each path in turn
leaks through the other, and every green suite hides the leak further. Stop per-path patches: write one
structural change (a single persisted attempt written before the first request and immutable until it
resolves, with recovery on load) and make its acceptance a reproduction of the defect on the pre-fix tree.

## Debt list

One file per job (`state/debt.md` or the project's equivalent):

```text
<severity> <id> — <finding> — <file:line> — <why it waits> — <round/review that found it>
```

The final report carries its delta. Items the user can hit also go to `LIMITS` in the product's docs.
