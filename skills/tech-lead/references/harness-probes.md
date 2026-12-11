# Harness probes and role capabilities

Run these before dispatching a role, and again immediately before re-dispatching after a blocker.
Every probe is one shot, cheapest model call available, and prints the exact refusal text when it
fails — never a substitute model the owner did not name.

## One-shot availability probe

| Harness | Probe |
|---|---|
| `claude` | `claude -p "diga ok" --model <id> --effort <level>` |
| `codex` | `codex exec --dangerously-bypass-approvals-and-sandbox --skip-git-repo-check -m <model> -c model_reasoning_effort="medium" "diga ok" < /dev/null` |
| `agy` | `agy --model <id> --effort <level> --output-format json --print="Responda apenas: ok"` |
| `opencode` | `opencode run --auto -m "opencode-go/<model>" "diga ok"` (add `--format json` for a parseable envelope) |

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
| `opencode ds 4.1 max` | `opencode run --auto -m "opencode-go/deepseek-v4.1-flash#max"` |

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

**Where `agy` can be probed from depends on the host — try plain ssh before routing through Herdr.** On Linux
(verified on the rpi5) `agy models` and `agy --print` authenticate over a plain ssh call. On macOS the grant lives
in the login keychain, which *can* refuse non-interactive access, but `ssh mac 'agy --model … --print="…"'` has also
answered `status: SUCCESS` on the same build: probe that way first, and fall back to the GUI session via Herdr
(`hc exec "agy models"`) only when ssh itself refuses or prints an auth/keychain error. A refusal there is a
transport problem, not an expired login — and do not present the Herdr workaround as required after ssh worked.

## Full tech-lead invocation, brief on disk

```sh
agy --model gemini-4-neon --effort low --dangerously-skip-permissions \
    --add-dir "$REPO" --output-format json --log-file "$TMPDIR/techlead.log" \
    --print="$(<"$TMPDIR/techlead-brief.md")" > "$TMPDIR/techlead.json" 2>"$TMPDIR/techlead.err"
```

Without `--dangerously-skip-permissions` the run stops on the first tool approval and looks like a stall.
Keep the brief and artifacts in the runtime's designated scratch directory (`$TMPDIR` in Hermes), not a
hard-coded `/tmp`. Pass the brief as one quoted prompt argument in the selected harness's syntax: for `agy`,
glue `--print="…"` to the prompt to avoid flag-swallowing; for Claude Code, use `claude -p "$brief" ...`.
Run it with `background=true` plus a log file, then confirm the process exists before telling the owner it
was dispatched.

## Dispatching on a remote host

When the owner names the machine ("corrija no mac", "no WSL"), the harness, the brief and the tree all live
there; only the ssh call runs from here.

```sh
# 1. the tree that will receive the fix — not the one you triaged
ssh mac 'bash -s' <<'EOF'
cd ~/workspaces/<repo> && git status -sb && git log --oneline -1
EOF

# 2. brief + runner written on the host, in one quoted heredoc
ssh mac 'bash -s' <<'EOF'
RUN=~/workspaces/.techlead/<job>; mkdir -p "$RUN"
cat > "$RUN/brief.md" <<'BRIEF'
…brief…
BRIEF
cat > "$RUN/run.sh" <<'RUNSH'
#!/bin/bash
set -u
RUN=~/workspaces/.techlead/<job>
cd ~/workspaces/<repo> || exit 1
exec agy --model <id> --effort <level> --dangerously-skip-permissions \
  --add-dir "$PWD" --output-format json --log-file "$RUN/techlead.log" \
  --print="$(cat "$RUN/brief.md")" > "$RUN/techlead.json" 2>"$RUN/techlead.err"
RUNSH
chmod +x "$RUN/run.sh"
EOF

# 3. keep ssh inside the background job so its exit is the completion signal
ssh mac 'bash ~/workspaces/.techlead/<job>/run.sh; echo EXIT=$?'
```

- **Never inline a multi-kilobyte brief as an ssh argument.** Nested quotes collapse through the local shell, the
  harness prints its usage, and the usage dump reads like a bad flag — check the first lines of the log, not the tail.
- **Re-declare `RUN` inside `run.sh`.** The heredoc that wrote the script does not export it; a `set -u` script dies
  before the harness starts and the run looks like it never launched.
- **macOS ships no `timeout`.** `timeout 120 agy …` exits `command not found`; use the harness's own
  `--print-timeout`, or `gtimeout` when coreutils is installed.
- **Probe the worker on that host too** (`opencode run --auto -m "…" "diga ok"`): provider auth is per host, and a
  model that answers on one machine can refuse on another.
- **Build the brief's verified state from that host's HEAD, branch and dirty list**, and write them into the brief;
  an older dev checkout elsewhere has different line numbers and a different scope.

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

- **Tech lead** — needs shell, file writes and the ability to invoke the other two harnesses. Probe
  with a real command: `agy … --add-dir <repo> --print="Rode no shell: git -C <repo> log --oneline -1 ."`.
- **Supervisor** — needs to read the tree and run the reproduction. Probe with a read command, and
  keep it read-only in the brief ("writes only `findings.md`").
- **Worker** — needs writes confined to one worktree. State the worktree path in the brief; a worker
  without one edits the wrong tree.

## `agy` invocation pitfalls

The prompt must be glued to the flag (`--print="…"`); passing it as a separate argument swallows the
next flag. `--json-schema` requires `--output-format json`, and `--add-dir` is what gives the model
sight of the repository. The stdout envelope carries `status`, `response`, `duration_seconds`,
`num_turns` and `usage` — read `duration_seconds` and the tail of `response` to detect a run that
stopped mid-delegation instead of trusting `status: SUCCESS`.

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
