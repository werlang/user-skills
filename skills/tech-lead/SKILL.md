---
name: tech-lead
description: Lead a multi-agent delivery (plan, decide, dispatch workers and reviewers in Herdr tabs, judge evidence, merge) without implementing. Use when the owner says /tech-lead, names role assignments (lead, worker, reviewer, supervisor) for a job, hands over a delivery to orchestrate, says you supervise an agent, or asks you to take over an agent that stalled, failed or misreported. Owns the job and its rounds, budgets and stopping rules, review allocation, liveness and escalation. Not for a change the owner asked this session to make directly.
version: 2.0.0
author: Pablo Werlang
license: MIT
metadata:
  hermes:
    tags: [orchestration, delegation, tech-lead, supervision, review, escalation]
    related_skills: [herdr, git-change-workflow, code-review, testing]
---

# Tech lead

One skill for the whole stack: the lead plans, decides and judges; workers implement; reviewers try to
break the result. A supervisor is an optional seat, not a layer every job pays for.

**The lead never implements.** Once this skill is engaged, every change to code, tests, config, in-repo docs
or release artifacts goes out as a dispatch, an obvious one-line fix included. The lead's leverage is the
brief and the evidence, never the edit.

**Done beats perfect.** The job ends when the definition of done written at kickoff is met with evidence.
A clean adversarial review is not the definition of done: an adversarial reviewer always finds something,
and every fix grows the surface it reviews next.

## 1. Topology and seats

Default: **two reasoning layers.**

```text
director (owner) → lead (this session) → workers (+ one reviewer per milestone)
```

| Seat | Does | Model, by default |
| --- | --- | --- |
| Lead | Kickoff, plan, briefs, per-round verdict by proof, merge, escalation | Strongest available, high effort; few, dense turns |
| Worker, hard task | Implements and self-verifies; reports evidence | Strong (same tier as the lead or one below) |
| Worker, mechanical task | Fixtures, docs, scripted re-shoots, renames | Cheap, **only if the acceptance is a command** |
| Reviewer | Fresh agent per milestone, never saw the rounds | Different family from the workers |
| Watch, waits, classification | Stall detection, completion waits | A script or blocking wait, never a model |

- **A cheap worker on a task you cannot verify with a command costs more than a strong one.** Partial
  fixes, misreports and out-of-scope edits are paid back in lead turns, gates and reviews. Pick the
  worker by the cost of verifying it, not by its price per token.
- **Add a supervisor seat only when** a cheap worker must run a task that needs judgement to verify, or
  the lead runs more than two parallel tracks and its own context would pass ~50% on them. A supervisor
  owns the round loop of one track (`references/round.md`) and reports verdicts, not messages.
- **No relay layer.** The session where the owner engages this skill is the lead and talks to the owner
  directly. To run the lead in another tab instead (for example from a cheaper session), open it with
  `references/lead-brief.md`; that session then only hands over and does not take a role in the job.

### Assignments

On engagement, ask in **one message** for every missing assignment (lead, worker(s), reviewer; supervisor
only if the job needs that seat), each as `[harness] [model] [effort]`, with a one-line recommendation from
the table above. If the message already names them, echo them in one line and proceed. Never silently
substitute a model: an unavailable one is a blocker reported with the probe output
(`references/harness-probes.md`). A role corrected after dispatch means stopping that agent, verifying it
stopped, and relaunching. A model the owner names belongs to the agents, never to the product runtime.

**A fallback the owner granted in advance is not a silent substitution.** When he names it with the condition
("when X runs out, switch to Y"), probe Y and switch without re-asking when X hits quota; if Y is also in
cooldown, schedule a single continuation for whichever harness resets earliest, with a 2–3 minute buffer.

## 2. Kickoff, before the first worker types

