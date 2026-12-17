import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Pkopip18

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/pkopip-18-2.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza čl. 18 st. 2: time standard of a full control by the amount of input VAT.

* act: Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza, Službeni glasnik BiH 68/16, 84/24; jurisdiction `state`, rank `bylaw`;
  version: the corpus rebuild of 68/16 with 84/24 applied (not an official consolidated text; 84/24 did not change čl. 18).
* situation: A full control of a taxpayer of indirect taxes, by the total input VAT ('gradivni PDV') of the periods it covers.
* measures: iznos ukupnog gradivnog PDV za periode koji su predmet kontrole (KM; čl. 18 st. 2: "Vremenski standardi neophodni za izvršenje potpunih kontrola uvjetovani su iznosom ukupnog gradivnog PDV za periode koji su predmet kontrole").
* gap domain: every full control: st. 2 makes the time standard of a full control depend on the amount of input VAT, so every amount (0 included) is in its domain (čl. 18 st. 2: "Vremenski standardi neophodni za izvršenje potpunih kontrola uvjetovani su iznosom ukupnog gradivnog PDV za periode koji su predmet kontrole").
* reading: Measure in whole KM, as written (every threshold has ,00); 'preko X' is read strictly above X (> X) and 'do X' inclusive (≤ X), so each band's lower end is the previous band's upper end: the bands meet without overlap or hole in whole KM and in fening alike.
* reading: The gazette text prints '2.000.000, 00 KM' (tač. e) and '500.000, 00 KM' (tač. e and f) with a space after the comma; they are read as 2.000.000,00 KM and 500.000,00 KM (run.py's amount pattern takes the space).
* reading: Each band fixes the time standard as 'do N radnih dana' (at most N working days). The outcome is the band's label, one value per band: two bands collide only if one amount falls in both. Whether 'do N' is a ceiling the control group may undershoot does not matter for that question.
* reading: The situation is one full control ('potpune kontrole') of a taxpayer not under permanent supervision (st. 6), whatever its other features; st. 5 (departure on objective circumstances) is outside, for every band alike.
* not modelled (unsupported): čl. 18 st. 3, "Vremenski standard iz stavka (2) ovog člana se uvećava prilikom vršenja kontrole obveznika akcize": an increase of the st. 2 standard for excise payers: the resulting standard is a sum (st. 2 band plus st. 3 band), a computed outcome; the st. 3 bands themselves are searched in pkopip-18-3.
* not modelled (unsupported): čl. 18 st. 4, "Vremenski standard se računa od datuma stvarnog početka kontrole do datuma stvarnog završetka kontrole": how the standard is counted (days between two dates): no condition or outcome of the bands.
* not modelled (unsupported): čl. 18 st. 5, "šef kontrolne grupe može odrediti vrijeme za vršenje kontrole ne pridržavajući se vremenskih standarda propisanih stavovima (2) i (3) ovog člana u slučajevima postojanja saznanja o objektivnim okolnostima": a permission to depart from every band on an open term ('objektivnim okolnostima'): it applies to all bands alike, so it can neither create nor remove a collision between two of them; not searched.
* not modelled (unsupported): čl. 18 st. 6, "Izuzetno, vremenski standardi definirani stavom (2) i (3) ovog člana neće se primjenjivati u kontrolama kod poreznih obveznika kod kojih se procjenom utvrdi da je, u određenom vremenskom periodu, potreban stalni nadzor ovlaštenog lica UIO.": an exception for every band alike (taxpayers under permanent supervision, decided by assessment): the situation type is restricted to controls outside it, for every rule.
* not modelled (unsupported): čl. 18 st. 7, "Rok za vršenje kontrole u okviru šest mjeseci može se produžiti": the extension of the control period (six months): another measure, counted in months, which run.py's evidence check does not take.
* not modelled (unsupported): čl. 18 st. 9, "Vrijeme za vršenje kontrole se određuje u skladu sa vremenskim standardima iz stava (2) i (3).": the duty that makes the bands binding when the time is set; the bands are its content (the schedule's outcomes).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Pkopip18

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

/-- the time standard (at most N working days) the band fixes. -/
inductive Outcome where
  /-- do 20 radnih dana -/
  | d20
  /-- do 15 radnih dana -/
  | d15
  /-- do 10 radnih dana -/
  | d10
  /-- do 8 radnih dana -/
  | d8
  /-- do 7 radnih dana -/
  | d7
  /-- do 6 radnih dana -/
  | d6
  /-- do 5 radnih dana -/
  | d5
  /-- do 3 radna dana -/
  | d3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos ukupnog gradivnog PDV za periode koji su predmet kontrole", unit := "KM" }]

/-- čl. 18 st. 2 tač. a, its own conditions: "za iznos gradivnog PDV preko 30.000.000,00 KM, do 20 radnih dana" -/
def c18_2_a : FRule Features Outcome :=
  ⟨"čl. 18 st. 2 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .gt 30000000 "KM"))⟩], Outcome.d20⟩
def g18_2_a : FRule Features Outcome := c18_2_a
/-- čl. 18 st. 2 tač. b, its own conditions: "za iznos gradivnog PDV preko 15.000.000,00 KM do 30.000.000,00 KM, do 15 radnih dana" -/
def c18_2_b : FRule Features Outcome :=
  ⟨"čl. 18 st. 2 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 15000000 "KM")) (.atom (.cmp 0 .le 30000000 "KM")))⟩], Outcome.d15⟩
def g18_2_b : FRule Features Outcome := c18_2_b
/-- čl. 18 st. 2 tač. c, its own conditions: "za iznos gradivnog PDV preko 7.000.000,00 KM do 15.000.000,00 KM, do 10 radnih dana" -/
def c18_2_c : FRule Features Outcome :=
  ⟨"čl. 18 st. 2 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 7000000 "KM")) (.atom (.cmp 0 .le 15000000 "KM")))⟩], Outcome.d10⟩
def g18_2_c : FRule Features Outcome := c18_2_c
/-- čl. 18 st. 2 tač. d, its own conditions: "za iznos gradivnog PDV preko 2.000.000,00 KM do 7.000.000,00 KM, do 8 radnih dana" -/
def c18_2_d : FRule Features Outcome :=
  ⟨"čl. 18 st. 2 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 2000000 "KM")) (.atom (.cmp 0 .le 7000000 "KM")))⟩], Outcome.d8⟩
def g18_2_d : FRule Features Outcome := c18_2_d
/-- čl. 18 st. 2 tač. e, its own conditions: "za iznos gradivnog PDV preko 500.000,00 KM do 2.000.000, 00 KM, do 7 radnih dana" -/
def c18_2_e : FRule Features Outcome :=
  ⟨"čl. 18 st. 2 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 500000 "KM")) (.atom (.cmp 0 .le 2000000 "KM")))⟩], Outcome.d7⟩
def g18_2_e : FRule Features Outcome := c18_2_e
/-- čl. 18 st. 2 tač. f, its own conditions: "za iznos gradivnog PDV preko 100.000,00 KM do 500.000, 00 KM, do 6 radnih dana" -/
def c18_2_f : FRule Features Outcome :=
  ⟨"čl. 18 st. 2 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 100000 "KM")) (.atom (.cmp 0 .le 500000 "KM")))⟩], Outcome.d6⟩
def g18_2_f : FRule Features Outcome := c18_2_f
/-- čl. 18 st. 2 tač. g, its own conditions: "za iznos gradivnog PDV preko 30.000,00 KM do 100.000,00 KM, do 5 radnih dana" -/
def c18_2_g : FRule Features Outcome :=
  ⟨"čl. 18 st. 2 tač. g", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 30000 "KM")) (.atom (.cmp 0 .le 100000 "KM")))⟩], Outcome.d5⟩
