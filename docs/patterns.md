# Proof templates for numerical defects (MH-350)

`BihLaw/Patterns/Numeric.lean` holds reusable definitions and lemmas for the numerical shapes that recur
among the findings. A session formalizing such a candidate fills the template's slots instead of writing
the arithmetic again. The template gives the collision; `BihLaw/Defeasible.lean` still decides whether it
is genuine. A template never certifies anything by itself: the finding's module, its `GenuineConflict`
theorem and the independent cross-check (`docs/method.md`) stay as they are.

The templates were adapted from Lexifina's `Logic.Schemes.Boundary` and `Logic.Schemes.Figures`
(vendored byte-identical in `vendor/lexifina/`). `vendor/LexifinaCompat.lean` proves that the BiH bands
cover the same values as upstream's splits, and that two colliding BiH class rules give upstream's
contradiction (`docs/lexifina.md`).

## Which shapes, and the findings they come from

| Shape | Template | Defect? | Findings with this shape |
|---|---|---|---|
| Classes of a measure, each fixing one amount; both take the threshold ("do x" and "od x") | `ClassRule`, `Band.closed_split_overlap`, `ClassRule.collide` | yes, at the threshold, if the amounts differ | BIH-0075; BIH-0124 is the same split between a permission ("do 30.000 KM") and a fined act ("u istom ili većem iznosu"): `Band.closed_split_overlap` for the scopes, the clash by hand |
| Classes where neither takes the threshold ("manja od x", "veća od x") | `Band.strict_split_gap` | a hole, not a conflict; a `gap` candidate only on the terms of `docs/method/defects.md` "Defects other than conflicts" (the act expressly governs the domain, no subsidiary rule gives an outcome), candidate only | none yet |
| Classes "do x" / "od x+1" in a finer unit than the figures | `Band.gap_between` | a hole in the finer unit; whether the measure takes that unit is a reading | ZJN čl. 108 st. 1 in fening (`BihLaw/Patterns/Bih0075.lean`); no finding |
| Repaired splits: "manja od x" / "od x", or "do x" / "od x+1" in the measure's unit | `Band.halfOpen_disjoint`, `Band.adjacent_disjoint`, `…_cover` | no: disjoint and no hole | controls |
| Two exact values for one quantity (fixed or computed per situation) | `exactly`, `clash_exactly` (`fixes_conflict` for `Duty`) | yes, if both govern one situation and the values differ there | BIH-0049, BIH-0109, BIH-0116; BIH-0015 (settled by specialis) |
| A floor above a ceiling | `atLeast`, `atMost`, `clash_atLeast_atMost` | yes, where the floor exceeds the ceiling | BIH-0057, BIH-0036; BIH-0065 (settled by specialis) |
| A floor at or below a ceiling | `not_clash_atLeast_atMost` | no | controls |
| Two ceilings (two maximum deadlines or amounts), or two floors | `not_clash_atMost_atMost`, `not_clash_atLeast_atLeast` | **never** a conflict between duties: the stricter meets both | BIH-0133, BIH-0134 (rejected) |
| Two ranges (fines "od … do …") | `within`, `clash_within_iff` | only if disjoint | BIH-0018 (rejected; overlapping ranges) |
| A permitted period longer than a required one, in the same unit | `mayUpTo`, `atMost`, `clash_mayUpTo_atMost` | yes: the last permitted days are late under the other | BIH-0045 (one year against 30 days); BIH-0046 is this shape across working and calendar days, which the templates do not support (see Units) |

Not numerical: `BihLaw/Patterns/HouseRules.lean` (MH-3682), a prison's house rules against the FBiH law on the execution of sanctions: the sources, `genuine`, `law_prevails`, and the
control `not_genuine_if_left` (the law leaves the question to the house rules). Used by BIH-4228 to 4232. For the prison in Zenica
(MH-3685: BIH-4243, 4244, 4246): `zenica`, and `not_genuine_if_left_to` with `leftTo <act>`.

