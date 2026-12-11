---
name: herdr
description: "Control Herdr, a terminal multiplexer for coding agents. Use only when the user explicitly mentions Herdr or asks to use Herdr to inspect or control panes, tabs, workspaces, commands, or another agent. Do not use merely because a task could benefit from a background terminal, delegation, or parallel work. Use the desktop app CLI for desktop spaces and tabs. The TUI client requires HERDR_ENV=1."
---

# Herdr

Herdr organizes terminals into workspaces, tabs, and panes, recognizes coding agents running inside panes, and exposes the current session through the `herdr` CLI.

## Choose the interface

Use `herdr-app` for the desktop window. A separate desktop session usually means a new **space** with its own first tab and terminal. Use a **tab** to add a role to an existing space. The desktop commands work from an external shell that can reach the app socket. Use `hc` for terminals created in that window.

Read `herdr-app --skill` and `herdr-app commands`, then inspect the running window with `herdr-app ls`. Read `hc --skill` before driving the resulting terminals. If the window is closed and the user asked to open a session, open it with `open -a Herdr` on macOS and check `ls` again. If the socket reports `Operation not permitted`, check sandbox access before diagnosing an offline window.

```sh
herdr-app do space.new '{"name":"Git Graph PR","folder":"/absolute/worktree","tab":"Integration","focus":false}'
herdr-app do tab.new '{"space":"<space ID from ls>","name":"Supervisor","folder":"/absolute/worktree","focus":false}'
```

For an interactive agent in a named tab, include an `argv` array with the verified executable, model and effort arguments. Include `task` at launch when the harness accepts an initial prompt. For a plain launch, verify readiness first and use `hc send <terminal> <text>`. If `hc get` exposes `first_message.sent`, check it. Inspect the screen and any readiness blocker before retrying a failed delivery. Record the returned space, tab and terminal IDs. Verify placement with `herdr-app ls`, then confirm the agent received the brief and started by checking `hc get` and `hc read`. Use `hc wait` for completion. Reconcile the returned terminal ID before retrying a launch or submission.

## Herdr TUI

Before using the `herdr` TUI client to control its existing session, verify that this agent is running inside a Herdr-managed pane:

```bash
test "${HERDR_ENV:-}" = 1
```

If the check fails, the TUI path is unavailable. Use the desktop procedure above when the task targets the desktop app.

The check gates the **client only.** The core CLI `hc` (`herdr-core`) has no `HERDR_ENV` requirement and works
from a chat, cron, or plain-shell session: `hc ls` inventories the session's terminals, and
`hc run --bg --name <label> --cwd <dir> bash <launcher>` starts a labelled background terminal and returns its
address and state. That is the supported way for an orchestrator outside a pane to launch a round (see
`dispatch`). It is not a way to drive the user's focused pane — leave that to the client, and per the safety
rules target only terminals you created.

When the check passes, the `herdr` binary in `PATH` talks to the current session. Use it to inspect neighboring work, create terminal layout, start agents and commands, read output, and wait for state changes.

## Learn the current CLI

The installed binary is the authority for command syntax. Start with:

```bash
herdr --help
```

Then print the relevant command group by running the group without a subcommand:

```bash
herdr agent
herdr pane
herdr workspace
herdr tab
herdr worktree
herdr terminal
herdr notification
herdr integration
herdr session
herdr machine
```

Do not run bare `herdr` for discovery; it launches or attaches the TUI. Do not probe a mutating nested command by omitting arguments. Commands such as `herdr workspace create` are valid with defaults and will execute.

Most control commands return JSON. Read identifiers and state from those responses instead of predicting them.

## Understand layout, panes, and agents

Choose the primitive that matches the job:

- Workspace, tab, and pane topology organize terminal locations.
- Pane commands control raw terminals, shells, tests, servers, input, and output.
- Agent commands control the recognized coding agent currently occupying a pane.

