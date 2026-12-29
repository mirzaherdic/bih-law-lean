# Method: candidate searches, the coverage ledger and bulk runs

Part of the method (`docs/method.md`). Read for every candidate search (domain or canton "Find candidates", candidate
follow-ups, discovery runs) and every bulk or retrospective run. The tools the techniques use are in
`search-tools.md` and `discovery.md`; how a finding is written, in `findings.md` and `defects.md`.

## Procedure: find candidates

Any issue that searches for candidates (a domain or canton "Find candidates" stage, a candidate follow-up), whatever
its body says. Compare norms whose situations can overlap (same addressee and action, compatible conditions). Read
definitions, scope and transitional articles first. Then screen the acts for every technique below: finite cases;
thresholds, permissions, sets, shares and exceptions (write evidence-linked schedules and run
`python3 scripts/discovery/run.py --search`); dead rules; impossible duties; definitions
(`scripts/corpus/definitions.py`); gaps; temporal scope; joint compliance. Write the record
`documentation/screening/<issue-id-lower>.json` (`python3 scripts/screening/check.py --new <ISSUE-ID> <act dirs>`),
each technique `found`, `searched_no_defect`, `not_applicable`, `unsupported` or `deferred` (with the issue that will
do it), never "no defect" for what was not searched. Reread each tool hit against the articles before adding it. Add
`candidate` findings with all fields (`findings.md`, `defects.md`); drop pairs that are only FBiH/RS divergences.

## Procedure: bulk and retrospective runs

For Tier 1, take only entries of core acts. For Tier 2, take the batches identified by the domain inventory
(`docs/tier2.md`).

MH-509, MH-525 and any issue that takes its acts from `documentation/ledger/outstanding.jsonl`. Use a batch
(`documentation/bulk/README.md`): write or reuse `documentation/bulk/<id>/batch.json`, run
`python3 scripts/bulk/batch.py run documentation/bulk/<id>` (after `lake build BihLaw.Discovery.Core`), write schedules for the eligible
groups of its `REPORT.md` and run it again (only new schedules go to Lean), reread every lead of `candidates.json`
into a `REVIEW.md`, then do the techniques without a tool by reading and write the record (`batch.py record` prints a
draft). The batch writes no finding; never one issue per act.

## Applicable analysis in every candidate search

Since MH-506 (Lexifina rollout 1) the techniques the Lexifina pilots built (MH-343 to MH-355, MH-357, MH-363,
MH-369, MH-374, MH-383, MH-387, MH-394) are part of every candidate search, not research tracks. A session that
searches for candidates (a domain or canton "Find candidates" stage, a candidate follow-up, a discovery run, a
retrospective sweep) screens its acts for each technique below and writes one **applicable-analysis record**,
`documentation/screening/<issue-id-lower>.json`; `python3 scripts/screening/check.py --new MH-123 <act dir> …`
prints the skeleton with the acts' fingerprints and coverage. This applies to issues already in the queue whatever
their body says.

| Technique | Look for | Tool (supported) | Finding kind |
|---|---|---|---|
| `semantic` | the ordinary pairwise reading of "What counts as a conflict" (`conflicts.md`): same addressee and action, compatible conditions, definitions, scope and transitional articles first | reading | `duty_conflict`, `permission_conflict`, `competence`, `inverted_rule` |
| `finite_case` | yes/no features and small categories that sort cases (who, which body, which kind) | `BihLaw/Search.lean`, discovery `features` | conflicts (`gap`, `dead_rule` after reading) |
| `threshold_grid` | amounts, dates, counts and percentages against constant thresholds; **permissions**, **sets** of conducts, **shares** of a measure, exceptions written elsewhere | `scripts/discovery/run.py` schedules, `BihLaw/Threshold.lean` | conflicts (`gap`, `dead_rule` after reading) |
| `dead_rule` | conditions joined so they can never hold together ('i' against 'ili', a cross-reference to a paragraph that cannot apply) | reading, `BihLaw/Defects.lean` | `dead_rule` |
| `impossible_duty` | a duty some situation in its scope cannot meet (a document issued only later, a time limit already past) | reading, `BihLaw/Defects.lean` | `impossible_duty` |
| `definition_defect` | definitions of one term in one scope that no meaning satisfies or that several do | `scripts/corpus/definitions.py`, then reading | `definition_defect` |
| `gap` | a situation of the act's **express** domain no norm gives an outcome for | reading, `checkGaps` on a schedule's domain | `gap` (candidate only) |
| `temporal_scope` | norms that may not govern at the same time: a replaced act, a later date of application, a transitional clause | `BihLaw/Temporal.lean`, generated validity modules | conflicts, or rejections by `not_genuine_of_endsBefore` |
| `joint_compliance` | several duties on parts of one whole (quotas, shares, composition rules) that can be met in pairs but not all together | `BihLaw/Collective.lean`, `BihLaw/Patterns/Shares.lean` (experimental) | none: report as `docs/collective.md` says |

Each technique gets one or more entries, each with its `provisions` and a `note`, in one of five states:

- `found`: searched, and the search produced candidates: `findings` (added in this issue, `found_in` = the issue)
  or `related` (already recorded; a duplicate is not added again).
- `searched_no_defect`: searched, nothing found. For `finite_case`, `threshold_grid` and `joint_compliance` the
  search is the tool's, on an **evidence-linked representation**: `evidence` cites the schedule
  (`scripts/discovery/schedules/<id>.json`, every field checked against `corpus/` by `run.py`) or the Lean module
  the answers are theorems of, and `command` the run (`run.py --search`, not `--check`). For `definition_defect`
  `command` lists the `definitions.py` run and the note says how its questions were answered. The other techniques
  are searched by reading; the note says what was read.
