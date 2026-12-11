# Liveness

The lead is responsible for noticing that nothing is happening. Reacting only to inbound messages lost six
hours once, when two agents stopped on a network error after a limit reset and nobody wrote in.

## The watch

From the first dispatch until the job closes, keep a scheduled wake every **30 minutes** that does not depend
on any agent writing to you: the harness scheduler (a self-paced `/loop`, a cron task) or a background `hc`
job. On each wake:

1. `scripts/stall-check.sh <state-dir> [minutes]` lists status files whose last line says `working:` (or that
   have no verdict after `done:`) and that have not changed for longer than the threshold (default 30).
   Exit 0 = nothing stale; exit 1 = stale files listed; exit 2 = usage error.
2. Read each live tab's Herdr state (`herdr agent get <name>` / `hc get <t>`). `idle` with a `working:` tail,
   an error screen, or a limit banner is a stopped agent.
3. For a stopped agent, read its last screen once, then nudge it (`continue from the status file`) or
   replace it with a fresh one from its brief and status tail. Append `stalled: <ISO>` first.
4. If nothing changed, record nothing and do not message the owner.

Inside a round, a tighter stall rule still applies to a worker the lead is blocking on: unchanged screen,
no worktree writes and no status line for 10 minutes while the tail says `working:` is stuck, not busy.
Set a different threshold in the brief when a task is known to be slow.

## Quota walls

- Read remaining usage before a long round; the Herdr skill's limits reader is
  [`../../herdr/scripts/agent-limits.py`](../../herdr/scripts/agent-limits.py). The same weekly bucket can be
  spent through two clients, so a healthy number in one door can be exhausted in another.
- **Never read quota from a fresh probe while a run is live:** a second session gets the same "usage limit"
  text with quota left. Check by exact process name first ([`harness-probes.md`](harness-probes.md#reading-a-refusal)).
- Before a known wall, update `state/lead-handoff.md` ([`kickoff.md`](kickoff.md#handoff-file)).
- Record the reset time verbatim. Schedule the wake at that **absolute** ISO time with timezone plus 3
  minutes; compound relative strings (`3h53m`) are rejected by single-unit schedulers.
- **Before cancelling or replacing a scheduled resume because the primary harness recovered, read the
  scheduler's job history, `git log -1` and the running processes.** A job whose scheduled time already passed may
  have executed: it advanced `HEAD` or left dirty worktrees and status files that the next brief must build on,
  not overwrite.
- On wake: `date`, probe and resume in the same step (a reset read minutes ago is stale). Resume **every**
  agent that stopped; none of them resumes on its own after a limit or a network error. Then run the watch
  once immediately.
- Across consecutive resets, lead each update with the commits integrated since the previous one, so
  progress does not read as a loop.

## Kills and leftovers

- **Kill by exact PID, never by pattern.** `pkill -f <script>` matches the invoking shell. Read PIDs with
  `ps -eo pid,etime,args`, kill the wrapper and the harness child, confirm with `ps -p <pid>`.
- **`ps` truncates long command lines to the terminal width, so a pattern-based kill silently misses the tail it
  was looking for.** `ps -eo pid,args` cut at ~80 columns hides the `--add-dir <worktree>` argument, the loop kills
  nothing and the report says "no survivors" while the old agent keeps writing the tree. Use
  `ps -eo pid,ppid,args -ww`, `pgrep -af`, or `tr '\0' ' ' < /proc/<pid>/cmdline`, and after killing list the
  survivors again in the same wide form — the kill is only proven by the second listing.
- After interrupting a role, check its Herdr tabs and stop any downstream agent still working on the tree;
  record uncommitted work in the next brief.
- **After a quota cut with pre-seeded worker trees,** diff each tree against its seed
  (`diff -rq -x .git <seed> <tree>`) to tell untouched seeds from real partial progress.
- **After a reboot,** check `uptime` and `who -b`: a boot inside the run's window with no wrapper process means
  the round ended without a report, and its dirty files are uncommittable. Re-dispatch with the facts.
- A progress message ("awaiting the worker") is not delivery: inspect the worker's tab and resume from the
  verified branch, commits and findings.