A pane exists whether or not it contains an agent. `agent start` requires an existing available shell pane and never creates, splits, or moves layout. Use pane commands for ordinary processes. Use agent commands when Herdr must validate agent identity or interpret `idle`, `working`, `blocked`, `done`, and `unknown` lifecycle states.

Agent commands accept either a unique live agent name or the pane ID currently hosting that agent. They do not accept terminal IDs or bare agent-kind labels. Names must match `[a-z][a-z0-9_-]{0,31}` and be unique among live agents. A name follows the current pane occupant and is cleared when that agent exits, is released, or is replaced. Suspending an agent with Ctrl+Z and running a non-agent command preserves its identity while the exact process remains alive. This does not preserve the original identity across another recognized agent taking over. A retained identity does not mean the agent is in the foreground; inspect the pane before sending input.

`idle` and `done` normally indicate the agent is ready for input; neither guarantees that an unfamiliar approval dialog was recognized or that a retained agent is in the foreground. The CLI/API uses the server's seen state to distinguish them; explicit focus commands mark the target seen, while reads do not. Each TUI client tracks viewed completions independently, so its Done badge can differ from the CLI or another client's badge. Antigravity and Grok can be idle while background tasks or subagents keep running, so a settled-state wait is not proof those jobs have finished. `blocked` means Herdr recognized an approval or question UI. `unknown` means an agent is present but Herdr cannot classify it confidently; it does not prove completion.

## Use IDs and caller context

Public IDs are opaque stable handles:

- workspace: `w1`
- tab: `w1:t1`
- pane: `w1:p1`

Closed tab and pane IDs are not reused. A pane moved into another workspace receives a new workspace-qualified pane ID. After `pane move`, continue with `.result.move_result.pane.pane_id` or the live agent name. The old value is reported as `.result.move_result.previous_pane_id`; only the moved process's inherited caller context keeps resolving that old ID, so do not use it as a general agent target.

Herdr injects the caller's context into each managed pane:

```bash
printf '%s\n' "$HERDR_WORKSPACE_ID" "$HERDR_TAB_ID" "$HERDR_PANE_ID"
```

Prefer `--current` when a pane command should target the calling pane. An omitted `pane split` target uses the calling pane when `HERDR_PANE_ID` is available, otherwise the focused pane. Other commands may use the UI-focused pane, which can belong to the user or another client.

Discover live state with:

```bash
herdr workspace list
herdr tab list --workspace "$HERDR_WORKSPACE_ID"
herdr pane current --current
herdr pane list --workspace "$HERDR_WORKSPACE_ID"
herdr agent list
```

Creation responses expose the IDs to use next. `workspace create` returns `.result.workspace`, `.result.tab`, and `.result.root_pane`. `tab create` returns `.result.tab` and `.result.root_pane`. `pane split` returns the new pane as `.result.pane`.

IDs and live agent names are scoped to one server. Two saved SSH machines can both have `w1:p1` or an agent named `reviewer`. Selecting a machine in the TUI does not retarget commands running in your pane: without `--machine`, they still use the inherited session and socket context.

To control a saved SSH machine, use the same global prefix for discovery and every later command:

```bash
herdr --machine <label-or-id> agent list
herdr --machine <label-or-id> pane list
herdr --machine <label-or-id> agent prompt <remote-agent-name> "Reply with your current status." --wait --timeout 120000
```

The selector must be an enabled saved profile ID or a unique, case-sensitive label, not an arbitrary SSH hostname. Commands use that profile's remote session without an open TUI. Do not combine `--machine` with `--session` or `--remote`. Discover IDs on that machine; inherited local IDs and `--current` do not identify remote panes.

Both installations must support machine API forwarding, and the remote server must already be running and API-compatible. Forwarding never installs, starts, or restarts a server and never falls back to Local. Local configuration, session management, installation commands, and interactive attachment are not forwarded. Remote worktree paths must be absolute, `~`, or start with `~/`; plugin link paths must be absolute. A connection failure does not prove a mutation was not applied: inspect remote state before retrying.

