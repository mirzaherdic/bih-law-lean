# CI report (MH-956)

`python3 scripts/telemetry/ci_report.py` reads the runs of `ci.yml` from the GitHub Actions API (through `gh`, `GET` only) and
prints how often CI fails, on what, and what that costs. No AI, nothing written to GitHub; a week takes under a minute, most
of it for the list of runs. It is not a check: CI runs only its tests, which use fictional runs and no network.

| Command | Prints |
|---|---|
| `ci_report.py` | the last 7 days, pull requests and `main` apart |
| `… --since 2026-12-23 --until 2026-12-24` | a range (dates or times, UTC; an end date is included) |
| `… --baseline 2026-12-16..2026-12-22` | the same measures of another range beside it, with the difference |
| `… --json > before.json`, later `--baseline before.json` | figures to keep (GitHub deletes logs, by default after 90 days) |
| `… --failures` | also one line per failed attempt |

Bounds: `--max-runs` (3,000 per range), `--max-failures` (300 logs per range), newest first. GitHub returns at most 1,000 runs per
query, so longer ranges are halved. At a rate limit, a missing permission or a lost connection the report is printed from what
was read, says **Partial**, and exits with 3. Finished attempts are cached in `~/.cache/bih-law-ci-report` (safe to delete):
job times and at most about 90 lines of the failing check, each cut at 240 characters, without tokens, passwords or e-mail
addresses. Raw logs are not kept.

## What is counted

- **Runs with a result**: passed or failed (`timed_out` and `startup_failure` are failures). Cancelled, skipped and unfinished
  runs are listed, never counted. A run's result is its last attempt's, as GitHub shows it.
- **Failed attempts**: also the failures a rerun hid. Their minutes are the jobs' running time, not billed minutes.
- **A PR is its branch**: GitHub empties a run's list of PRs once they are merged, and each issue has one branch and PR.
- **First run passed**: the branch's first attempt with a result *in the range*; a branch begun before it counts from there.
- **Problems**: one first failure on one branch counts once, however often it was pushed or rerun.
- **90th percentile**: nearest rank. **Time to a pass**: from the end of a branch's first failure to its next passed run.
- **Behind main**: failures where CI tested a merge with a `main` that had commits the branch lacked, so `main` may have
  caused them. Since MH-957 CI tests the branch's own commit and the column stays empty.

## Categories

Decided by rules on the first failing check's output (`classify`), so the same log always gives the same answer.

| Category | Evidence |
|---|---|
| proof/test | `lake build` or the audit failed, or a unit test of a tool |
| canonical data | broken JSON, an act without a domain, an incomplete screening record, a file over its cap or a lost block (tests that read the data) |
| stale generated | a check said a generated file is stale or not current |
| merge interference | conflict markers, an id used twice, broken JSON in a merge commit, a screening record of *another* issue that no longer fits |
| infrastructure/flake | checkout or setup failed, network or disk errors, or **the same commit passed on a rerun** |
| unclassified | anything else, time limits included (a hang or a slow runner: the log does not say) |

Limits. A stale file caused by a merge counts as stale unless the log shows the merge. A flaky test counts as a failure of its
category until someone reruns the commit. Only the first failure of a job is read. Conflicts and preflight failures of the
merge queue happen on the runner host and never reach Actions: they are in `merge_queue.py status` and its `worker.log`.

## Measured on 2026-12-24

The issue's snapshot (the latest 400 runs on 2026-12-22, all workflows: 12.6% of 277 PR runs failed, median 7.6 min) was of the
worst stretch. The report gives 13.2% of 333 and 7.6 min for 2026-12-21 12:00 to 2026-12-22 22:32.

Pull requests, before MH-954 (one validation list, preflight before every push; merged 2026-12-22 22:32 UTC) and after MH-957
(merge queue; 2026-12-23 01:49 UTC). The hours between are left out.

| Measure | 12-16 to 12-22 22:32 | 12-21 12:00 to 12-22 22:32 | 12-23 01:50 to 12-24 00:30 |
|---|---|---|---|
| Runs with a result | 1,311 | 333 | 329 |
| Failed | 67 (5.1%) | 44 (13.2%) | 4 (1.2%) |
| First run passed | 550 of 591 (93.1%) | 56 of 76 (73.7%) | 185 of 187 (98.9%) |
| Failed attempts per PR | 0.12 | 0.58 | 0.02 |
| Median / 90th percentile | 5.1 / 8.2 min | 7.6 / 9.7 min | 3.9 / 5.0 min |
| Minutes of failed attempts | 356.7 | 281.2 | 5.2 |
| Reruns of the same commit | 3 | 0 | 0 |
| Median time from failure to a pass | 16.4 min | 16.9 min | 15.3 min |

All 76 failed PR attempts from 2026-12-16 to 2026-12-24 00:42, 363.8 minutes:

| Category | Attempts | Problems | Minutes | Mostly |
|---|---|---|---|---|
| canonical data | 42 | 30 | 276.9 | an act without a site domain (19), `corpus/SOURCES.md` over its cap (14) |
| stale generated | 17 | 17 | 56.0 | discovery modules (9), ledger (6), `FINDINGS.md` (2) |
| proof/test | 9 | 7 | 19.2 | one Lean build; the others are tool tests |
| merge interference | 3 | 3 | 6.5 | conflict markers in `findings/findings.json` (2, seen in both commits) |
| infrastructure/flake | 5 | 3 | 5.3 | network (4); a test that copied a git folder while git removed its lock file (1) |

What it says:

- Both targets (under 5% failed, median 3 to 5 min) are met in the last period: 23 hours, 4 failures on 2 branches. That is
  short, and one bad branch would move it.
- Failures were cheap mistakes in data and generated files, not proofs: 59 of 76. The checks that find them now run before the
  push, so they still happen but no longer cost a CI run. The rate measures what reaches CI, not how often sessions err.
- Two more things changed with the period: the queue runs CI again on each PR's final commit, which adds runs that mostly pass,
  and the work differs. The table shows a difference between periods, not the effect of one change.
- Retries of the same commit cost almost nothing (4 reruns, 9.8 minutes). The cost of a failure is the new push: the full
  run again, and about 16 minutes until the branch passes.
- `main` failed twice in 801 runs: one download that timed out, one act without a legal domain.
