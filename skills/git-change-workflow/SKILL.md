---
name: git-change-workflow
description: "Choose and apply a Git branching, worktree, and commit workflow for implementation, refactor, bug-fix, documentation, and configuration work. Use this skill whenever a task may need a branch, worktree, commits, commit messages, staging, merging, or delivery-policy decisions: keep simple fast work on the current branch with no Git mutations, put complex or large work on a new branch (or an isolated worktree when needed) with small, focused, atomic Conventional Commits that may span several files, plus guardrails against generated or oversized bulk, and follow the repository's CONTRIBUTING.md, offering to create one when it is missing."
---

# Git Change Workflow

## Read the repository's rules first

Before choosing a branch name, base branch, commit scope, or integration method,
look for the repository's own contract, in this order:

1. `CONTRIBUTING.md` (root, `.github/`, or `docs/`).
2. Commit or branch rules referenced from `AGENTS.md`, `CLAUDE.md`, or the README.
3. Enforced config such as `commitlint.config.*` or a `commit-msg` hook.

Repository rules override every default in this skill. When rules conflict with
the user's explicit instructions for the current task, follow the user.

If the repository has no contributing guide and the task is planned-track work,
offer once to add one. On a yes, build it from
[`references/contributing-template.md`](references/contributing-template.md),
filled from the repository's real branches, history, and CI, and commit it on
its own as `docs: add contributing guide`. On a no, use this skill's defaults
and do not ask again in the same session.

## Choose the delivery tier

Classify the request before editing. Prefer the fast track only when the scope is clearly small and localized.

| Tier | Typical scope | Git policy |
| --- | --- | --- |
| Fast track | Typo, one-file copy or comment edit, one isolated constant/style change, or a similarly local fix | Stay on the current branch. Do not create a branch, stage files, commit, stash, reset, rebase, or push. |
| Planned track | New features, multi-file fixes, refactors, API/schema changes, broad documentation or configuration changes, cross-cutting tests, or ambiguous/risky work | Create a dedicated branch (or worktree) before editing and commit verified work atomically. |

If the scope is uncertain, treat it as planned work. The extra branch is cheaper than mixing a broad change into the user’s current branch.

## Fast-track workflow

1. Work directly on the current branch.
2. Make the smallest change that satisfies the request.
3. Run the narrowest useful validation when one exists.
4. Leave the result unstaged and uncommitted for the user to inspect and commit.

Avoid Git commands on this path. Use a read-only status check only when needed to avoid overwriting unrelated user changes.

## Planned-track workflow

1. Before editing, inspect the repository with read-only commands such as `git status --short`, `git branch --show-current`, and `git log -1 --oneline`.
   Edit with targeted replacements, never by rewriting a whole file from a read: the file reader returns numbered lines and redacts credential-shaped strings, so writing that content back injects `***` into the source and the build dies at parse time in suites that look unrelated. Use one unique old/new pair per change and re-read only the region you are about to touch.
2. Preserve pre-existing user changes. Never use `git reset --hard`, `git clean`, broad stashing, or history rewriting to make the worktree convenient. If existing changes overlap the request or make branch ownership unclear, stop and ask before proceeding. When dropping a temporary edit (a debug patch, a probe) restore that path alone — `git restore -- <path>` or `git checkout -- <path>`. `git checkout -- .` writes the whole index back over the tree and silently destroys every other uncommitted change in it, including your own in-flight work.
3. Create a new local branch before implementation, from the base branch the repository names (often an integration branch such as `dev`), otherwise from the current `HEAD`:
   - Name it `<type>/<short-slug>` using the commit types in [`references/commit-messages.md`](references/commit-messages.md): `feat/contest-export`, `fix/login-redirect`, `docs/setup-guide`.
   - Use lowercase, hyphen-separated slugs of a few words.
   Reuse an already active dedicated branch only when it clearly belongs to the same task. Do not silently switch to a branch belonging to another task. If the repository has no usable `HEAD` or branch creation fails, report the blocker before editing.
4. Work in independently verifiable slices. Keep each slice cohesive and avoid mixing unrelated cleanup into it.
5. Validate each completed slice before committing it.

Do not commit planned work directly to the default branch or a shared integration branch unless the user asks for it. Do not push unless the user separately requests it.

When an orchestrator is coordinating worker agents, keep commit authority with the orchestrator. Planners, coders, reviewers, and testers may inspect or modify their assigned work, but must not run `git commit`, `git push`, or history-rewriting commands.

## Worktrees

Use a separate worktree instead of a branch in the current checkout only when isolation is needed:

