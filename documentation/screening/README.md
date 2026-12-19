# Applicable-analysis records (MH-506)

One JSON file per issue that searches for candidates, `<issue-id-lower>.json`, saying for every technique of
`docs/method/candidates.md` "Applicable analysis in every candidate search" what was done on which provisions: `found`,
`searched_no_defect`, `not_applicable`, `unsupported` or `deferred`. `scripts/screening/check.py` validates the
records in CI; it never searches.

## Writing a record

```bash
python3 scripts/screening/check.py --new MH-123 state/zakon-o-… fbih/zakon-o-… > documentation/screening/mh-123.json
# fill in kind, title, date and every technique's entries (each starts as state `todo`, which fails)
python3 scripts/screening/check.py
```

Fields of an entry: `state`, `provisions` (what it covers; not needed for `not_applicable`), `note` (what was done,
or why not), `evidence` (repository paths: schedules, generated modules, review notes), `command` (the commands run),
`findings` (added in this issue), `related` (already recorded), `issue` (for `deferred`). An act: `dir` (under
`corpus/`), `fingerprint`, `coverage` (from `--new`), and `coverage_note` when units are unread or ambiguous.

Record kinds: `sweep` (a Find candidates stage), `discovery`, `retrospective`, `replay`.

Optional entry fields for the coverage ledger (MH-507, `documentation/ledger/README.md`): `whole_act` (true when the
entry covers every provision of its acts: a reading of every article, a `definitions.py` run over the act), `acts`
(the record's acts the entry covers, when not all), `replaces` (issues whose entries of this technique it closes). A
record may add the technique `amendment_regression` (a `scripts/lint/amendment.py` run, cited in `command`). After
writing the record, run `python3 scripts/ledger/ledger.py` and commit `documentation/ledger/` with it.

## Replay: the state Zakon o javnim nabavkama (`mh-506.json`)

This replay shows a candidate search going through the new path on an act that is fully extracted (1 053 norms; 542
paragraphs and 426 list items, all linked or reviewed). Done on 2026-12-17:

```bash
python3 scripts/screening/check.py --new MH-506 state/zakon-o-javnim-nabavkama    # fingerprint, coverage 0/0/0/0
python3 scripts/corpus/coverage.py --summary corpus/state/zakon-o-javnim-nabavkama
"$BIH_BURST_ROOT/bin/lake" build                                                  # (or lake build)
python3 scripts/discovery/run.py --search          # fresh Lean search of every schedule; 25 s
git diff --exit-code scripts/discovery/answers.json  # the fresh answers equal the stored ones
python3 scripts/corpus/definitions.py corpus/state/zakon-o-javnim-nabavkama        # 43 definitions, 5 circles
python3 scripts/screening/check.py
```

What it records:

| Technique | State | Basis |
|---|---|---|
| `semantic` | found (related) | the procurement candidates stage MH-114 and BIH-0148 (MH-398); not repeated |
| `finite_case` | found (related BIH-0084) | fresh search over every feature assignment of the five ZJN schedules |
| `threshold_grid` | found (related BIH-0075); unsupported (čl. 108 st. 5, čl. 14 st. 1 conditions, čl. 93 st. 8); deferred to MH-508 (16 more articles with amounts, percentages or counts, and the day limits) | fresh search |
| `dead_rule` | found (related BIH-0145) | MH-366 read all 135 entries of the same version |
| `impossible_duty` | searched, no defect | MH-366 |
| `definition_defect` | searched, no defect | fresh `definitions.py` run; the same circles and pairs MH-349 reviewed |
| `gap` | searched, no defect (čl. 93 st. 7, čl. 108 st. 1 domains); deferred to MH-509 (the rest of the act) | fresh `checkGaps` |
| `temporal_scope` | deferred to MH-509 | 59/22 and 50/24 transitional provisions not screened |
| `joint_compliance` | deferred to MH-509 | not screened |

No finding was added or changed. The record shows the three things a sweep must now make explicit: what a tool
searched (with its schedule and module), what it could not take (`unsupported`, never "no defect"), and what is
left and to whom (`deferred`).

## Fixture

`scripts/screening/fixtures/tree/` is a fictional act (two appeal deadlines), its findings and a record that
passes. `scripts/screening/test_screening.py` breaks it one way at a time (a missing technique, a tool search with no
artifact, a deferral with no issue, a lint id, a finding of the wrong kind, a new finding missing from its issue's
record, coverage that does not match, a stale act) and checks that each is caught.
