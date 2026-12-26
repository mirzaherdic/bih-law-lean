import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo947

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-947.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 947: insurance for the death of a minor, by age.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text to 57/89 (ekavian edition of a Serbian Government body) with FBiH 29/03 and 42/11; the articles RBiH 2/92 and 13/93 or SRJ 31/93 reworded are left out of the corpus.
* situation: Insurance for the death of a third person who is a minor with no other limit on legal capacity, by age.
* measures: starost trećeg lica (godina; čl. 947 st. 1: "Ništavo je osiguranje za slučaj smrti trećeg lica mlađeg od četrnaest godina").
* gap domain: every age of a third person whose death is insured (čl. 947 st. 2: "Za punovažnost osiguranja za slučaj smrti trećeg lica starijeg od četrnaest godina potrebna je pismena saglasnost njegovog zakonskog zastupnika").
* reading: Age is counted in completed years, so the point 14 stands for the whole fifteenth year of life. In ordinary use a person is older than fourteen from the day after the fourteenth birthday, so the gap the grid shows at 14 is at most that one day: an effect of the unit, not a defect.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo947

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- whether the insurance can be valid. -/
inductive Outcome where
  /-- Ništavo je -/
  | void
  /-- potrebna je pismena saglasnost -/
  | consent
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "starost trećeg lica", unit := "godina" }]

/-- čl. 947 st. 1, its own conditions: "Ništavo je osiguranje za slučaj smrti trećeg lica mlađeg od četrnaest godina" -/
def c947_1 : FRule Features Outcome :=
  ⟨"čl. 947 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 14 "godina"))⟩], Outcome.void⟩
def g947_1 : FRule Features Outcome := c947_1
/-- čl. 947 st. 2, its own conditions: "Za punovažnost osiguranja za slučaj smrti trećeg lica starijeg od četrnaest godina potrebna je pismena saglasnost njegovog zakonskog zastupnika" -/
def c947_2 : FRule Features Outcome :=
  ⟨"čl. 947 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 14 "godina"))⟩], Outcome.consent⟩
def g947_2 : FRule Features Outcome := c947_2

def rules : List (FRule Features Outcome) :=
  [g947_1, g947_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every age of a third person whose death is insured. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[14]] := by decide

theorem text_reach_c947_1 : Text.g947_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g947_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c947_2 : Text.g947_2.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g947_2.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZoo947