- the current checkout has unrelated uncommitted work that must stay untouched;
- several tasks or agents work on the same repository at the same time; or
- the user asks for one.

When creating one:

1. Prefer the harness's worktree tooling when available; otherwise run `git worktree add -b <type>/<slug> ../<repo>-<slug> <base>`.
2. Create it as a sibling of the main checkout, never inside it, so tooling and `git status` do not pick it up.
3. Remember that ignored files are not copied: reinstall dependencies, copy local `.env` files only with the user's consent, and confirm services or ports do not clash with the main checkout.
4. Record the path, branch, and base commit in the handoff.

Never delete a worktree or its branch that holds uncommitted or unmerged work. Remove one (`git worktree remove <path>`, then `git worktree prune`) only after its branch is merged or the user authorizes it.

Branch pointers and worktrees interact in two ways that read as bugs but are not: `git branch -f <branch>` refuses while that branch is checked out in a worktree, so move it from the worktree's own commit run or detach first; and after moving a pointer, verify with `git log -1 <branch>` — a bare `git log -1` shows the current checkout's HEAD and makes a correct move look like an accidental reset.

## Atomic commit workflow

Create as many commits as the work requires. **Atomic means one intent, not one file.** A commit should represent one logical, independently understandable unit: one feature slice, bug fix, refactor, test change that belongs to that unit, or documentation/configuration update. That unit may span several files — a model, a route, a UI component, and their tests are one commit when they implement one incremental change. Do not split a coherent change into per-file commits just because the files are separate, and do not bundle two unrelated changes just because they share a file. When one file carries two intents, stage its hunks separately: `git add -p -- <path>` with a terminal available, or write a patch and run `git apply --cached` without one.

### Commit content guardrails

These guardrails override a bare request to commit everything. On conflict, stop and ask, naming the path and reason, before unstaging or excluding anything.

1. **Measure.** Before staging, check `git status --short` and `git ls-files --others --exclude-standard` for untracked bulk. After staging, the index is authoritative: use `git diff --cached --shortstat` for the total and `git diff --cached --numstat | awk -F '\t' 'NF>=3 && $1!="-" {print $1+$2 "\t" $3}' | sort -nr | head` for the largest files. Changed lines are additions plus deletions; a `Bin` entry or `-` in `numstat` is also a stop signal.
2. **Justify size.** More than 500 changed lines in one file or 1,000 in one commit is a stop signal, not a ban: review it and state the reason in the commit body or handoff. Exclude it when the volume is generated noise rather than the intended change.
3. **Default-deny untracked generated or vendored bulk:** build output (`dist/`, `build/`, `target/`, `.next/`, `out/`), dependency trees (`node_modules/`, `vendor/`, `Pods/`), minified bundles and maps, coverage, caches, logs, database dumps, data exports, and large binaries. Exceptions are artifacts the repository already tracks, its rules require, or that belong in Git LFS.
4. **Unstage before ignoring.** `.gitignore` does not remove a staged path: use `git restore --staged <path>` for a new file, or `git rm --cached <path>` for one tracked in `HEAD` and commit that removal. Add the ignore rule separately. Do not force a path through with `git add -f` or `git commit --no-verify` unless the repository rules require it; say why in the body.
5. **Stop on secrets.** Never commit credentials, keys, tokens, or environment files containing real values. Unstage, report without printing the value, and if one was ever committed, tell the user to rotate it and purge history with their involvement.
6. **Keep coupled artifacts together.** A schema and migration, a manifest and lockfile, or a generated client and its source are one intent: same commit, primary-purpose type, with the generator and expected volume in the body. Commit an artifact separately only when no source change produces it, using `build:` or `chore:`.
7. **Protect existing work.** For accidental volume — a formatter run, line-ending conversion, lockfile churn, or a copied environment file — confirm the path has no user edits before restoring or regenerating it, and revert only the hunks the agent created.

Before every commit:

1. Stage only the completed unit with explicit paths, for example `git add -- path/to/file-a path/to/file-b`. Never use `git add .` or `git add -A` when unrelated work may exist.
2. Inspect the staged file list, size, and diff: `git diff --cached --name-only`, `git diff --cached --stat`, `git diff --cached --numstat`, and `git diff --cached` as needed. Apply the content guardrails above before continuing.
3. Run `git diff --cached --check` and the targeted tests or validation for the unit.
4. Write the message following [`references/commit-messages.md`](references/commit-messages.md) (Conventional Commits), using the repository's scopes and rules where it defines them. If the staged changes need two types or two unrelated summaries, split the commit instead.
5. Confirm that only intended files are staged, that the slice has been reviewed, and that validation passes; then commit.

