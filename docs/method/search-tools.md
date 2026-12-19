# Method: finite-case, joint-compliance and threshold-grid search

Part of the method (`docs/method.md`). Read when a candidate search, bulk run or certification uses
`BihLaw/Search.lean`, `BihLaw/Collective.lean` or `BihLaw/Threshold.lean`. These subsections belonged to
"Exceptions, priority rules and open terms" (now in `formalizing.md`); schedules written as data are in `discovery.md`.

## Search tools

**Finite-case search (MH-348).** Where the situations a group of norms distinguishes can be listed
(yes/no features, a few categories), `BihLaw/Search.lean` (on Lexifina's `Logic.Kernel.Search`,
`docs/lexifina.md`) searches them for overlaps (two norms govern a situation and fix different values),
situations of an explicitly given domain no norm governs, and norms no situation reaches. Norms enter as
`FixingNorm`: a `Norm` that fixes one value, with a `Bool` test proved equal to `Norm.applies`, so
exceptions are applied before the search. Rules for using it:

- Every entry is sound on any list (`collide_of_mem`, `sound`, `uncovered_sound`). An empty result, or
  a norm listed as unreachable, proves something only over an `Enumeration` (a list with a proof that it
  holds every situation: `noCollision_iff`, `covered_iff`, `unreachable_iff`). Never present a search
  over a sample as exhaustive.
- A search entry is a `Candidate` (a raw `Collide`), not a finding. Certification still proves
  `GenuineConflict` with `¬ Settled` both ways (`Candidate.genuine`); a pair settled by specialis,
  posterior or an express clause has no genuine conflict anywhere (`not_genuineConflict_of_settled`).
  A collision only `superior` decides stays genuine (subordinate illegality). The cross-check is unchanged.
- Whether the situation type, the tests and the values say what the articles say is checked as for any
  formal norm; a search result is never a legal conclusion by itself. `FixingNorm` covers value-fixing
  duties; `MixedNorm` (MH-369) also takes permissions that allow one value (a permission clashes with a
  duty where the values differ, never with another permission). Duties with several lawful conducts are
  formalized by hand.
- `unreachable` lists norms that govern no situation, **exceptions included** (`Norm.applies`). That is
  not the `dead_rule` defect kind (`defects.md`: `∀ s, ¬ n.scope s`, the article's own
  conditions); a norm that only its exceptions empty out is not a `dead_rule`.

`BihLaw/SearchDemo.lean` shows each case on fictional norms, including a sample that skips a situation
and so misses a collision and wrongly lists a norm as unreachable.

**Joint compliance (MH-352, experimental).** Some duties can each be met in pairs but not all together
(three rules each giving at least 40 % of one fund). `BihLaw/Collective.lean` defines this
(`GenuineJointConflictAt`, `BeyondPairwise`) and proves that for two duties it is exactly
`GenuineConflictAt`. `BihLaw/Patterns/Shares.lean` decides floors on the parts of one whole with one sum.
`docs/collective.md` gives the controls and decisions. Its corpus pilot (MH-364,
`BihLaw/Collective/Composition.lean`) found the composition rules of university senates and of the FBiH and
RS Governments jointly compliable. There is no finding kind for a joint conflict yet:
do not record one as a `duty_conflict` of two of its norms, and do not give it a `BIH-` id; report it as
`docs/collective.md` ("Recording") says.

