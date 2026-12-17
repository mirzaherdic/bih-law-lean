import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Pkopip18s3

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/pkopip-18-3.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza čl. 18 st. 3: increase of the time standard for an excise payer by the amount of excise declared.

* act: Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza, Službeni glasnik BiH 68/16, 84/24; jurisdiction `state`, rank `bylaw`;
  version: the corpus rebuild of 68/16 with 84/24 applied (not an official consolidated text; 84/24 did not change čl. 18).
* situation: A control of an excise payer, by the amount of excise declared for the periods it covers.
* measures: iznos prijavljene akcize (KM; čl. 18 st. 3 tač. a: "za iznos prijavljene akcize preko 5.000.000,00 KM").
* gap domain: every control of an excise payer: st. 3 increases the standard 'prilikom vršenja kontrole obveznika akcize', for every amount of excise declared (0 included) (čl. 18 st. 3: "Vremenski standard iz stavka (2) ovog člana se uvećava prilikom vršenja kontrole obveznika akcize za periode koji su predmet kontrole").
* reading: Measure in whole KM, as written; 'preko X' strictly above X, 'do X' inclusive: the three bands meet without overlap or hole.
* reading: 'do 3 radnih dana' (tač. c, so printed) is the label of the lowest band.
* reading: Only the increase is searched here; the resulting standard (st. 2 band plus this increase) is a sum, which the grid does not take (pkopip-18-2 lists st. 3 as unsupported for that reason).
* not modelled (unsupported): čl. 18 st. 4, "Vremenski standard se računa od datuma stvarnog početka kontrole do datuma stvarnog završetka kontrole": how the standard is counted (days between two dates): no condition or outcome of the bands.
* not modelled (unsupported): čl. 18 st. 5, "šef kontrolne grupe može odrediti vrijeme za vršenje kontrole ne pridržavajući se vremenskih standarda propisanih stavovima (2) i (3) ovog člana u slučajevima postojanja saznanja o objektivnim okolnostima": a permission to depart from every band on an open term ('objektivnim okolnostima'): it applies to all bands alike, so it can neither create nor remove a collision between two of them; not searched.
* not modelled (unsupported): čl. 18 st. 6, "Izuzetno, vremenski standardi definirani stavom (2) i (3) ovog člana neće se primjenjivati u kontrolama kod poreznih obveznika kod kojih se procjenom utvrdi da je, u određenom vremenskom periodu, potreban stalni nadzor ovlaštenog lica UIO.": an exception for every band alike (taxpayers under permanent supervision, decided by assessment): the situation type is restricted to controls outside it, for every rule.
* not modelled (unsupported): čl. 18 st. 7, "Rok za vršenje kontrole u okviru šest mjeseci može se produžiti": the extension of the control period (six months): another measure, counted in months, which run.py's evidence check does not take.
* not modelled (unsupported): čl. 18 st. 9, "Vrijeme za vršenje kontrole se određuje u skladu sa vremenskim standardima iz stava (2) i (3).": the duty that makes the bands binding when the time is set; the bands are its content (the schedule's outcomes).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Pkopip18s3

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza (Službeni glasnik BiH 68/16, 84/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza",
    gazette := "Službeni glasnik BiH 68/16, 84/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the increase of the st. 2 standard (at most N working days) the band fixes. -/
inductive Outcome where
  /-- do 7 radnih dana -/
  | d7
  /-- do 5 radnih dana -/
  | d5
  /-- do 3 radnih dana -/
  | d3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos prijavljene akcize", unit := "KM" }]

/-- čl. 18 st. 3 tač. a, its own conditions: "za iznos prijavljene akcize preko 5.000.000,00 KM, do 7 radnih dana" -/
def c18_3_a : FRule Features Outcome :=
  ⟨"čl. 18 st. 3 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .gt 5000000 "KM"))⟩], Outcome.d7⟩
def g18_3_a : FRule Features Outcome := c18_3_a
/-- čl. 18 st. 3 tač. b, its own conditions: "za iznos prijavljene akcize preko 1.000.000,00 KM do 5.000.000,00 KM, do 5 radnih dana" -/
def c18_3_b : FRule Features Outcome :=
  ⟨"čl. 18 st. 3 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 1000000 "KM")) (.atom (.cmp 0 .le 5000000 "KM")))⟩], Outcome.d5⟩
def g18_3_b : FRule Features Outcome := c18_3_b
/-- čl. 18 st. 3 tač. c, its own conditions: "za iznos prijavljene akcize do 1.000.000,00 KM, do 3 radnih dana" -/
def c18_3_c : FRule Features Outcome :=
  ⟨"čl. 18 st. 3 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .le 1000000 "KM"))⟩], Outcome.d3⟩
def g18_3_c : FRule Features Outcome := c18_3_c

def rules : List (FRule Features Outcome) :=
  [g18_3_a, g18_3_b, g18_3_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every control of an excise payer: st. 3 increases the standard 'prilikom vršenja kontrole obveznika akcize', for every amount of excise declared (0 included). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c18_3_a : Text.g18_3_a.Holds a0 (Logic.vecFun [5000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_3_a.cond a0) = .found [[5000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_3_b : Text.g18_3_b.Holds a0 (Logic.vecFun [1000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_3_b.cond a0) = .found [[1000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_3_c : Text.g18_3_c.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_3_c.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.Pkopip18s3