Include tests with the production change when they form one inseparable functional unit. Separate independent documentation, cleanup, or test-only work into its own commit.

If review or validation finds a defect after a commit:

- If the commit is unpushed and unreviewed, you may fold the fix into it (`git commit --amend` for the latest commit, or `git commit --fixup=<sha>` then `git rebase --autosquash` before pushing).
- If the commit has been pushed, reviewed, or is part of an orchestrated job, make a new focused `fix(...)` commit; never rewrite it.

## Solo-maintained repository: land without pull requests

A pull request exists to carry a review across people. When the user is the only developer and says so — "why PRs, you
can just commit and merge" — the object adds a queue and a second CI cycle per change and buys no check. Keep the gate,
drop the ceremony:

1. Commit the slice on a short branch (`feat/…`, `fix/…`, `chore/…`) exactly as in the planned track.
2. Push the branch and make CI run on it. Check the workflow trigger first: with `on: push: branches: [main]` a branch push
   runs nothing, so there is no way to verify before landing — extend the trigger to the branch prefixes. Saying "CI is the
gate" while the gate only fires after the merge is the mistake this step exists to prevent.
3. Wait for the branch run, then land with `git checkout main && git pull --ff-only && git merge --ff-only <branch> && git
   push` and delete the branch (`git push origin --delete <branch>`, `git branch -d <branch>`). Fast-forward only, so
   history stays linear and no merge commit obscures which change did what.
4. Prove the landing before anything reads it — a tag, a release, a deploy: `git log --oneline -1` on the merged default
   branch and the version file in that tree. A `git merge` whose output you did not read, or a `gh pr merge` that exits 0
   while printing an administrator-privileges notice, both leave the default branch untouched.
5. Keep the pull request for changes that want an opinion CI cannot give: security-sensitive code, crypto, signing,
   permissions, anything a reviewer bot or a human would inspect line by line.

If the user prefers pushing straight to the default branch, do it — that is their call — but say the trade-off in one line:
the checks then run after the merge, and a red one means fixing forward on top of what is already published. Prefer
branch + fast-forward whenever the user has not asked for direct pushes, because it keeps verification before landing at
no extra cost.

## Integration

Merge only when the user asks. Unless the repository says otherwise:

- Merge a finished branch into its base with `git merge --no-ff <branch>` so the atomic commits stay intact and grouped. Do not squash them away. **In a solo-maintained repository the landing rule above wins:** `git merge --ff-only` plus branch deletion, so there is no merge commit and no divergence between the two sections.
- Resolve conflicts by preserving both sides' intent, rerun validation, and report what was resolved.
- Delete the merged local branch only when the user agrees. `git branch -d` refuses when the branch tip is a merge commit that reached the base under a different sha, even with identical content: check `git diff --stat <base>...<branch>` — an empty diff means the trees match, so `-D` is safe, and say why in the report instead of leaving a stale branch behind.

## Bring a dirty checkout up to date (fetch, compare, judge)

Asked to "fetch and compare with what we have locally", the deliverable is a verdict plus a safe merge order, not an update. Measure in this order; every step is read-only until the user approves the merge.

1. **Fetch, then read both counts.** `git fetch origin --prune`, `git status -sb`, and `git rev-list --left-right --count origin/<default>...HEAD`. `behind N, ahead 0` does not mean "fast-forward is safe" — the working tree decides.
2. **Retire the ff assumption early.** `git merge --ff-only origin/<default>` aborts with "local changes would be overwritten" on every path that both sides changed, so compute that set before promising anything: intersect `git diff --name-only` (dirty) with `git diff --name-only HEAD origin/<default>` (upstream). Sort and `comm -12` them; the rest of the dirty files survive the update untouched and need no commit.
3. **Diff the worktree against `origin/<default>`, not against `HEAD`.** `git show origin/<default>:<path> > /tmp/u && diff -u /tmp/u <path>`. Against `HEAD` the diff shows your own edits and reads as conflict; against the remote tip it shows what would actually survive the update and which of your edits upstream already contains.
4. **Prove whether local-only content is worth preserving.** Per lesson: `git log -S '<distinctive phrase>' --oneline origin/<default> -- <dir>`. Empty output means the text exists in no remote ref — it is uncommitted work at data-loss risk and has to be committed before the update. Hits mean upstream already learned it and the local hunk is a discard candidate. Do this per claim, not by eyeballing the diff: a rewrite that restructures a file hides duplicated lessons.
5. **Rehearse the merge in a throwaway copy.** `cp -a <repo> /tmp/mtest && cd /tmp/mtest && git -c user.email=t@t -c user.name=t commit -aqm wip && git merge origin/<default>`, then read `git diff --name-only --diff-filter=U`. Copy, never stash, in a checkout someone else or a running system is reading — a stash invites a `pop` over a tree in use, and the copy also lets you count the conflicts before touching the real one.
6. **Resolve by taking the upstream structure and re-adding only the delta.** A file rewritten upstream (a restructured skill, a regenerated doc) has no shared context for a textual merge: take theirs, then port each local-only lesson into wherever it now belongs — the new `references/` file that covers that topic, not the top of a new section in the entrypoint.
7. **Check the update for dangling references.** A new file can point at material that does not exist here: `git grep -n '<referenced-name>' origin/<default> -- <dir>` against `git ls-tree -r --name-only origin/<default>`. Report a skill that instructs a tool or companion skill the host does not have.
8. **Report before merging when the update deletes or renames something the running system loads.** When the checkout IS the live source — a skills directory the agent runtime reads, a config dir under production — the merge changes behaviour the moment it lands. Say what disappears (a skill that other skills, the index, or memory still name) and what has to be updated with it, then wait for the go-ahead.