**Threshold-grid search (MH-351).** Where norms sort cases by amounts, dates or counts compared with
constant thresholds (a fee by the value of the claim, a deadline by the number of employees),
`BihLaw/Threshold.lean` (on Lexifina's `Logic.Kernel.Measure`/`Grid`, `docs/lexifina.md`) decides overlaps
and gaps for **every** value by searching a finite grid: per measure, `0` and the thresholds named for it.
Rules for using it:

- Write each condition in the surface grammar `Condition` with the endpoint as the text gives it (`lt`
  "below/manje od", `le` "up to/do", `gt` "above/više od", `ge` "from/od … i više", `eq`) and the threshold's
  unit; `Condition.eval_compile` proves the compiled form means exactly that. Pick an exact whole unit
  (fening, not KM with decimals; calendar day or working day, never one for the other) and say which in
  the measure's `unit`. "Do 1.000 KM" inclusive or not is a reading of the article: quote it.
- A date is a measure in days counted from a fixed epoch (unit e.g. "day since 1.1.2000"), not a `YYYYMMDD`
  number (`BihLaw.Temporal`'s `Date` is for validity windows, not for the grid): `le`/`gt` move the endpoint by one unit, and the day after 20250131 is not 20250132. Counting
  days between dates is the formalizer's work, done once and stated; date arithmetic inside a condition
  ("15 days from service") is `computed`.
- The checks answer `unsupported` (no result) for a measure compared with another measure, a computed
  value or outcome (a percentage, a date plus some days), an open term, a measure that is not whole and
  non-negative (`Scale.dense`, `.signed`), a threshold in another unit than its measure, an undeclared
  measure. Never "fix" such a case by inventing a threshold; formalize it by hand or leave it. One computed
  outcome is taken (MH-387): an upper bound that is a share of a measure ('neće preći 1,5% procijenjene
  vrijednosti ugovora'), as `SBound` with `Lim.share m p q` (rounded down to whole units, which is exact for a
  ceiling: `Lim.share_exact`). Its clash with another bound is a threshold condition (`clashSC`, proved equal
  to the clash at every value by `clashSC_iff`; `share_lt_iff` gives the derived threshold), so the grid of the
  probe holds the derived thresholds and stays exact. Two shares of **one** measure are compared exactly by a
  finite case split (MH-394, `Lim.lt2`/`shareLtShare`: `⌊x·p/q⌋ < ⌊x·p'/q'⌋` never holds for `p/q ≥ p'/q'`, and
  otherwise holds for every `x ≥ ⌈q·q'/(p'q − pq')⌉` and, below that, at the values listed by computation; it is
  not one threshold, `ShareDemo.not_one_threshold`); shares of two different measures stay `unsupported`.
- `none` is verified for every value (`checkOverlaps_none`, `checkGaps_none`); `found` lists concrete
  counterexamples, each proved real (`checkOverlaps_found`, `checkGaps_found`); `tooLarge` means the grid
  (computed before it is built) exceeds the bound (default 100 000 points) and nothing was searched.
- A gap is always relative to the domain passed to `checkGaps`; state that domain from the act's scope
  article, never "all values" by default (`defects` kind `gap`, `defects.md`).
- Outcomes clash only if no conduct honours both (`Outcomes.exact` for fixed values, `Outcomes.bounds` for
  "at most"/"at least" limits, `Outcomes.oneOf` for "one of these procedures"): two compatible bounds, or two
  lists with a common member, are no conflict.
- For BiH norms use `ThresholdNorm` (its `when` is the article's conditions minus its exceptions, proved
  equal to `Norm.applies`). A grid entry is a `Collide` (`collide_of_found`) and so only a `Candidate`:
  certification still proves `GenuineConflict` with `¬ Settled` both ways, and the cross-check is unchanged.
- Permissions (MH-369): a mixed list of duties (`ThresholdNorm.toMixed`) and permissions (`PermissionNorm`)
  goes through `mixedSchedule` on `PermOutcomes` (`.exact`, `.bounds`, `.oneOf` for sets of conducts, lawful by
  membership, MH-383); a permission clashes with a duty
  where it allows conduct the duty does not make lawful, never with another permission
  (`PermOutcomes.clashS_iff`); `MixedThresholdNorm.collide_of_found`/`noCollision` as above. A permission
  read *a contrario* from a prohibition ('ne smije … ako prelazi') is a reading: put it in the citation
  (`"čl. 41 st. 1 (a contrario)"`) and quote the article. Its exceptions are `Exception`s; a yes/no
  exception enters the grid as a 0/1 measure that `when` excludes. The grid cannot tell a missing
  exception: a yes/no measure no rule names has only the grid value 0, so leaving the exception out
  gives the same answer (`BihLaw/Benchmark/Bih0124.lean`, `withoutExceptions`). Read the exceptions
  article by article.

`BihLaw/ThresholdDemo.lean` shows each case on fictional schedules; `scripts/audit/test_threshold.py`
checks that a "no overlap"/"no gap" proof does not compile on the defective schedules.