`herdr machine list` lists saved connection profiles, not a cross-machine pane inventory; add `--json` for scripts. Only add, remove, enable, or disable profiles when the user asks. Removing a profile disconnects the client but does not stop remote sessions. Interactive `machine add` discovers running remote sessions and may ask the user to pick one; non-interactive setup uses the remote default session unless `--remote-session` is explicitly supplied. Use `herdr machine status [<label-or-id>] --json` to diagnose a failing machine. `herdr machine reconnect` needs the user to complete SSH authentication in their terminal; do not run it for them. Setup asks before stopping an incompatible server and defaults to No; do not approve replacement without the user's consent. Experimental handoff is not part of `machine add`.

## Start and coordinate an agent

Default to a sibling pane in the current tab and the current working directory. Do not create a workspace, tab, worktree, or different cwd unless the user explicitly requests that topology or location.

Honor a direction requested by the user. Otherwise inspect the caller pane:

```bash
herdr pane layout --pane "$HERDR_PANE_ID"
```

Split a wide pane to the right and a narrow or tall pane down. Avoid repeated same-direction splits that create unusably narrow columns or short rows. Keep the user's focus in the calling pane and explicitly preserve the caller's working directory:

```bash
herdr pane split --current --direction right --cwd "$PWD" --no-focus
```

Replace `right` with `down` when appropriate. Read the new pane ID from `.result.pane.pane_id`.

An available shell pane must be at its interactive prompt, with the shell itself in the foreground and no foreground command, editor, or agent running. Start a supported agent in that pane with a useful unique name:

```bash
herdr agent start reviewer --kind codex --pane <returned-pane-id>
```

Use the kind requested by the user. Run `herdr agent` to inspect the installed kind list and options. Pass native agent arguments only after `--`:

```bash
herdr agent start reviewer --kind codex --pane <returned-pane-id> -- <agent-args...>
```

A successful `agent start` returns only after Herdr detects the expected agent in the same pane and considers it ready for interactive input. If the agent is blocked during startup, the command returns `agent_not_ready` immediately but keeps the name available for `agent read` and `agent send-keys`. Wait until the agent becomes idle before prompting it. Startup defaults to a 30-second timeout.

Submit work through the agent surface:

```bash
herdr agent prompt reviewer "Review the current diff and report only actionable findings." --wait --timeout 120000
```

`agent prompt` honors the pane's live bracketed-paste mode and sends text followed by encoded Enter as one ordered submission. It reports successful submission only after both have been written; that alone does not prove the agent started a turn. For Codex on Windows, Herdr sends a paste boundary before Enter so submission does not depend on prompt size. It rejects an agent already waiting at an approval or question dialog with `agent_blocked` before sending any input. Inspect the blocked UI and ask the user before answering it. For normal agent work, `--wait` is enough: it waits for the first settled `idle`, `done`, or `blocked` state. Do not repeat those defaults with `--until`.

With `--wait`, a prompt sent from a non-working state must produce observed `working` or `blocked` activity. After submission, Herdr waits up to five seconds for that activity; unrelated `idle`, `done`, or session changes do not satisfy this gate. It returns `agent_prompt_stalled` if no activity is observed, or `timeout` if the caller's timeout expires first. The caller timeout includes submission time. Without a timeout, the settled-state wait is indefinite after activity is observed. This wait tracks lifecycle state, not an individual turn; if the agent is already working, completion of the active turn may satisfy it.

Use `--until` only for a state-specific workflow, such as waiting for an already-running agent to request input:

```bash
herdr agent wait reviewer --until blocked --timeout 120000
```

Without `--until`, standalone `agent wait` uses the same settled-state defaults as `agent prompt --wait`.

Use logical keys for interactive agent UI controls:

