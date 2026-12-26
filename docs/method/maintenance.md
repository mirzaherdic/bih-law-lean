# Method: maintenance rounds

Part of the method (`docs/method.md`). Read for every maintenance issue, with `temporal.md`, `mechanical-errors.md`
and `corpus/MAINTENANCE.md`.

## Procedure: maintenance

Rounds are not recurring (MH-2298): one runs only when the owner files it.

Check the gazettes, apply the amendments, record their dates in `validity`, then run `scripts/maintenance/delta.py`
once for the round and do its actions (below; `corpus/MAINTENANCE.md`). One consolidated report; no issue per act.

## Maintenance: amendments

Since MH-510 (Lexifina rollout 5) every maintenance round (phase 6 of `docs/roadmap.md`, `corpus/MAINTENANCE.md`)
runs the temporal and amendment checks on what it re-ingested, in one step and one report, without issues per act:

```bash
python3 scripts/maintenance/delta.py --issue MH-123 --md documentation/maintenance/mh-123.md \
    --json documentation/maintenance/mh-123.json --lean BihLaw/Maintenance/Mh123.lean --strict
```

It compares every act whose text in `corpus/` changed since the round began (the merge-base with `origin/main`, or
`--since REV`) with the act as it was, and reuses the existing tools, no new parser:

- **The amendment**, as data: the new edits of `scripts/corpus/amendments/` must turn the text before into the text now
  (`amend.apply`, each edit exactly as written: *validated*). A text fetched again as a consolidation is compared as
  article edits read off the two texts; a change that cannot be written so (an article removed or moved, a title
  changed) is `unsupported` and read by hand, never filled in. Affected provisions are listed per edit as `čl. N`,
  `čl. N st. M` or `čl. N st. M tač. x`, changed, inserted, replaced, deleted or repealed.
- **Dates**: each new amending act needs its `provisions` group in `meta.json` `validity` (corpus/README.md "Validity
  dates") listing the provisions it changed or inserted, with each date known with evidence or `unknown` with
  `decided_by`. An act with no `validity` gets one (its own dates may be unknown). Unknown dates stay unknown; the
  report does not infer them. Then `scripts/corpus/validity_lean.py` regenerates the Lean modules.
- **Pre/post lint** (`scripts/lint/amendment.py`, `mechanical-errors.md`): defects the amendment introduced (stale where
  it did not edit the citing text), resolved and kept; shifted references; renumbering clauses against the text.
  New errors of the amended text are recorded with `scripts/lint/run.py --issue` as usual; a `shifted_ref` is a review
  aid, not an entry.
- **Findings** that cite the act: their citations mapped through the renumbering, and for each pair of norms one of
  which the amendment touched, the windows compared only where they can overlap: `overlap from D`, `no common day`
  (`not_genuine_of_endsBefore` may reject the candidate after reading for a carry-over clause), or `unknown` naming the
  unknown bound. A deleted provision's last wording ends when its deleting act applies from. `--lean` states each
  comparison with known dates as a theorem about `Window.overlaps` (`BihLaw/Maintenance/`, `decide`).
- **Norms and coverage**: the norms of the affected provisions are re-extracted, `coverage.py` run again.
- **Ledger**: the act's entries before the round are `recheck` (whole act, or an affected provision) or `untouched`.
  The round's applicable-analysis record (`documentation/screening/<issue>.json`) has an `amendment_regression`
  entry per amended act (`command`: the delta run) and rechecks only the `recheck` entries; an `untouched` entry is
  restated for the new fingerprint with the same provisions, its note citing the report. Then `ledger.py` rebuilds.

Rules: the report changes nothing itself. A finding an amendment resolved becomes `rejected` ("resolved by …") after
reading; a certified finding whose provisions changed keeps its certification for the wording it was proved on and is
re-read; a changed conflict goes through the usual certify batch and the blind cross-check, never certified by
maintenance alone. Bills and drafts stay in `scripts/lint/drafts/` (linted with `amendment.py --edits`, "Drafts" in
`docs/amendment-lint.md`) and never enter `corpus/`, the report or a finding. The round commits the report under
`documentation/maintenance/` and closes with `--strict` passing: every action of kind `record` done. The fixture
(`scripts/maintenance/fixtures/`, `test_delta.py`, `BihLaw/Maintenance/Fixture.lean`) shows each case: a resolved and
two introduced defects, a renumbered citation, an overlap, a handover with no common day and an unknown date.
