# Evidence

## Gates

- **Gate before merge:** build, tests and the project's gate artifacts pass, once, on the tree being merged.
- Rewrite a gate artifact (goldens, snapshots, recordings) only with a per-file justification in the diff.
- Answer a finding with a fix or evidence, never by closing it or re-running until green.
- A declared number is an assertion: reconcile it against real output before quoting it.
- **"Not verified" is a required field.** Silence is not proof.
- **A worker killed at its timeout is not a result.** Exit 124 leaves a half-written change; a green suite on
  that tree proves nothing until the worker reports and the lead reviews the finished diff. Mark the tree
  uncommittable and list the dirty files.
- **A run that exits non-zero with an empty report did not run.** Read the run log: quota, auth and sandbox
  refusals print only there. Restate the state from `git`, not from the status file, and say "did not run".
- A gate that is red only sometimes is a flake; it gets its own task, and until then its result is
  "unverified", not "passed on the second try".

## What counts

- **A metric that cannot observe the artifact is not evidence.** A WebGL canvas read with `drawImage` returns
  an empty buffer; alpha-only coverage cannot tell two colours apart. Capture the region and hash RGB.
- **A round that touched a client is not accepted on its stub.** Boot the real service and drive the flow
  once at the milestone; payload mismatches and deployment-only config bugs show up only there.
- **A fake is evidence only against its recording** ([`kickoff.md`](kickoff.md#day-1-recordings)).
- **Each evidence class is produced where its tooling lives.** Say in the brief who produces which evidence,
  with identical acceptance wording, so the split is mechanical.
- **A deploy report is a claim; the served bytes are the proof.** Compare a content-hashed asset from the
  public origin with the file in the running container, plus `/health` and the deploy record's sha.
- **Proof by action** settles in one round what prose cannot: "type without clicking, then screenshot".

## Visual proof

Worth it, in this shape:

- Per round: one shot per screen the round changed, taken in an isolated window, with the `shot:` line
  (path, md5, one sentence). The lead opens it at full size only for visual criteria.
- Per milestone: a shot per definition-of-done line the milestone delivers.
- Once, at the end: the full re-shoot of every scenario on the release build (every theme the product
  ships), reviewed by the lead against each scenario's promise, followed by **at most one** visual fix round.
  Anything left goes to the debt list.
- Never re-shoot the full set per round; never block a merge on a shot of a screen the round did not touch.

## Publishing

Publishing has one door, and it is not the merge (a fast-forward runs no hook). Gate the deploy with a script
that requires the lead role, a clean tree and an approval bound to the exact sha; record what is live.
Scripts: [`delegation-harness.md`](delegation-harness.md).

## Delivery re-run

The assistant that delivers a finished report re-runs the cheap, deterministic gate on the delivered branch and
reports **both** sets of numbers; that branch is what gets merged, and a discrepancy between the lead's count and
yours is the finding, not a rounding difference.

- **A red test declared pre-existing is a claim to confirm, not a label to forward.** Read the assertion and
  `git show --stat` the commit that last changed the source it asserts on. A stale expectation invalidated by a
  later feature commit means the suite is not green, and it belongs in the delivery, not in a footnote.
- **A host the lead marked unverified and you can reach is an evidence gap you close.** Run the same gate there:
  the other-OS build is exactly where platform-specific failure lives (a credential store, a hardware id, a
  registry or permission API), and the first run there usually returns a different count. Isolate the platform
  call with a one-line probe, split the failures into environmental and real, and report which host produced
  which number — never quote a single-host pass as the product's state.
- **Check that the dependency install is native to that host before trusting its numbers.** A tree whose
  `node_modules` was copied from another OS carries the wrong prebuilt binaries (`@rollup/rollup-<os>-<arch>` and
  friends), so the runner dies with `MODULE_NOT_FOUND` before a single test and the first count you get is zero,
  not a regression. `npm ci` in that package is gate setup, not a workaround; record the post-install baseline so
  "+N tests" stays measurable.

## Proofs that are not proof

- **A fix that changes state and not the words has to be proven by the state.** When the complaint names a
  visible message and the diff leaves that message untouched, "it is now transient" is not evidence: show the
  screen state that used to produce it, the path that is now closed, and the path that still reaches it. If that
  surviving path still blames the user for something the system cannot know, the finding is open however the
  reviewer scored it.
- **A pushed branch is verified on the server, not in your `git log`.** After `git push`,
  `git ls-remote origin refs/heads/<branch>` must return the sha you pushed — and before re-merging because
  `origin` "moved", run `git merge-base --is-ancestor <your-sha> origin/main`: a parallel session routinely merges
  its own work on top minutes later, and the commit you think vanished is just under someone else's. A
  fast-forward preserves the shas the review was signed on; a rebase invalidates that sign-off, so prefer ff and
  re-review only what the rebase rewrote.
- **Compile and package coverage is not "it works".** Report "builds for 2023–2027" when that is what you
  measured, and reserve "works" for what actually ran in the host application. A target with no installed runtime
  anywhere in reach is build coverage, not test coverage — name that gap instead of letting a version range imply
  validation.