```bash
herdr agent send-keys reviewer esc
herdr agent send-keys reviewer ctrl+c
```

Herdr validates all keys before writing any bytes. Read the result through the resolved agent:

```bash
herdr agent get reviewer
herdr agent read reviewer --source recent-unwrapped --lines 120
```

If a wait fails or returns `blocked`, inspect `agent get` and `agent read` before deciding what input to send. A timeout or stalled response does not prove the prompt was never delivered; do not blindly submit it again. Use the pane surface only when raw terminal control is intentional.

## Run an ordinary command in another pane

Create a sibling pane with the same geometry rule, preserve the caller's working directory, and keep user focus unchanged:

```bash
herdr pane split --current --direction right --cwd "$PWD" --no-focus
```

Read the new pane ID from `.result.pane.pane_id`, then run and inspect the command:

```bash
herdr pane run <returned-pane-id> "just test"
herdr pane wait-output <returned-pane-id> --match "test result" --timeout 120000
herdr pane read <returned-pane-id> --source recent-unwrapped --lines 120
```

`pane run` queues command text and Enter together; success acknowledges admission, not command execution. On macOS, `pane run` and `agent start` reject a command that exceeds the terminal's current canonical line-input limit before queuing it. Wait for the interactive shell prompt before retrying. The check covers this submission, not an earlier incomplete line or a later terminal-mode change. `pane wait-output` searches the selected snapshot immediately, so output that already exists can match. Use `--match <text>` for a literal substring or `--regex <pattern>` for a Rust regular expression. Omitting `--timeout` allows an indefinite wait.

Use the read source that matches the task:

- `visible`: the currently rendered viewport.
- `recent`: recent rendered output, including soft wraps.
- `recent-unwrapped`: recent output with soft wraps joined; prefer it for logs and transcripts.
- `detection`: the plain-text bottom-buffer snapshot used for agent detection.

Use `--format ansi` when colors and terminal styling are evidence. Otherwise use text.

`--lines` asks Herdr for more rows from the pane's available screen and host scrollback. Alternate-screen rows do not enter ordinary host scrollback. For supported idle agents, Herdr can collect application-owned history and restore the viewport afterward, but not every application or response can be recovered this way.

If a larger recent read still does not reveal the completed response, ask the agent to write it as Markdown in a temporary directory and reply only with the file path, then read that file on the same machine. Use this only as a fallback; do not request file output in the initial prompt.

## Install, update, and the core

Identify the component before installing or updating:

- `herdr-app` — the desktop app, which exposes its window layout through the desktop CLI.
- `herdr` — the TUI client for terminal workspaces, tabs and panes. The `HERDR_ENV=1` gate applies to it.
- `herdr-core` — the detached server that actually owns the terminals. Separate binary, reached through the `hc` alias (`hc --version` prints `hc <x.y.z>`). It runs as `herdr-core serve` with a per-session socket in `/run/user/<uid>/herdr-core/` and state in `~/.local/state/herdr-core/<session>/terminals.json`, and it outlives any client. Another machine attaches to a core by running `herdr-core connect` over ssh.

Command surface, update semantics and state layout: `references/core-cli.md`.

Before installing, updating or reinstalling anything called "herdr" on a host, inventory first and identify the component the user named:

```bash
command -v herdr-app herdr hc herdr-core; hc --version; ps -eo pid,cmd | grep '[h]erdr'
```

Installing or updating a core does not upgrade a running client and vice versa; a client/server version split is normal and is not a fault to repair. Do read-only discovery before any state change, so a course correction costs nothing.

A dangling `/usr/local/bin/herdr` symlink pointing at a missing `~/.local/bin/herdr` means only the core is present. The tell is `herdr --version` failing with `No such file or directory` rather than `command not found`: the link exists, its target does not. Do not report that as a broken core install.

### Installing a core for a remote client

A host that a *client* drives — a phone app, another machine, an editor plugin — is one install plus two proofs. Commands and per-flag detail: `references/core-cli.md`.

