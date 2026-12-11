# Kickoff

What the lead does before the first worker types. Cheap here, expensive to discover mid-job.

## Definition of done

Write it in the plan file (`state/plan.md`, or the project's equivalent) before any dispatch:

- One line per feature, mapped to the reference behaviour it must match. When the owner says "all the main
  features of X", list X's features and mark which ones are in; the list is the contract, not the phrase.
- **Parity is the ceiling.** If the reference emits naive output for a case (a plain `ALTER`, no planning
  across combinations), matching it is done. Doing better is a ratchet-ledger line with a cost.
- The proof each line needs: a gate command, a scenario screenshot, or both.
- What is explicitly out: the `LIMITS` file starts at kickoff, not at the end.

## Day-1 recordings

Before writing any fake, record the real thing it stands for and commit the recording:

- Host primitives the product calls (prompts, dialogs, storage, clipboard, window APIs): call each once on the
  real host and save the exact shapes and behaviours.
- External data shapes (DB metadata queries, API responses, CLI output) from each supported version.
- Pin fakes to recordings: a test fails when a fake's behaviour or shape diverges from its recording.

A fake invented from docs lets whole features pass against a host that behaves differently; one such
divergence found late (a password prompt that saved the wrong value) cost a class of rework that a
recording on day 1 would have prevented.

## Shared resources

Name each exclusive resource (dev database, device, port range), the lock that guards it, and its rule:

- Per round, workers run the resource-free gate only.
- The resource gate runs at milestone merges, once. A gate that is unreliable when run once is a flake to
  fix, not a reason to run every gate twice.
- Write the resource's known failure modes (memory, restarts) in the plan with the recovery command, so a
  dead resource voids one gate, not a day.

## Isolation

Every job lives on a work branch; every worker gets its own worktree. Follow the project's Git rules; load
[`git-change-workflow`](../../git-change-workflow/SKILL.md) when they are unclear.

1. **Baseline.** No commit yet → commit the current state; no repository → `git init` and commit.
2. **Work branch.** `git branch <type>/<slug> <base>` without switching the user's checkout.
3. **Worktree.** `git worktree add .worktrees/<task> -b <type>/<slug>-<task> <type>/<slug>`; keep
   `.worktrees/` ignored (`.git/info/exclude` when `.gitignore` should not change).
4. **Validation sees the worktree.** If a container bind-mounts the main checkout, repoint it or say in the
   brief that validation happens after the merge.
5. **Only tracked files exist in a worktree.** Check that every contract the worker must read is there
   (`git -C .worktrees/<task> ls-files | grep -i <spec>`); commit it or copy it in.
6. **The brief lives in the worktree** (`.brief-<task>.md`, uncommitted): workers often cannot read outside
   their directory, and a denied read looks like a brief nobody opened.
7. **A worker with a shell can scaffold into the parent checkout.** After every round run `git status
   --short` in the main checkout too, and delete stray files before reviewing.
8. **A second job while one is live gets its own worktree**, and both briefs say which tree each owns.

## Preflight

Run the validation command in the fresh worktree and record the exit code and tests already failing. A
missing database or container is caught here instead of costing a round, and "tests pass" gets a baseline.
Read the brief as the build will: every version it names must agree with every other one.

## Status file

One append-only file per task, `.worktrees/state/<task>.status`, outside the worker's tree. The worker
appends claims (`working:`, `done:`, `blocked:`, `needs-decision: <key> <question>`, `paused: … until <ISO>`);
the lead appends verdicts (`accepted: <commit> — <what>`, `rejected: <n> open — <findings>`,
`stalled: <ISO>`). Nobody rewrites a line. Read the tail, never the terminal history. Examples:
[`worker-brief.md`](worker-brief.md#status-file-lines).

## Handoff file

The lead keeps `state/lead-handoff.md`: heads (branch → sha), live tabs (ID, seat, model), open tasks with
their round count, the debt list location, and the owner's standing decisions. Update it at each milestone
and before any known quota wall; a fresh lead must resume from it without reading transcripts.
