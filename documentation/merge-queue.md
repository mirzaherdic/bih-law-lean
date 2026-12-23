# Merge queue (MH-957)

Sessions work in parallel; their pull requests are merged one at a time by `scripts/merge_queue.py`. What it guarantees:
**every commit it puts on `main` is a commit on which the whole CI passed**, with the `main` it was tested on as its parent.

## Why not GitHub's merge queue

GitHub offers it only for repositories owned by an organization; this one belongs to a user account. On 2026-12-23 `main`
had no branch protection and no rulesets, so nothing but the sessions' own discipline tied a merge to a green, current CI
run. The queue therefore runs on the host where all delivery sessions run.

## One pull request

1. `land` records the PR and its head commit at the end of the queue and starts the worker if none runs.
2. The worker fetches `main`, merges the PR into it with `main`'s own `scripts/integrate.py --merge`. Derived files are
   rebuilt. A PR from before MH-958 has its changes of `findings/findings.json` moved into the records
   (`documentation/findings-storage.md`). A conflict in a canonical file, a finding id both took or invalid JSON ends the attempt as `conflict`, with
   the files listed and nothing pushed. The only canonical file it combines is `docs/progress.md`, and only when both
   sides did nothing but add session lines.
3. The result becomes one commit on `main`'s tip, the **candidate**. The preflight runs on it; a failure costs no CI run.
4. The candidate replaces the PR's branch (`--force-with-lease` on the head it read). CI runs on that commit: `ci.yml`
   checks out the PR's head, not GitHub's merge of it. The push cancels the PR's older run, never one of `main` or of
   another PR. A PR that already is one commit on `main`'s tip is its own candidate: nothing is pushed or run again.
5. When `check` (and any check a repository rule adds) succeeded on the candidate and no other check failed or is
   unfinished, the worker pushes the candidate to `main` **without force**. Git accepts that only while `main` is still the
   candidate's parent, so there is no moment between looking and merging. If `main` moved, back to 2, at most 5 times.
6. GitHub marks the PR as merged, because its head is on `main`; the runner's check (`MERGED`, base `main`, issue named)
   is unchanged. The branch is deleted.

The worker uses the script as it is on `main`, so a PR cannot change the rules it is merged by. A finding's status, the
blind cross-check and the checks themselves are not touched: the queue reads no finding and prints only file names and
the output of failed checks.

## What ends an attempt

| Result | When | Then |
|---|---|---|
| `merged` | the candidate is on `main` | |
| `conflict` | canonical files conflict, or the merged inputs are not valid | the session settles it in its worktree, pushes, lands again |
| `failed` | preflight or CI failed; the branch changed after queueing; `main` moved 5 times; CI not done in 45 minutes; 5 tool errors; a PR it waits for was closed; a rule on `main` it would bypass | as printed |
| `cancelled` | `cancel`, or the PR was closed | |

Bounds: a PR is refused after 5 unsuccessful attempts, so no session loops on it (`--reset` is the owner's). A CI run that
GitHub cancelled or lost is rerun once. The next PR goes on after every result.

`land --after <PR>` waits for another PR, also one not queued yet; PRs behind it pass in the meantime. A circle is refused.

## Recovery

State: `~/.local/state/bih-law-merge-queue/` (`$BIH_MERGE_QUEUE_DIR`): `queue.sqlite`, `worker.log`, `repo/` (a clone only the
worker uses). The lock belongs to the worker's process, so the kernel frees it when that dies.

- **Session killed or timed out**: the worker goes on. The resumed session runs `land` again and gets the result.
- **Worker killed, host restarted**: the next `land`, or one still waiting, starts a worker within a minute. It takes the
  interrupted PR first: a candidate whose CI runs is not built again, one already on `main` is only recorded.
- **Take a PR out**: `python3 scripts/merge_queue.py cancel <PR>`. **Look**: `… status`, and `worker.log`.
- **Clone damaged**: when no worker runs, delete `repo/`; it is cloned again. The whole folder may be deleted too: queued
  sessions then land again.

## Rollout and rollback

Nothing is installed: the queue is in use once the skill names it. Sessions that began before still run `gh pr merge`; their
merges move `main`, which costs the PR in the queue a new candidate, never its guarantee. This ends when they end.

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