Shapes left for later issues: percentages of a base that itself varies, fractional floors ("jedna trećina
… za svaku godinu", BIH-0057 keeps its own arithmetic), sums of parts against a whole (MH-352: `BihLaw/Patterns/Shares.lean`, `docs/collective.md`), date
arithmetic and calendars (MH-347), searching a whole schedule for overlaps and holes (MH-351).

## Filling a `ClassRule`

```lean
def classF : ClassRule Appeal .fening .fening :=
  { source := lawSource "čl. 108 st. 1 tač. f"       -- act, gazette, article as read in corpus/
    conditions := fun a => …                          -- every other condition of the article (default: none)
    measure := fun a => ⟨a.value⟩                     -- the quantity the class is about
    band := { lower := .atLeast (km 800001), upper := .atMost (km 9000000) }  -- the ends as worded
    exceptions := [unknownValue]                      -- carve-outs written elsewhere, with their Source
    outcome := km 11250 }                             -- the value fixed
```

| Slot | What goes in it | Cite |
|---|---|---|
| `source` | the `Source` of the article (exact act title, gazette numbers of the version read, article, paragraph, point) | as for any `Norm` |
| `conditions` | every condition of the article other than the band, with the definitions and scope articles it relies on | quote them in the doc comment above the rule |
| `measure` | the quantity compared with the class bounds, read from the situation | the words naming it ("procijenjena vrijednost nabavke") |
| `band` | `Lower`: `.none`, `.atLeast x` ("od x", "jednaka ili veća od x", "najmanje x"), `.above x` ("veća od x", "preko x"); `Upper`: `.none`, `.atMost x` ("najviše x", "do x" read inclusive), `.below x` ("manja od x") | quote the bound verbatim; say how "do" is read and why |
| `exceptions` | `Exception`s from other provisions ('osim ako', 'izuzetno'); never folded into `conditions` | each with its own `Source` and quote |
| `outcome` | the fixed value, in the unit of the conduct | the operative words ("u iznosu od 11.250,00 KM") |
| `enacted` | `YYYYMMDD` the act entered into force, when *posterior* could matter | from `meta.json`, never guessed |

`ClassRule.toNorm` turns it into a `Norm` with no priority clause; set `yields`/`overrides` on the result
only from a clause you read and quote.

For floors, ceilings and ranges write the `Norm` directly with `deontic := atLeast lo` (or `atMost`,
`within`, `exactly`, `mayUpTo`), where `lo : S → Qty u` may depend on the situation.

## Units

A quantity is `Qty u`, a whole number of the unit `u : QUnit`:

| Unit | Use | Helper |
|---|---|---|
| `fening` | money: 1/100 KM, so every printed amount ("800.001,00 KM") is exact | `km 800001`, `km 0 50` |
| `calendarDay` | "u roku od 15 dana" | `days 15` |
| `workingDay` | "osam radnih dana" | `workingDays 8` |
| `month`, `year` | periods counted in months or years | `⟨n⟩` |
| `basisPoint` | percentages in 0,01 % ("0,50 %" is 50) | `pct 0 50` |
| `count` | persons, companies, items | `⟨n⟩` |

Units are part of the type: `workingDays 8 ≤ days 15` does not compile
(`scripts/audit/fixtures/PatternUnitMismatch.lean`). Working days and calendar days cannot be compared
without a calendar (holidays, the day the period starts), which is not modelled; such a pair is not
supported by these templates and stays a candidate with the doubt written down. A clash proved in a finer
unit holds in a coarser one (no value at all meets both), but a hole found in a finer unit (50 000,50 KM
between "do 50.000,00" and "od 50.001,00") depends on whether the measure can take that value, which is a
reading of the article: write it down, do not record it as a defect on the template's word alone.

## Controls every new use needs

A template applied to real articles must come with what would make the result false:

- a situation only under each norm (the conditions cross), or a proof that the scopes are the same;
- the exception that removes the case (`not_genuine_of_defeated`), when the act has one;
- the priority reading: one act (`genuine_of_one_act`, `genuine_of_one_act_same_scope`), ranks
  (`unsettled_of_rank_ne`), or a *specialis* the template must **not** call genuine
  (`settled_specialis_within_act`, `BihLaw/Patterns/Tests.lean` §5).

`BihLaw/Patterns/Tests.lean` (fictional) has a positive and a repaired or settled control for every
shape above. `BihLaw/Patterns/Bih0075.lean` applies the template to ZJN čl. 108 st. 1 a–g, proves it
reproduces the first formalization of BIH-0075 (same conditions, same exception) and the same
`GenuineConflict`, and that f/g at 9 000 000,00 KM is the schedule's only overlap.
