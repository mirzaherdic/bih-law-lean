# Findings storage: one file per finding (MH-958)

| File | Is | Changed by |
|---|---|---|
| `findings/records/BIH-0123.json` | the finding, canonical | `scripts/findings_store.py add`, `update`, `withdraw` |
| `findings/findings.json` | all of them in id order, for the website, downloads and other readers outside | generated: `findings_store.py build`, run by `scripts/integrate.py` |

Before, the 8 MB list was the source. Two sessions that added findings at the same time changed the same lines of one file, and a
merge settled by hand twice left it invalid. Now they change different files. The list has the same path, order and format as
before the split, byte for byte. Scripts read with `findings_store.load(root)`, which also reads a tree from before the split.

## What is checked

`python3 scripts/findings_store.py build --check` (preflight step `findings file`):

- a record is valid JSON without repeated keys, has only known fields, is named after its id and is in the stored format;
- an id that is on `main` still exists and is the same finding (`found_in`, `found_at`). This compares with the commit the branch
  has from `main`; CI's shallow checkout does not know it; the session's preflight and the merge queue's `integrate.py --merge` do;
- `findings.json` is exactly what the records give.

`scripts/check_findings.py` checks the content as before; `add` and `update` run its rules on the finding before writing it.

`build` never overwrites an entry of `findings.json` that is neither a record nor an older version of one: somebody edited it by hand.
It names the ids and what to do.

## Ids

`reserve` and `add` take the ids after the highest one in any worktree, on any unmerged branch (local or fetched, also from
before the split) and in the host's list `~/.local/state/bih-law-finding-ids/taken.jsonl` (`$BIH_FINDING_IDS_DIR`), under a lock.
An id once taken is not given out again, so there are gaps. If the list is lost, the branches still tell which ids are used; only
reservations nobody has used yet are forgotten.

Two hosts could still take the same id. Then both branches add the same file, and git reports a conflict. **The branch that is not
on `main` yet changes its id**: `git checkout --theirs` or `--ours` for the version of `main`, `git add` it, then `add` your
finding again without `id`, and rename its Lean modules and its mentions in your records.

## Conflicts

Two branches that changed the same finding conflict in its file (`scripts/integrate.py` lists it and leaves the merge open). Read
both sides, keep what both did, `git add` the file and run `python3 scripts/integrate.py`. `findings.json` is never settled by hand.

## Branches from before the split

They have no `findings/records/` and changed `findings.json` itself. `scripts/integrate.py --merge` notices such a side, compares its
list with the one of the common ancestor and merges each changed finding into its record as git would have: new ones are added, one
changed on both sides is a conflict in its file. So **the merge queue takes an open PR from before the split as it is**.

A worktree from before the split that merges `main` itself uses its old `integrate.py`, which does not know this:

- it stops with a conflict in `findings/findings.json`: do not settle that file; run
  `python3 scripts/findings_store.py adopt HEAD`, then `python3 scripts/integrate.py`, `git add -A`, `git commit`;
- it commits the merge: `integrate.py` and the preflight then fail and name the findings without a record; run
  `python3 scripts/findings_store.py adopt HEAD^1`, then `python3 scripts/integrate.py` and commit.

`adopt` takes nothing from a branch that has records, and refuses a branch that removed a finding of `main`.

## Rollout

No session has to stop. The split lands through the merge queue like any PR; the queue is the only writer of `main`, so its
turn is the maintenance window. While the PR waits, `main` may still gain findings in the old list: its session merges `main` with
the new `integrate.py`, which adopts them, and lands again.

## Rollback

`findings.json` is always complete, so nothing has to be converted back:

1. in one PR, `git revert` the MH-958 commit; for records added or changed since, settle with `git rm -r findings/records`. Keep
   `findings/findings.json` as it is on `main`, not as it was before the split;
2. check that `git diff origin/main -- findings/findings.json` is empty, run the checks, land it;
3. open branches with records have a complete `findings.json` too. They merge as before the split; `git rm -r findings/records` in
   each. Their `findings.json` may conflict again, as it did before.

To split again: `python3 scripts/findings_store.py migrate`, which refuses unless the records give back the same bytes.

## Lint entries (MH-1035)

| File | Is | Changed by |
|---|---|---|
| `findings/lint/<jurisdiction>/<act>.json` | the mechanical errors printed in that act, canonical | `scripts/lint/run.py` |
| `findings/lint.json` | all of them in id order, as before the split, byte for byte | generated: `scripts/lint_store.py build`, run by `scripts/integrate.py` |

`scripts/lint/run.py` writes the files of the acts it lints and `lint.json`; an act without errors has no file. Reports, checks and
`gen_lean.py` read `lint.json`. `python3 scripts/lint_store.py build --check` (preflight step `lint file`) checks that each file is
valid, named after its act and in the stored format, that no id is in two files, that an id on `main` still names the same entry
(`act`, `category`, `found_in`), and that `lint.json` is current. Unlike a finding, an entry may go: when its text is corrected.

- **Ids.** `run.py` takes them as `findings_store.py` does: after the highest in any worktree, on any unmerged branch and in the
  host's list (`lint-taken.jsonl`, beside `taken.jsonl`), under a lock. `--dry-run` shows the ids it would get and takes none.
- **An id in two files** (two hosts): the entry that is not on `main` gets a new one. Delete it from its act's file (the file too, when
  nothing is left) and run `python3 scripts/lint/run.py --issue MH-… <act>`.
- **Conflict in an act's file** (both sides linted it): settle the act's text first, take `main`'s version of the file, `git add` both,
  finish the merge with `integrate.py`, then run `run.py` on the act and commit.
- **Branches from before the split** have entries in `lint.json` and no `findings/lint/`. `integrate.py --merge` takes their changes over
  act by act, removals too, so the merge queue takes such a PR as it is, unless one of its new ids is taken by another act on `main`:
  then it stops. In the branch's worktree, merge `main` and, with the merge open, run
  `python3 scripts/lint_store.py adopt HEAD --renumber` (`HEAD^1` when the merge is committed), which gives those entries free ids and names the files that
  mention the old ones; then `python3 scripts/integrate.py`, `git add -A`, `git commit`. Do not settle `lint.json` by hand. Without a
  taken id the same works without `--renumber`.
- **Rollback**: as for the findings; `lint.json` is always complete. `git rm -r findings/lint`, and keep `lint.json` as on `main`.
  `lint_store.py migrate` splits it again.

## Tests

`python3 -m unittest discover -s scripts/findings`: concurrent additions, edits, the same id twice, invalid and misnamed records,
hand edits, reservations made at once, and branches from before the split merged in each way described here.
`test_lint_store.py` does the same for the lint entries, with `scripts/lint/run.py` on fictional acts.
