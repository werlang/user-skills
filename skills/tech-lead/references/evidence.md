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
