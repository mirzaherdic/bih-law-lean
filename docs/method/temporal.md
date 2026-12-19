# Method: temporal scope

Part of the method (`docs/method.md`). Read when a candidate's norms may not govern at the same time (the
`temporal_scope` technique, certification of such a finding, maintenance rounds) or when changing `validity` data.

## Temporal scope

Two norms collide only on a day both govern. `BihLaw/Temporal.lean` (MH-347) says when a provision
governs; `BihLaw/TemporalPilot.lean` shows it on the FBiH credit-risk decision 100/25 and the decision it
replaced. Use it when a candidate's norms may not govern at the same time: an act and the act it
replaces, a provision with its own date of application, an amendment applied later, a transitional
clause. Two provisions of one consolidated version with the same dates need none of it.

**Generated dates (MH-368).** For an act whose `meta.json` carries `validity` (`corpus/README.md`, "Validity
dates"), do not write its dates by hand: `scripts/corpus/validity_lean.py` writes
`BihLaw/Validity/Generated/<Act>.lean` with `act S : Validity S` (the act's dates) and `groupN S` for each
`provisions` group (`groupNProvisions`, `groupNBy`), and proves that the known dates are calendar days, that
reckoned dates follow their rule (`addDays 8`), `wellFormed`, and `retroactive = false` where
`scripts/corpus/validity.py` lists no review. Import the module and use `act S` or the group whose provisions
your norm cites, as the pilot does. After changing a `validity`, run the generator and commit its output; CI runs
`--check`.

**Four dates, kept apart.** A `Validity` holds `published` (the gazette issue appeared),
`inForce` ('stupa na snagu'), `appliesFrom` ('a primjenjuje se od …', later than entry into force for
many banking decisions, or set for one article) and `ends` (the first day it no longer applies:
'danom početka primjene ove odluke prestaje da važi …'). Only `appliesFrom` and `ends` decide whether a
norm governs (`AppliesAt`); `InForceAt` is kept for the reader. Windows are half-open: on the day a
successor starts, the predecessor no longer applies. `Norm.enacted` stays the act's entry into force
(`YYYYMMDD`, for *lex posterior*); `Date.key` is the same number and `Date.lt_iff_lex` proves that
comparing it compares dates.

**Evidence, and unknown dates.** A known date carries its `Evidence`: `text` (the act's words, quoted),
`gazette` (the issue's publication day from the gazette's act list) or `reckoned` (counted by a rule the
text gives, with the `article` and `words` that give the rule: 'osmog dana od dana objavljivanja' is
`addDays 8` of the publication day, the day of publication not counted). Never invent a date: a date
not read is `Bound.unknown` (or `Ends.unknown`) with an `OpenTerm` saying which record is missing (`why`) and where it would be found (`decidedBy`).
`OpenTerm.Holds` is opaque, so no theorem can rest on an unknown date without taking it as a hypothesis;
write the gap as an `OpenTerm` definition in the module, list it in the finding's `open_terms`, and say
in `explanation` that the source history is incomplete. `Ends.unrepealed` records the check that found
no repealing act (which act lists, read when); it is the history as read, not a guarantee.

**Dating a norm.** `n.dated τ` adds one `Exception` ("not governed at the situation's date", sourced to
the article giving the dates) and changes nothing else. `τ.time` is the date that places a situation
under a version (the day of the conduct, the start of a procedure, the reporting date), as the
transitional provisions say; compare two dated norms on the same `time`. A transitional clause that
keeps a norm for some situations after its end ('postupci započeti prije … okončat će se po …') is a
`carryover` exception. A date condition on the situation itself ('izloženosti koje su restrukturirane
nakon 01.01.2018. godine') is part of the article's `scope`, not a validity bound.

**What it proves.**
- `not_genuine_of_endsBefore`: where one norm's known end is no later than the other's known start, and
  the earlier one has no carry-over clause, they are in no genuine conflict, whatever they say and
  whatever their other, unknown, dates. Reject such a candidate with this theorem (as
  `no_conflict_across_handover` in the pilot).
- `genuineAt_dated`: a genuine conflict of dated norms is one of the norms in a situation both govern at
  its date; prove a conflict with a witness whose date lies in both windows.
- `prevailsBy_dated`, `settled_dated`, `prevails_dated`, `unsettled_dated_of_rank_ne`: dating changes no
  priority rule. A bylaw that collides with its law while both govern is still a genuine conflict;
  *lex superior* still names the norm to apply without settling.
- `Window.overlaps` decides whether two known windows share a day (`overlaps_iff`; the latest start is
  the common day), and `not_overlaps_handover` checks the end day.

Certified findings were read on the version in `corpus/` at the time of reading and are not re-dated;
a later session dates a finding only when its norms' windows are in question, in its own issue.