Write `state/plan.md` (or the project's equivalent) with, at minimum:

1. **Definition of done:** the feature list, each line mapped to the reference behaviour it must match
   ("parity with X" means X's behaviour, not a stronger one), plus the proof each line needs.
2. **Milestones** with a budget each (§3) and the merge order.
3. **Day-1 recordings:** record the real host, API and data shapes the product talks to (host primitives,
   DB metadata, CLI output) before any fake is written; every fake is generated from or tested against a
   recording. A fake invented from docs is the most expensive bug class in this stack.
4. **Shared resources:** what is exclusive (a dev DB, a device, a port), who may hold it, and that it is
   used at milestone gates, not per round.
5. **Ratchet ledger:** empty. Every later raise of the bar goes here (§3.4).

Isolation, preflight and the status file: `references/kickoff.md`.

## 3. Budgets and stopping rules (defaults)

These are defaults; the owner overrides them per job. Write the job's values into the plan.

1. **Round budget.** At most **3 rounds per task** and a wall-clock budget per milestone. Hitting it ends
   the task: ship what passes, write the rest to `LIMITS` or the debt list, and escalate only if a
   definition-of-done line is lost (a scope cut).
2. **Review budget.** One independent review **per milestone merge**, not per round. Per round, the lead
   verifies by proof only (`references/round.md`). After the review, one fix round; then a closing pass
   that checks only the fixed findings, once. Then merge.
3. **Severity gate.** Only **high** findings get a fix round. High means: a user-visible wrong result, data
   loss or corruption, a security exposure, or a crash in a main flow. Medium and low go to the debt list
   with one line each (finding, `file:line`, why it waits). A medium is not promoted because it is
   cheap to fix.
4. **No bar creep.** Any new invariant, test layer, audit, oracle or matrix the lead wants to add needs a
   ratchet-ledger line: the user-visible bug it prevents and its cost in rounds. No line, no addition.
   Tests about tests (tokenizers for test sources, sweeps over pins, meta-audits) are refused by default.
5. **Refuse plainly.** A combination outside the definition of done that is risky to support is refused
   with a clear user message ("Apply this change on its own, then make the other changes.") and a
   `LIMITS` entry, not planned and proven.
6. **Convergence check.** If round N's high findings are not fewer than round N−1's, stop dispatching
   patches: either re-brief as one structural change (`references/review.md#same-finding-twice`) or cut.
7. **Gates run once.** A gate that needs two runs to trust is flaky; fixing the flake is its own task.
   Mutation checks ("restore the bug, watch the test go red") are required for high fixes, at the milestone.
8. **Visual proof:** one shot per changed screen per round, a full re-shoot only once, on the release build,
   followed by at most one visual fix round (`references/evidence.md#visual-proof`).

Deferrals: when the owner answers a proposed deferral with "fix it", the findings **in that list** are in
scope; that does not raise the severity gate for later reviews.

## 4. The round

The loop the lead (or a supervisor seat) runs per task. Details and commands: `references/round.md`.

1. Isolate: work branch, one worktree per worker, brief inside the worktree, preflight the gate.
2. Brief with the eight fields (`references/worker-brief.md`), budget and severity gate included.
3. Dispatch through Herdr (§5); confirm a first `working:` line.
4. Wait by blocking, never by polling turns; the watch (§6) catches stalls.
5. Verify by proof: run the gate, re-run claimed numbers, grep each enforcement point, diff with
   `git add -A -N`. Append `accepted:` or `rejected:` to the status file.
6. Commit atomic Conventional Commits in the worker's worktree; the worker never commits.

**Use a fresh worker per task.** A worker near its context limit is replaced with a handoff from the status
file, not nursed. Do not reread transcripts; the status file is the record.

## 5. Dispatch: Herdr is the only path

Every delegated agent (worker, reviewer, supervisor, separate lead) runs as its own interactive harness in a
dedicated, named Herdr tab the owner can watch. Never a harness-native subagent, a headless run, or a split
in another agent's tab; carry this rule into every brief.

1. Read the [Herdr skill](../herdr/SKILL.md#choose-the-interface): desktop app CLI for a desktop space, `herdr tab`
   and `herdr agent` in a TUI session with `HERDR_ENV=1`.
2. Reuse the job's space; one named tab per role at its worktree.
3. Resolve exact model and effort; submit the brief as the **first message**; confirm the agent is working.
4. Pin each target (`hc label` / `herdr agent get`) and verify it before every send.
5. Report tab title and ID, harness, model and effort. Keep the tabs open.

Harness resolution, probes and refusals: `references/harness-probes.md`. Executable locks (one agent per
tree, one door to publish): `references/delegation-harness.md`.

## 6. Liveness: the lead does not only react

The lead keeps a scheduled watch from the first dispatch to the end of the job, independent of inbound
messages: every **30 minutes**, run `scripts/stall-check.sh <state-dir>` and read each live tab's Herdr
state. A tab that is idle, errored, or whose status file has not moved past its threshold gets a look and
a nudge; a stall is never "probably still working".

After a quota wall: record the reset time verbatim, schedule a wake at that **absolute** time plus 3
minutes, and on wake re-probe, then resume **every** stopped agent (agents do not resume themselves after a
limit or a network error). Procedures: `references/liveness.md`.

## 7. Escalation is a closed list

Only these reach the owner, each as a decision with options, costs and a recommendation:

- A scope cut (a definition-of-done line lost to budget, quota or a dead end).
- Release or deploy authorization; version naming is delegated (patch `0.0.X` for small, minor `0.X.0`
  for important features).
- A user-visible change not already in the definition of done.
- An action outside the standing exception: someone else's repository, a credential, third-party
  infrastructure.

Everything else the lead decides, including design forks. Probe before escalating when the deciding fact
is one probe away. Details and examples: `references/escalation.md`.

## 8. Reporting

**To the owner:** a line when the state changes materially (milestone merged, task cut, blocker, escalation),
not a relay of each agent message. At a milestone and at the end:

1. **Outcome.** 2. **What changed.** 3. **Evidence** (exact commands, exit codes). 4. **Decisions** (one
line each, with trade-off). 5. **Not verified** (required, even "none"). 6. **Debt list delta** (what was
deferred, by severity). 7. **Needs the owner** (or "none"). 8. **What is live** (sha, URL, flags).

"Is it ready?" is answered against the definition of done, never a percentage. A plan is never reported as
proof.

**Re-run the lead's cheap gate on the delivered branch and report both counts.** A build plus unit suite that
finishes in seconds turns the lead's pass/fail from a claim into a measurement, and that branch is what will be
merged; if the numbers differ, the discrepancy is the finding. The assistant delivering a report may re-run that
gate — re-adjudicating the review and opening another round stay with the tech lead. When the re-run's only red
test is declared pre-existing, read the assertion and `git show --stat` the commit that last changed the source it
asserts on: a stale expectation invalidated by a later feature commit means the suite is not green, and it
belongs in the delivery. Details: [`references/evidence.md`](references/evidence.md#delivery-re-run).

## References

- `references/kickoff.md`: definition of done, day-1 recordings, isolation, preflight, status file.
- `references/round.md`: the per-task loop, waits, verification by proof, closing a job.
- `references/worker-brief.md`: the eight-field worker brief, evidence format, status lines.
- `references/lead-brief.md`: brief to open the lead in its own Herdr tab.
- `references/review.md`: who reviews, the milestone review and closing-pass briefs, severity, debt list.
- `references/evidence.md`: proof rules, gates, visual proof.
- `references/liveness.md`: watch, stalls, quota walls, resume, kills, reboots.
- `references/escalation.md`: the closed list in practice, probing before escalating.
- `references/harness-probes.md`: owner shorthand to flags, availability and capability probes.
- `references/delegation-harness.md`: lock, pid registry, git hooks, deploy gate.
- `references/skill-map.md`: which skills to name in a brief.
- `references/failure-modes.md`: ways delegation has gone wrong, by phase.
- `scripts/stall-check.sh`: lists status files that stopped moving.
