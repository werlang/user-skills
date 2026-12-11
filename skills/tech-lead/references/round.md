# The round

The per-task loop. The lead runs it; a supervisor seat runs it for one track when the job has one
(see the topology in [`../SKILL.md`](../SKILL.md#1-topology-and-seats)). One driver, one worker, one task.

## The one rule

> Take a turn when the decision could change what gets committed.

Framing, judgement, authority and escalation qualify. Waiting, detecting and classifying are a script or a
blocking wait. Reading a terminal to learn whether something is still running means the rule is broken.

## 1. Brief and dispatch

- Write the brief first ([`worker-brief.md`](worker-brief.md)); all eight fields, including the round budget and
  the severity gate copied from the plan.
- Name the reference implementation and quote its real tree (folder spelling, file names, conventions);
  a worker free to invent scaffolding produces a tree that is discarded whole.
- Say which contract wins where two disagree (spec vs house style) and name the known differences.
- Say which actor produces which evidence: the worker the code and tests, whoever has the tooling the
  screenshots.
- Deliver the brief as the **first message**; confirm a first `working:` line or a visible working state.
  An unconfirmed dispatch is not a started task.
- A premise that changes mid-flight (the owner swaps a reference, a driver, a design) invalidates the round:
  stop the worker, fix the brief, dispatch again.

## 2. Wait by blocking

The worker ends its turn after `blocked:`, `needs-decision:` or `done:`. Block on it:

- `hc wait <t>` (or `hc send <t> <text> --wait`) for an `hc` terminal.
- `herdr agent wait <name>` for a Herdr agent.

Stalls are caught by the lead's scheduled watch ([`liveness.md`](liveness.md)), not by polling turns.

## 3. Verify by proof

Accept only on evidence you produced. Stop at the first failure:

1. Run the validation command; record the exit code. Non-zero → `rejected:`, send back.
2. Re-run every number the worker claims.
3. Map each open finding to a diff hunk, or mark it unaddressed. Build the diff with `git add -A -N` before
   `git diff <base>` so new files appear.
4. Grep the **enforcement point** each fix names and quote the line; a `done:` line is a claim, the diff is
   the fact.
5. Only for a visual criterion, open the screenshot at full size.

Rounds do **not** get an independent review, a mutation check or the shared-resource gate; those run at the
milestone ([`review.md`](review.md)). A verdict written before you read findings that arrived mid-turn is
void: re-open it.

**Context budget:** read the status tail, the evidence block and this round's diff. Never earlier
transcripts or full terminal history.

## 4. Commit

After an accepted round, commit in the worker's worktree: atomic Conventional Commits, one logical change
each, unless the project says otherwise. The worker never commits, switches branches or stashes.

## 5. Bound the loop

- The task's round budget (default 3) is final; at the cap, cut per [`../SKILL.md`](../SKILL.md#3-budgets-and-stopping-rules-defaults).
- Two failed fixes on one finding → stop that finding; a fresh reviewer looks at it alone, without your
  narrative, or it goes to the debt list.
- A finding that survives two rounds unchanged is a brief defect: [`review.md`](review.md#same-finding-twice).
- A worker near its context limit is replaced: new worker, same worktree, brief plus the status tail.

## 6. Do it directly instead

Only a supervisor seat may do a task itself, and only when the change is smaller than its brief or nothing
can block on the worker. The lead never implements.

## 7. Close the job

After the last milestone review passes:

1. Merge each worker branch into the work branch (`git merge --no-ff` by default); resolve conflicts or send
   them back as a round.
2. Re-run the validation command and the shared-resource gate on the work branch, once.
3. `git worktree remove`, `git branch -d` the merged worker branches, `git worktree prune`.
4. Close the watch and the worker and reviewer tabs you created, unless asked to keep them.
5. Delete status files only after the final report is delivered.

The work branch is integrated into the owner's branch only under the job's Git rules; never push unless
authorized.
