# Merge queue (MH-957)

Sessions work in parallel; their pull requests are merged in order by `scripts/merge_queue.py`, which has CI run on up to
six of them at once. What it guarantees:
**every commit it puts on `main` is a commit on which the whole CI passed**, with the `main` it was tested on as its parent.

## Why not GitHub's merge queue

GitHub offers it only for repositories owned by an organization; this one belongs to a user account. On 2026-12-23 `main`
had no branch protection and no rulesets, so nothing but the sessions' own discipline tied a merge to a green, current CI
run. The queue therefore runs on the host where all delivery sessions run.

## One pull request

1. `land` records the PR and its head commit at the end of the queue and starts the worker if none runs.
2. The worker merges the PR into its **base** with the base's own `scripts/integrate.py --merge`. The base is `main`'s tip for
   the first PR, and the candidate of the PR ahead for the others (next section). Derived files are rebuilt. A PR from before
   MH-958 has its changes of `findings/findings.json` moved into the records (`documentation/findings-storage.md`). A conflict
   in a canonical file, a finding id both took or invalid JSON ends the attempt as `conflict`, with the files listed and
   nothing pushed. The only canonical file it combines is `docs/progress.md`, and only when both sides did nothing but add
   session lines, wherever these stand: `main`'s order stays, the PR's new lines go on top. A changed, removed or reordered line
   is a conflict.
3. The result becomes one commit on the base, the **candidate**. The worker runs no check
   on it: the preflight is CI's first step ("Where the preflight runs").
4. The candidate is pushed to the queue's own branch `merge-queue/<PR>`, where `ci.yml` runs on that commit. A newer
   candidate cancels the older run of the same PR, never another's. The PR's branch is not touched. A PR that already is one
   commit on its base is its own candidate: nothing is pushed or run again.
5. When the PR is first, and `check` (and any check a repository rule adds) succeeded on the candidate and no other check
   failed or is unfinished, the worker pushes the candidate to the PR's branch (`--force-with-lease` on the head it read),
   waits until GitHub shows it there, and pushes it to `main` **without force**. Git accepts that only while `main` is still
   the candidate's parent, so there is no moment between looking and merging. If `main` moved, back to 2, at most 5 times.
6. GitHub marks the PR as merged, because its head is on `main`; the runner's check (`MERGED`, base `main`, issue named)
   is unchanged. Both branches are deleted. (The push to the PR's branch starts one more CI run there; nothing waits for it.)

A PR cannot change the rules by which the queue decides: that code is `main`'s, and a worker goes over to the new version
when a merge changes it. A finding's status, the blind cross-check and the checks themselves are not touched: the queue reads
no finding and prints only file names and the output of failed checks.

## Several at once

With A, B and C queued, the candidates are `main`+A, `main`+A+B and `main`+A+B+C, each one commit on the one before. CI runs on
all of them at the same time (`PARALLEL`, 6; 4 until 2027-01-01, when 12 sessions waited for it with the host idle). When A's passes, A is merged, and B's candidate, already tested, is on `main`'s
tip: it is merged as soon as its own CI passed, with no new run. Only the building is done one by one.

| What happens | Then |
|---|---|
| A fails, conflicts with `main`, or is cancelled | A's attempt ends; B and C are built again without it. This costs them no attempt |
| B fails or conflicts behind A | A may be the cause, so B leaves the train and C is built on A. When A is merged, B's result counts, as it is then a result on `main`; when A is not merged, B is tried again |
| `main` moves from outside | all are built again; only the first one's count of 5 goes up |
| a PR waits for another (`--after`) | it may follow it in the same train |

Because candidates are on `merge-queue/<PR>`, a PR's own branch never holds unmerged work of another PR: a session that has to
fix something finds its branch as it pushed it.

## Where the preflight runs

Sessions run it before every push of their own, and CI runs it first on every candidate. Until MH-1463 the worker also ran it on
each candidate before pushing it, one candidate after the other on the runner host. Between 2026-12-24 09:10 and 15:11 UTC it
stopped none of 133 candidates, and took most of the 48 s between a candidate's commit and its push.

A candidate whose preflight fails in CI is handled like any failed check (the table above), and the message says how to repeat it
in the worktree. It costs a CI run, and the candidates behind it are built again. Conflicts, invalid JSON and a published
finding or lint id that is gone or changed are still found before the push, by `integrate.py --merge`; the ids can only be compared there and in
the session, because CI's shallow checkout has no `main` to compare with. (A PR that already is one commit on its
base is not merged by the worker, so only its session compared them; that was so before too.)