- `not_applicable`: the acts hold no material of that shape (no amounts, no definitions, one version with one set
  of dates); say why.
- `unsupported`: the material is there but no tool here takes it (a computed value, a measure against a measure,
  an open term, shares of two measures, a predicate with no proof shape). Not searched, so it is never reported as
  "no defect"; formalize it by hand when it matters, or leave it recorded.
- `deferred`: not done in this issue; `issue` names the issue that will do it. File the next in-scope batch when none
  covers it. In Tier 2, record any remaining out-of-scope work in the domain inventory and name its issue. In Tier 1,
  MH-239 records what its scope left unsearched. Explain the limit in the `note`.

Partial coverage is written as several entries of one technique (the schedules searched; the provisions
`unsupported`; the rest `deferred`). Rules:

- The ordinary reading is never replaced: `semantic` is searched (or deferred), whatever the tools found. Tools
  only add searches; a technique without a tool is still screened by reading. Most legal text cannot be put on a
  grid or a finite type, and a record never claims it can: an entry covers the provisions it names and no more.
- A tool's raw hit is a lead, not a finding: reread the articles, then add it (`findings_store.py add`, `findings.md`) as `candidate`
  (with all fields) or drop it with a reason in the note. Candidates go through the usual certify batch and the
  blind cross-check (`cross-check.md`); kinds without a proof predicate (`gap`, `inverted_rule`, `competence`, a joint
  conflict) stay candidates and cannot be certified (`scripts/check_findings.py`).
- Mechanical errors (wrong references, `findings/lint.json`, `mechanical-errors.md`) are not findings and are never
  listed in a record; a lint run belongs to the ingest stage.
- Extraction comes first: each act of the record has `norms.jsonl`, and the record carries its subdivision
  coverage (`coverage.py`); unread or ambiguous units need a `coverage_note` saying what was not searched.
- `python3 scripts/screening/check.py` (CI) checks every record: every technique present with a known state,
  provisions, notes, issues for deferrals, evidence that exists, tool artifacts for tool searches, findings that
  exist with a kind the technique can produce, no lint ids, and coverage numbers that match while the acts'
  fingerprint is current (a changed act makes the record **stale**, a warning). Every finding found on or after
  2026-12-19 must be listed under `findings` in the record of its `found_in` issue. The check **never searches**:
  a green check, like `run.py --check`, says the record and the stored answers are consistent, not that a fresh
  search was run. The search is the session's work.
- `documentation/screening/README.md` describes the record and the replay that shows the path end to end
  (`mh-506.json`, the state Zakon o javnim nabavkama); `scripts/screening/fixtures/` holds the fictional fixture
  and the negative controls (`scripts/screening/test_screening.py`).

**The coverage ledger (MH-507).** `documentation/ledger/` holds one row per act in `corpus/` and one status per
technique (the nine above and `amendment_regression`), derived by `python3 scripts/ledger/ledger.py` from the records,
the pre-rollout pilot evidence in `documentation/ledger/seed.json` and the corpus itself (`documentation/ledger/README.md`).
Entry states are `pending`, `searched`, `not_applicable`, `unsupported`, `blocked`; each entry carries its provisions,
issue, date, the act's fingerprint and version, evidence and result counts, and becomes **stale** when the act changes.
After writing its record, a session rebuilds the ledger and commits it (CI runs `ledger.py --check`); a session that
changes an act rebuilds it too. Mark an entry `whole_act: true` only when it covers every provision of its acts; name a
subset of the record's acts with `acts`, and the issues whose entries it closes with `replaces`. Bulk and retrospective
runs take their work from `documentation/ledger/outstanding.jsonl` (`ledger.py --outstanding`), not from one issue per
act or provision.

**Bulk runs (MH-508).** `scripts/bulk/batch.py` runs a batch (`documentation/bulk/<id>/batch.json`: acts listed or
selected from `outstanding.jsonl`, a budget). It triages the acts (`scripts/bulk/triage.py`: threshold-shaped clauses
grouped per article and measure kind, categories, sets, exceptions, composition rules, definitions). It searches every
discovery schedule of the scope fresh (`run.py --search --resume --only …`), runs `definitions.py`, reports the
joint-compliance pilots, and writes coverage outcomes, one deduplicated list of raw leads and a report. A rerun on
unchanged input does no work (`state.json` keys each step by its inputs); `batch.py check` (CI) never searches. A
triage group is a lead, never a search; the batch writes no schedule, finding or record. The session writes schedules
for the eligible groups, rereads the leads, does the techniques without a tool (`semantic`, `impossible_duty`, `gap`,
`temporal_scope`, the reading of `dead_rule`) and writes the record (`batch.py record` prints a draft). How the
runner reaches that step, the limits and the MH-508 batch are in `documentation/bulk/README.md`.

**Retrospective sweep (MH-509).** The processed corpus is rechecked with these techniques once, as bulk work over a
frozen snapshot (`documentation/bulk/mh-509/retro/`, `scripts/bulk/retro.py`): an act and technique is done once unless
its ledger entry is stale; new candidates go to ordinary certify batches; a finding's conclusion changes only on
evidence from the text. The ordinary reading of acts an earlier domain stage searched is not redone wholesale (it is not
recorded per provision, so the ledger keeps `semantic` pending there); the enhanced techniques reopen it where they
find a lead. The work left is owned by three bulk continuations (MH-531 to MH-533), never by one issue per act.