- Install with the official installer, never a copied binary: `curl -fsSL https://releases.herdr.dev/core/install.sh | sh` checks the release manifest and the tarball's sha256, writes `~/.local/bin/herdr-core` and the `hc` link, and deliberately does not start a core on a fresh install.
- **`PATH` is the usual failure, and it looks like a missing core.** A client connecting over SSH runs `hc connect` through an exec channel: no login shell, so `~/.profile` never runs, `~/.local/bin` is absent, and the client reports "core not found" or just an unreachable machine. Link the launcher where every shell looks (`sudo ln -sf "$HOME/.local/bin/hc" /usr/local/bin/hc`) and prove it on a fresh connection with `ssh host 'command -v hc'` — not in the shell where you just installed it.
- Prove the protocol, not the version string: `printf '{"jsonrpc":"2.0","id":1,"method":"hello"}\n' | hc connect` must answer with the `generation` the client requires (an exact value, `1` today) and the `methods` it calls. That gate is usually the generation number alone — a newer `hc` that keeps `generation 1` is compatible even though the version string moved.
- Then round-trip the methods that client actually calls on one channel, because `hello` can answer while a method is missing or stream-only: `terminal.run` (pass `no_parent`/`no_notify`) → `terminal.send` → `terminal.read` (its `text` must contain what you sent) → `terminal.rm`; plus `doc.get`/`doc.set` and `machine.exec` if the client uses them. `machine.exec` returns **base64** `stdout`/`stderr`; `doc.get` answers `version: 0` for a never-written document.
- A `terminal.run` name stays taken while that terminal lives: a probe left behind by an earlier attempt makes the next run fail with `kind: name_taken`, so `hc kill <name>` / `hc rm <name>` first and clean up everything you created before reporting. Compare response shapes (`terminal.interrupt` → `{"key": …, "outcome": …}`) against the client's recorded fixtures rather than assuming a minor version kept them.

## Usage and subscription limits

"How much of the agent's subscription is left, and when does it reset" is answered by the desktop app's status-bar gauge,
which is a mod with one helper per provider — not a core feature, and not portable as it ships (the Claude helper reads
the macOS login Keychain). When a phone app, a TUI or a script on another host needs the same numbers, read the installed
mod for the endpoints and response shapes, then reimplement the readers portably: token locations per platform, one
module per provider, a failed provider reported as data instead of taking the document down, and never a token refresh the
CLI itself owns. Sources, the trust rules and the verification recipe: `references/subscription-limits.md`; a working
reader is `scripts/agent-limits.py` (`python3 agent-limits.py --pretty`, one JSON document, exit 0 even when a provider
cannot answer).

## Safety and coordination rules

- Preserve focus with desktop `"focus":false` or TUI `--no-focus` unless the user asked to switch context.
- Use `--current`, an explicit pane ID, or a unique agent name. Do not rely on another client's focused pane.
- Parse IDs from JSON responses. Do not derive them from sidebar order or examples.
- Do not close workspaces, tabs, panes, or sessions you did not create unless the user explicitly asked. Ordinary CLI/API closes do not inherit the TUI's last-pane confirmation. `workspace close --group` closes the primary workspace and its linked worktree workspaces; never add it merely to bypass `workspace_group_close_required`.
- Use `--trust-repository` only after the user has verified the repository. It grants per-request Git trust; it is not a routine retry for a failed worktree command.
- Client and server versions can differ after an update. Check `herdr-app status` on desktop or `herdr status` in the TUI before relying on new server features. A missing method is not permission to stop or upgrade a server.
- Never run `herdr server stop` from an active session unless the user explicitly intends to stop the server and its pane processes.
- Never kill the main Herdr process. Use named test sessions for experiments that need an isolated server.
- CLI server errors are JSON on stderr with exit status 1. CLI syntax errors exit with status 2.