To go back when merges per hour fall (many candidates failing in CI's preflight step): revert the MH-1463 commit, which restores
`Worker.preflight` and its call before the push in `Worker.place`.

## Only on the runner host

`merge_queue.py` refuses every command on a machine without the agent runner's state of this project
(`~/.local/state/agent-runner/bih-law`, or below `$AGENT_STATE_ROOT`). The lock and the queue are files, so a queue on another
machine is a second one: each moves `main` under the other, which then builds and tests its PRs again. This happened on
2026-12-24 with #981 and #1029.

Changes made elsewhere are welcome as pull requests: open the PR there, then on the runner host, in the repository's checkout,
`python3 scripts/merge_queue.py land <PR>`. An older checkout elsewhere is refused too, because its worker goes over to `main`'s
script. When the runner moves to a new machine, its state folder for this project must exist there before the first `land`.

## What ends an attempt

| Result | When | Then |
|---|---|---|
| `merged` | the candidate is on `main` | |
| `conflict` | canonical files conflict, or the merged inputs are not valid | the session settles it in its worktree, pushes, lands again |
| `failed` | CI failed (its first step is the preflight); the branch changed after queueing; `main` moved 5 times; CI not done in 45 minutes; 5 tool errors; a PR it waits for was closed; a rule on `main` it would bypass | as printed |
| `cancelled` | `cancel`, or the PR was closed | |

Bounds: a PR is refused after 5 unsuccessful attempts, so no session loops on it. An attempt that ended only because
the branch changed after queueing, or was cancelled, is not counted. The session then finds the cause, fixes it
and starts a new round with `land <PR> --retry "<cause; what changed>"`, written to `worker.log`. It is refused while the branch
is still the commit that failed, unless the PR did not cause the failure (`main` kept moving, tool errors, CI not done in time).
After 3 rounds (15 attempts) the session hands back; only the owner's `--reset` goes on from there. A CI run that
GitHub cancelled or lost is rerun once. The next PR goes on after every result.

`land --after <PR>` waits for another PR, also one not queued yet; PRs behind it pass in the meantime. A circle is refused.

## Recovery

State: `~/.local/state/bih-law-merge-queue/` (`$BIH_MERGE_QUEUE_DIR`): `queue.sqlite`, `worker.log`, `repo/` (a clone only the
worker uses). The lock belongs to the worker's process, so the kernel frees it when that dies.

- **Session killed or timed out**: the worker goes on. The resumed session runs `land` again and gets the result.
- **Worker killed, host restarted**: the next `land`, or one still waiting, starts a worker within a minute. It takes the
  interrupted PRs first: a candidate whose CI runs is not built again, one already on `main` is only recorded.
- **Branches `merge-queue/*` left on GitHub** (a PR cancelled while no worker ran): they can be deleted when the PR is not queued.
- **Take a PR out**: `python3 scripts/merge_queue.py cancel <PR>`. **Look**: `… status`, and `worker.log`.
- **Clone damaged**: when no worker runs, delete `repo/`; it is cloned again. The whole folder may be deleted too: queued
  sessions then land again.

## Rollout and rollback

Nothing is installed: the queue is in use once the skill names it. Sessions that began before still run `gh pr merge`; their
merges move `main`, which costs the PR in the queue a new candidate, never its guarantee. This ends when they end.

A worker from before CI ran on several PRs at once goes on one by one until its queue is empty. To change over at once, end it on
the runner host (`pkill -f 'merge_queue.py work'`): the sessions that wait start the new one within a minute, and nothing is lost.
To go back to one at a time, set `PARALLEL = 1`.

To go back, revert the MH-957 commit on `main`: the skill then says `gh pr merge` again. PRs in the queue stay open and
can be merged by hand. Keep the `concurrency` block of `ci.yml` in any case. If `checkout` keeps testing the PR's head while
merges happen outside the queue, a stale PR is no longer tested together with `main`: revert that line with the rest.

## Owner settings

None is needed. These would make GitHub enforce what the queue does, also against a merge outside it:

- a ruleset on `main` with *Require status checks to pass* (`check`), *Block force pushes* and *Restrict deletions*, without
  bypass actors. The queue reads the rules before each merge and adds the required checks to its own.
- *Require a pull request before merging*, required reviews, signed commits or *Restrict updates* do not fit a fast-forward
  push: the queue stops with `failed` instead of using the account's admin rights to pass them.
- Moving the repository to an organization would allow GitHub's own queue; `ci.yml` would then need the `merge_group` event.

## Tests

`python3 -m unittest discover -s scripts/merging` runs real merges, rebuilds and pushes against a local bare repository with a
simulated GitHub: independent, stale and conflicting PRs, `main` moving after CI passed, a worker killed at each step,
cancellation, dependencies, bounds. A hook records every commit `main` had, and each test ends by checking that CI had
passed on it.

`python3 -m unittest discover -s scripts/merge_train` does the same for several PRs at once: a failure of the first, one in the
middle, a conflict with a PR that then fails, a cancellation, a new worker.
