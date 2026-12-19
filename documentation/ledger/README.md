# Analysis coverage ledger (MH-507)

Which analysis has been run on which act, on which version of its text, and what is left. One row per act in
`corpus/`, one status per technique. It is the shared work queue of the bulk runs (MH-508), the retrospective sweep
(MH-509) and maintenance (MH-510): they take work from `outstanding.jsonl` and report back through their
applicable-analysis records. Individual remediation issues are not filed for its entries.

It is separate from the extraction coverage of `scripts/corpus/coverage.py` (MH-345), which says whether each
paragraph and list item is linked to a norm. The ledger says what was **searched**; it reads the extraction coverage
only to mark unextracted units `blocked`.

| File | What | Edited by |
|---|---|---|
| `ledger.jsonl` | one act per line: identity, version, fingerprints, norms and extraction coverage, findings citing the act (`prior_findings`, informational), and per technique its `status` and `entries` | generated |
| `outstanding.jsonl` | one act per line with its open techniques (`stale`, `blocked`, `pending`, `partial`) and the open entries | generated |
| `SUMMARY.md` | counts by technique, domain and legal order; the acts with recorded analysis | generated |
| `seed.json` | analysis done before the ledger, traced to a pilot's report and commit | by hand, once (MH-507); later analysis goes into records |

```bash
python3 scripts/ledger/ledger.py                 # rebuild the three generated files (about 20 s)
python3 scripts/ledger/ledger.py --check         # CI: the stored files are current and every source is valid
python3 scripts/ledger/ledger.py --outstanding --technique threshold_grid --domain banking   # open work, JSON lines
python3 scripts/ledger/ledger.py --fingerprint-at <commit> fbih/zakon-o-bankama          # an act's input at a commit
```

## Sources

The ledger is derived, never edited by hand: a rebuild of unchanged sources writes the same bytes (idempotent), and
reading a record twice adds nothing.

