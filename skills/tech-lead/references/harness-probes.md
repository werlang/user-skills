# Harness probes and role capabilities

Use these notes to resolve the assigned model and effort and interpret startup errors.
Use the [Herdr dispatch steps](../SKILL.md#5-dispatch-herdr-is-the-only-path) for any live agent call,
including an availability or capability probe. Check the exact refusal text before drawing
conclusions about quota or auth. Keep the owner's model and effort.

## One-shot availability probe

When an availability probe is needed, start the assigned harness in a named Herdr tab using
the resolved model and effort and submit a minimal prompt such as “Reply only: ok.”

Unknown model ids arrive by name from the owner (`fable`, `gemini-4-neon-medium`, `gpt-6.2-sol`).
Probe the literal id; if it fails, quote the error and wait for a replacement instead of picking the
nearest known model.

## Owner shorthand → invocation

The owner names roles by family, not by flag (`"agy neon low"`, `"opencode ds 4.1 max"`). Resolve to exact
flags before probing, and echo the resolved form back when confirming the assignments:

| Said | Harness, model, effort |
|---|---|
| `agy neon low` | `agy --model gemini-4-neon --effort low` |
| `agy argon medium` | `agy --model gemini-4-argon --effort medium` |
| `codex sol medium` | `codex -m gpt-6.2-sol -c 'model_reasoning_effort="medium"'` on the installation whose model catalog maps Sol to GPT-6.2-Sol |
| `opencode ds 4.1 max` | `opencode mini -m "opencode-go/deepseek-v4.1-flash#max"` on builds whose `mini --help` lists `-m` |

A family name alone is **not** a model id: `agy --model neon` exits `status: ERROR` and prints every model with
its effort level. Read that list, take `<family>` plus the effort the owner named, re-probe — and never report
the family name as an unavailable model.

**On `agy` the effort can live in the id or in the flag, and it differs by family — probe both forms.** `agy models`
prints ids **with** the tier suffix (`gemini-4-neon-low`, `gemini-4-neon-medium`) and those run as-is; for Gemini the
unsuffixed family id plus `--effort low` also answers on this build. Claude ids carry the tier in the id only
(`claude-opus-5-5-medium`), and the same call with `--effort medium` exits `invalid model selection …: --effort is not
supported for model "claude-opus-5-5"`. Copy the **first column** of `agy models` — the display column
(`Gemini 4 Neon (Low)`) is not an id, and a guessed punctuation variant (`claude-opus-5.5-medium`) fails the same way.
Two probes settle any new id: the suffixed one, then family-plus-flag.

**Where `agy` can be probed from depends on the host.** On a Linux host (verified on the rpi5) `agy models` and
`agy --print` authenticate over a plain ssh call. On macOS the grant is in the login keychain, which refuses
non-interactive access, so the probe must run inside the GUI session — through Herdr (`hc exec agy models`). A
refusal there is a transport problem, not an expired login.

## Reading a refusal

- **"You've hit your usage limit … try again at HH:MM"** — a real quota wall. Carry the reset time
  verbatim, then re-read the clock at dispatch: the window may already be open by the time the
  brief is written. When the owner names a fallback harness after one hits quota, probe the fallback
  on the target host before promising or scheduling it — a second CLI on the same box can already be
  in its own quota cooldown and carry a different reset time.
- **The same text while a run of that harness is live** — a refused second session, not exhaustion.
  Before probing, query the direct executable by exact process name (on Linux, Claude Code: `ps -C claude
  -o pid,etime,args=`; for Codex on hosts running a persistent `codex app-server` daemon, filter
  `ps -C codex -o pid,etime,args=` for the `exec` subcommand in argv rather than scanning all
  processes' `args` for `"codex exec"`). Do not grep for `claude -p` or `"codex exec"` across
  unfiltered `ps` output: `ps ... args` includes both the checking shell's own command line and any
  other harness's prompt text that mentions the string, causing false-positive live-run blocks. For
  wrapped harnesses, inspect registered wrapper/child PIDs rather than a substring match. A live run
  explains the refusal; it does not prove quota exhaustion.
- **"Failed to authenticate: this login reached its time limit"** — an expired login, not a quota.
  It needs an interactive `claude auth login` by the owner; say so and do not retry in a loop.
- **The owner insists he just logged in and it worked for him** — the grant is stored **per user**:
  `~/.claude/.credentials.json` under the HOME of whoever ran the login. An agent whose shell runs
  as another user (root versus `ubuntu`) reads a different, stale file and keeps failing. Check that
  file's mtime and JSON (`accessToken`/`refreshToken` empty, `expiresAt: 0`, `loginEnded:
  "time_limit"`) and `ls -d /home/*/.claude` for a second store; a credential file rewritten at the
  moment of your own failed attempt is your attempt, not his login. The fix is `claude auth login`
  under the same user/HOME the dispatch runs as, or `claude setup-token` plus
  `CLAUDE_CODE_OAUTH_TOKEN` for unattended runs — quote the file evidence instead of retrying.

## Capability probe by role

Availability is not capability. A model can answer `ok` and still be unable to act:

- **Tech lead** — needs shell access and the ability to dispatch downstream roles through Herdr.
  From the interactive harness, verify repository access with `git log -1 --oneline` and Herdr
  access with `herdr-app ls` on desktop or `herdr tab list --workspace "$HERDR_WORKSPACE_ID"` in the TUI.
- **Reviewer or supervisor seat** — needs to read the tree and run the reproduction. Probe with a read command, and
  keep it read-only in the brief ("writes only `findings.md`").
- **Worker** — needs writes confined to one worktree. State the worktree path in the brief; a worker
  without one edits the wrong tree.

## Killing and sweeping

```sh
# Exact executable-name queries avoid matching this shell's command line.
ps -C claude -o pid,ppid,etime,args=
ps -C codex -o pid,ppid,etime,args=
ps -C agy -o pid,ppid,etime,args=
ps -C opencode -o pid,ppid,etime,args=
kill -9 <wrapper_pid> <harness_pid> <worker_pid>
ps -p <pid> >/dev/null 2>&1 && echo alive || echo stopped
```

Never `pkill -f <pattern>`: the pattern matches the shell running the command itself. After a kill,
re-list and kill the worker CLI the harness spawned — it survives under `init` and keeps writing to
the worktree the next round is about to use.
