# Validation: one list for sessions and CI (MH-954)

`scripts/check_all.py` holds the only list of checks (`STEPS`; print it with `--list`). GitHub Actions
(`.github/workflows/ci.yml`) runs all of it on every PR. Delivery sessions run the fast stages and build only the Lean
modules they changed (MH-1154): the full build and the slow tests ran twice, once on the runner host at its CPU limit.
Nothing merges without the whole of CI (`documentation/merge-queue.md`). Add or change a check there.

| Command | What it does | When |
|---|---|---|
| `python3 scripts/check_all.py --regenerate` | rewrites the generated files; verifies nothing; refused in CI | after the work, before committing |
| `python3 scripts/integrate.py --check` | only the generated files: fails if one is not current | when only those are in doubt |
| `python3 scripts/integrate.py --merge origin/main` | merges, rebuilds the generated files, commits the merge | when the branch is behind or conflicts with main |
| `python3 scripts/check_all.py --preflight` | stages `json` and `fast`, no Lean | before every push (part of the push command), first in CI |
| `python3 scripts/merge_queue.py land <PR>` | merges the PR as the exact commit CI passed (`documentation/merge-queue.md`) | when the PR is open |
| `python3 scripts/check_all.py --changed` | builds the Lean modules changed since `origin/main`; index modules are left to CI | in every issue, before pushing |
| `python3 scripts/check_all.py` | all stages: the whole of CI | nightly on GitHub from scratch (`.github/workflows/nightly.yml`); not on the runner host |
| `python3 scripts/check_all.py --stage tests` (or `lean`) | one stage | CI, or repeating one stage |

| Stage | Holds |
|---|---|
| `json` | every JSON and JSON Lines file parses, ids unique (`scripts/check_json.py`) |
| `fast` | findings (schema, ids, references, quotes), legal domains of the acts, source index and instructions, screening records, ledger, report and other generated files, the short test suites |
| `tests` | the longer test suites that need no Lean: merging, finding records, screening (negative controls), corpus tooling |
| `lean` | `lake build`, proof audit, the audit's negative controls, the discovery tests (tampered answers must not compile) |

All failures of a stage are reported; a failed stage stops the later ones. Verification never writes a tracked file
(CI ends with `git diff --exit-code`), so a stale file fails instead of being rewritten. In the `lean` stage `CI` is set,
so the tests that skip without a build cannot skip. In Actions each check is a named group, each failure an error
annotation with the command that reproduces it, and the job summary lists the durations.

`scripts/telemetry/test_validation.py` fails when the workflow has a check of its own, when a stage is not run there,
when a check CI had before MH-954 is lost, when a folder with tests has no step, or when a skill pushes without the
preflight.

## Generated files (MH-953)

`scripts/integrate.py` holds the only list of generators (`GENERATORS`; print it with `--list`), each with the files it
reads and writes. `check_all.py --regenerate` runs it.

| Generator | Writes | From |
|---|---|---|
| `scripts/findings_store.py build` | `findings/findings.json` | `findings/records/*.json` (`documentation/findings-storage.md`) |
| `scripts/lint_store.py build` | `findings/lint.json` | `findings/lint/<jurisdiction>/<act>.json` (`documentation/findings-storage.md`) |
| `scripts/indexes.py` | `BihLaw/Findings.lean`, `BihLaw/Maintenance.lean`, `corpus/sources/README.md`, `corpus/conventions-and-notes.md`, `corpus/conventions-and-notes--education-and-internal-affairs.md`, `corpus/conventions-and-notes--notes.md`, `corpus/conventions-and-notes--notes-cantons.md` | the modules in the two folders; the section headings of `corpus/sources/*.md`; the blocks of `corpus/conventions/*.md` and `corpus/notes/*.md` |
| `scripts/lint/gen_lean.py` | `BihLaw/Lint/Generated*` | `findings/lint.json`, the acts' texts |
| `scripts/corpus/validity_lean.py` | `BihLaw/Validity/Generated*` | the acts' `meta.json` and texts |
| `scripts/discovery/run.py` | `BihLaw/Discovery.lean`, the schedule modules, `documentation/discovery/mh-394-{results,candidates}.json` | schedules, stored answers, findings, corpus |
| `scripts/render_report.py` | `FINDINGS.md` | findings, lint entries |
| `scripts/ledger/ledger.py` | `documentation/ledger/{ledger,outstanding}.jsonl`, `SUMMARY.md` | corpus, screening records, seed, findings |

Everything else is canonical and no generator may change it: a run fails when a file outside the declared outputs
changed. Conflicts in canonical files are never settled by the script, with one exception: when both sides did nothing to
`docs/progress.md` but add session lines on top of its list, the merge keeps the lines of both (MH-957). Not in the list, on purpose:

- `corpus/INDEX.md` and `docs/progress.md` are written by hand (their notes are in no other file);
- `scripts/discovery/answers.json` and `answer-inputs.json` are what Lean answered: only `run.py --search` writes them;
- bulk batches, lawyer-review packets, maintenance reports, `docs/paper/` and `docs/releases/` are snapshots of the day
  they were made; their own checks apply.

A new generator: add it to `GENERATORS` after the ones whose output it reads, and its `--check` to `STEPS`.
`scripts/integration/test_integrate.py` merges two branches of a small repository and compares the result with a rebuild
from nothing.

## Measurements

Failure rates and durations over time: `python3 scripts/telemetry/ci_report.py` (`documentation/telemetry/ci.md`).

Before (CI run 51161817635, 2026-12-22): the missing site domain was reported 354 s after the job started. The largest
steps were the screening check with its tests (183 s), discovery (50 s), corpus tests (37 s) and the ledger (30 s).

The time was mostly repeated work, removed without changing any result:

- `scripts/screening/check.py` counted an act's coverage once per record naming it (954 times for 353 acts); now once,
  and up to four processes share the acts (also for the ledger);
- `scripts/check_findings.py` indexed all 404 acts to compare the lint modules; now those the entries name, and those with
  `repealed` in `meta.json`, whose record that loading checks;
- `latin`, `read` and `quoted_spans` (`scripts/lint/refs.py`) looked at each character in Python; the new versions
  gave the same output as the old on all 99,084 paragraphs of the corpus.

On the runner host (9 cores, shared; load 8 to 35, so single figures vary):

| Check | Before | After |
|---|---|---|
| `check_findings.py` | 141 s | 32 s |
| `screening/check.py` | 433 s | 27 s |
| `ledger.py --check` | 77 s | 28 s |
| preflight, whole | (did not exist) | 77 to 81 s; the short checks report in the first seconds |

The runs before and after were at different loads. The steps of `fast` (three) and `tests` (two) run at the same time;
the Lean stage does not, since `lake build` uses all cores itself.

On GitHub (CI run 51184598356, no Lean source changed, so `lake build` was cached): preflight 31 s, tooling tests 44 s, Lean
stage 110 s, whole job 3 min 29 s. A cold `lake build` took 604 s on the loaded runner host.

Failing commits of the audit, replayed with the new preflight (four at a time on the same host):

| Commit | Failure | Before (CI step) | Reported after |
|---|---|---|---|
| `82857b94`, `4f396882` | conflict left invalid JSON in `findings/findings.json` | proof integrity audit, after the build | 14 s, 20 s (file, line, column) |
| `4818821e` | act without a site domain | findings website | 11 s |
| `c556b0e2` | `corpus/SOURCES.md` over its cap (56,078 of 56,000) | telemetry | 20 s |