1. **Applicable-analysis records**, `documentation/screening/*.json` (MH-506, `docs/method/candidates.md` "Applicable analysis
   in every candidate search"). Every candidate search writes one; the ledger maps its states: `found` and
   `searched_no_defect` → `searched` (with the `findings` and `related` ids and their counts), `not_applicable`,
   `unsupported`, `deferred` → `pending` (with `deferred_to`, the issue that will do it). Each entry carries the
   record's issue, date and the act's fingerprint from the record. Three optional entry fields serve the ledger:
   `whole_act` (the entry covers every provision of its acts), `acts` (the record's acts it covers; default all),
   `replaces` (issues whose entries of the technique it replaces). A record may add the technique
   `amendment_regression` (scripts/lint/amendment.py).
2. **`seed.json`**: the pilots before the rollout whose reports name the acts and provisions they covered, each with
   the commit whose corpus it read and the acts' fingerprints and version at that commit. Seeded (2026-12-17):

   | Pilot | Technique | Acts | Result |
   |---|---|---|---|
   | MH-366 | `dead_rule`, `impossible_duty` (whole act, by reading) | ZJN, Brčko and FBiH Zakon o radu | BIH-0145; BIH-0143, 0144, 0146 |
   | MH-349 | `definition_defect` (definitions.py and review) | 27 procurement and concession acts | none |
   | MH-370 | `definition_defect` | 14 labour acts, 11 indirect-tax acts | BIH-0147 (ZPDV) |
   | MH-394 | `threshold_grid`, `finite_case` (schedules) | FBiH Zakon o bankama čl. 90, 94 | none (one collision, settled); unsupported and pending parts listed |
   | MH-353 | `amendment_regression` | FBiH Zakon o koncesijama, 40/02 → 61/06 | 0 defects before and after |

   The ZJN discovery schedules (MH-355 to MH-394) are in the MH-506 replay record, not in the seed. Not seeded,
   because they are not searches of an act's provisions: the benchmark re-encodings of known findings (MH-354,
   MH-378 and later), the fictional demos, the temporal pilot (`BihLaw/TemporalPilot.lean` proves dates of one
   bylaw, it searches no pair), the generated validity modules (inputs of `temporal_scope`, not results), the
   MH-365 draft bill (a proposal, not an enacted amendment) and the earlier domain "Find candidates" stages: their
   reading is not recorded per act and provision, so `semantic` stays `pending` for those acts rather than being
   marked searched by inference; `prior_findings` shows which acts they touched. MH-509 decided not to redo that reading wholesale: the retrospective
   sweep's enhanced techniques reopen it where they find a lead (`documentation/bulk/README.md`, "The retrospective sweep").
3. **The corpus itself** (entries marked `derived`): an act without `norms.jsonl` is `blocked` for every technique
   that reads norms (all but `definition_defect` and `amendment_regression`, which read the text); units that
   `coverage.py` lists unread or ambiguous (or `norms_partial`) are a `blocked` entry; the part of the act no entry
   covers is a `pending` entry ("the whole act" or "the rest of the act"). For `amendment_regression`: an
   `amend.py` edit list → `pending`; several gazette issues in `meta.json` but no edit list → `unsupported`
   (amendment.py cannot rebuild the text before); one issue → `not_applicable`.

## Identity, version, fingerprints

The act is its directory under `corpus/` (`state/zakon-o-javnim-nabavkama`); title, legal order, rank and version
come from `meta.json` (`version` is its `gazette`: the issues the text in `corpus/` includes). `fingerprint` is the
sha256 of `articles.jsonl`, `norms.jsonl` and `coverage.jsonl`, the same as `scripts/screening/check.py`;
`text_fingerprint` is the sha256 of `articles.jsonl` alone, used by seed entries of text-only techniques.

## Entry states and status

Entry `state`: `pending` (to do; `deferred_to` names the issue when one is assigned), `searched` (done, with
`results`: new findings, related findings and the pilot's own counts; zero findings is the no-defect case),
`not_applicable` (no material of that shape; covers the act), `unsupported` (material no tool here takes; never "no
defect"), `blocked` (cannot be done yet: no extraction, a source not available). An entry covers its `provisions`
and no more; partial coverage is several entries.

An entry is **stale** (`"stale": true`) when the act's fingerprint, or for a text-only seed its text fingerprint,
or its version differs from the one the entry was made on. It stays in the row and keeps the act open until a
later search replaces it. A later entry that is not `pending` and not stale **supersedes** an earlier one of the same
act and technique when it covers the whole act, names the same provisions, or lists the earlier issue in `replaces`;
the earlier one is dropped and named under `superseded`.

Status of a technique on an act, first that applies:

| Status | When | Open? |
|---|---|---|
| `stale` | an entry is stale | yes |
| `blocked` | every entry is blocked | yes |
| `pending` | nothing done | yes |
| `partial` | some entries done, some pending or blocked | yes |
| `limited` | done everywhere a tool or reading could; the rest `unsupported` | no, never clean |
| `unsupported` | every entry unsupported | no, never clean |
| `not_applicable` | the act holds no material of that shape | clean |
| `searched` | every entry searched (or not applicable) | clean |

Techniques: the nine of the applicable-analysis records (`semantic`, `finite_case`, `threshold_grid`, `dead_rule`,
`impossible_duty`, `definition_defect`, `gap`, `temporal_scope`, `joint_compliance`) and `amendment_regression`
(pre/post amendment lint, `docs/amendment-lint.md`; maintenance, MH-510).

**Maintenance (MH-510).** A round that changes acts makes their entries stale. `scripts/maintenance/delta.py` reads the
act's entries in `ledger.jsonl` as they were before the round and calls each `recheck` (it covers the whole act or a
provision the amendment touched) or `untouched`. The round's record rechecks only the first kind; an `untouched` entry
is restated with the same provisions for the new fingerprint, its note citing the delta report, so it supersedes the
stale one. Its `amendment_regression` entry per amended act cites the delta run in `command` (`scripts/screening/check.py`
accepts it, as it accepts `scripts/lint/amendment.py`): `searched_no_defect` with the lint counts in the note (mechanical
errors are never findings), or `unsupported` where the delta could not compare the texts.

Domains (`SUMMARY.md`) are a grouping derived from the act's directory name (`DOMAIN_RULES` in
`scripts/ledger/ledger.py`), first match wins; they are not legal metadata.

## Writing to the ledger

A session that searches writes its applicable-analysis record, then runs `python3 scripts/ledger/ledger.py` and
commits the three generated files with it. A session that changes an act (ingest, extraction, maintenance) also
rebuilds: its entries may become stale, which is the point. CI runs `ledger.py --check`, which fails when the stored
files are not what a rebuild gives. The check, like `scripts/screening/check.py`, never searches.

Use `whole_act: true` only when the entry really covers every provision (a reading of every article, a
`definitions.py` run over the act); a tool search of some schedules covers those schedules. To close a deferral,
search and list the deferring issue in `replaces`, or name the same provisions.
