# Branch cleanup: collapse a repository to the default branch

Goal state: `git ls-remote --heads origin` lists only the default branch; every
checkout of the repository sits on it at the same commit; tags untouched.

Run the steps in order. Read every output; never suppress it.

## 0. Find every checkout

```bash
for d in <checkout dirs>; do
  printf '%s common=%s branch=%s\n' "$d" \
    "$(git -C $d rev-parse --git-common-dir)" \
    "$(git -C $d branch --show-current)"
done
git -C <primary> worktree list
```

Same `--git-common-dir` for two directories = worktrees of one repository (they share
branches; a branch checked out in one cannot be checked out in another). Different
paths = separate clones, each with its own local branches.

## 1. Snapshot the refs

```bash
mkdir -p ~/git-backups
{ echo "# $(date -Is)";
  git for-each-ref --format='%(objectname) %(refname)' refs/heads refs/remotes; } \
  > ~/git-backups/<repo>-branches-$(date +%Y%m%d-%H%M).txt
```

Durable path on purpose: the harness scratch directory is pruned within a day, and
this file is the only way back to a deleted unmerged tip.

## 2. See what will die with the branches

```bash
gh pr list --state open --limit 50 --json number,title,headRefName,author
```

Each of those PRs closes when its head branch is deleted. Name them in the report.

## 3. Classify the remote branches

```bash
git fetch --prune origin
git branch -r --format='%(refname:short)' | grep -v HEAD          # inventory
# symbolic refs ('origin', 'wsl') appear in this listing — filter with ^origin/ when deleting
git branch -r --merged    origin/<default> --format='%(refname:short)' | grep -v HEAD
git branch -r --no-merged origin/<default> --format='%(refname:short)' | grep -v HEAD
```

For every tip in the `--no-merged` list:

```bash
git rev-list --left-right --count origin/<branch>...origin/<default>
```

`0<TAB>N` = contained, safe to delete. `N<TAB>0` = unmerged work; leave it and report.

## 4. Delete on the server in one batch

```bash
git branch -r --format='%(refname:short)' | grep '^origin/' | grep -v '^origin/<default>$' \
  | sed 's#^origin/##' > /tmp/to-delete.txt
xargs -a /tmp/to-delete.txt git push origin --delete
git ls-remote --heads origin        # must show the default branch only
```

## 5. Clean each clone, then fast-forward it

```bash
cd <clone>
git checkout <default>              # fails in a worktree: 'already used by worktree' — expected
for b in $(git branch --format='%(refname:short)' | grep -v "^<default>$"); do
  git branch -D "$b" || echo "FAIL $b"
done
git fetch --prune origin
git merge --ff-only origin/<default>   # repeat after the fetch: the first merge uses the old tip
git rev-parse --short HEAD
```

`git branch -D` after the containment check, because `-d` refuses tips whose original
SHA left the graph through a squash or a rebase even when the content is present.

## 6. Verify and report

```bash
git ls-remote --heads origin | sed 's#.*refs/heads/#origin/#'
git ls-remote --tags origin | wc -l        # annotated tags count twice (tag + ^{}) — compare, do not assume
git branch --format='%(refname:short)'
```

Report: branches deleted (local and remote, counted), PRs closed as a side effect,
tags kept, the SHA every checkout now sits on, and any remote left untouched because
its host was unreachable.