def g18_2_g : FRule Features Outcome := c18_2_g
/-- čl. 18 st. 2 tač. h, its own conditions: "za iznos gradivnog PDV do 30.000,00 KM, do 3 radna dana" -/
def c18_2_h : FRule Features Outcome :=
  ⟨"čl. 18 st. 2 tač. h", [⟨fun _ => true, (.atom (.cmp 0 .le 30000 "KM"))⟩], Outcome.d3⟩
def g18_2_h : FRule Features Outcome := c18_2_h

def rules : List (FRule Features Outcome) :=
  [g18_2_a, g18_2_b, g18_2_c, g18_2_d, g18_2_e, g18_2_f, g18_2_g, g18_2_h]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every full control: st. 2 makes the time standard of a full control depend on the amount of input VAT, so every amount (0 included) is in its domain. -/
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

theorem text_reach_c18_2_a : Text.g18_2_a.Holds a0 (Logic.vecFun [30000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2_a.cond a0) = .found [[30000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2_b : Text.g18_2_b.Holds a0 (Logic.vecFun [15000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2_b.cond a0) = .found [[15000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2_c : Text.g18_2_c.Holds a0 (Logic.vecFun [7000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2_c.cond a0) = .found [[7000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2_d : Text.g18_2_d.Holds a0 (Logic.vecFun [2000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2_d.cond a0) = .found [[2000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2_e : Text.g18_2_e.Holds a0 (Logic.vecFun [500001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2_e.cond a0) = .found [[500001]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2_f : Text.g18_2_f.Holds a0 (Logic.vecFun [100001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2_f.cond a0) = .found [[100001]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2_g : Text.g18_2_g.Holds a0 (Logic.vecFun [30001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2_g.cond a0) = .found [[30001]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2_h : Text.g18_2_h.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2_h.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.Pkopip18