Pitfalls that cost time here: `git merge … | head` makes `$?` the pager's status, so read the message instead of the exit code when a piped merge claims success; `git diff --stat HEAD origin/<default>` sizes the remote change while `git diff --stat` sizes yours, and quoting the wrong one misreports the review; and a conflict-free merge of a file both sides touched still needs step 6 — "auto-merged" says nothing about whether the local lesson survived.

## Branch cleanup: collapse the repository to the default branch

A request to "clean the git" / "leave only `main`" means refs — every local and
remote branch of that repository in every checkout — not history: tags stay,
commits stay, nothing is squashed. Do it as a measured, reversible operation, never
as an ad-hoc loop of deletes. Full command sequence:
[`references/branch-cleanup.md`](references/branch-cleanup.md).

The rules that decide whether a delete is safe, and the ones that cost work when skipped:

1. **Snapshot every ref first.** `git for-each-ref --format='%(objectname) %(refname)' refs/heads refs/remotes`
   into a dated file, in a durable directory — not the harness scratch dir, which is
   pruned. Without the SHAs a wrongly deleted unmerged branch is unrecoverable once
   the remote copy is gone.
2. **List open pull requests before deleting remote heads.** Deleting a branch that
   is a PR head closes that PR silently on the server. Report which PRs die with the
   cleanup (dependency-bot PRs are regenerable; anyone else's are not).
3. **Classify before deleting.** `git branch -r --merged origin/<default>` is safe.
   For anything in `--no-merged`, measure containment per tip with
   `git rev-list --left-right --count <tip>...origin/<default>`: `0<TAB>N` means the
   branch adds nothing and deleting loses nothing; `N<TAB>0` means real unmerged
   work — say so and do not delete it without the user's word. Release commits whose
   content already shipped are usually preserved by their tags.
4. **Every checkout is cleaned separately.** `git fetch --prune` only drops stale
   remote-tracking refs; local branches in each clone survive it and reappear on the
   next push. Enumerate checkouts (`git rev-parse --git-common-dir` per directory),
   then in each one: checkout the default branch, `git merge --ff-only origin/<default>`,
   delete the rest.
5. **Worktrees share one branch namespace.** A worktree of the same repository cannot
   check out a branch already checked out in the main checkout — `git checkout main`
   there exits 128 with "already used by worktree". Leave a clean detached worktree at
   the default branch tip; only separate clones need the checkout step.
6. **Do not batch destructive git steps behind `set -e` with output suppressed.** The
   batch aborts at the first refusal with no output and no indication of which step
   died. Run each step with its output visible, or per-step `echo rc=$?`.
7. **Leave unreachable extra remotes alone.** A second remote whose host is offline
   keeps its branches on that host; report it as untouched rather than deleting the
   remote config or claiming the repository has one branch everywhere.
8. **Verify by reading the server, not by trusting the delete output.**
   `git ls-remote --heads origin` must list only the default branch, the tag count must
   be unchanged, and every checkout's `git rev-parse --short HEAD` must equal the
   default tip. Report the measured before/after numbers (branches deleted, PRs closed,
   tags kept), not adjectives.

## Handoff

Report the delivery tier, branch name (and worktree path, if any), commit hashes and subjects for planned work, validation performed, and any intentionally uncommitted paths. For fast-track work, state that no branch or commit was created. Keep the user’s unrelated changes separate from the task’s commits.
