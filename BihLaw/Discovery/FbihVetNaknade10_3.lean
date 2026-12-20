import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihVetNaknade10_3

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-vet-naknade-10-3.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede (51/11 …) čl. 10 tač. 3: the daily charge per tonne for milk products (ice cream) at the place of production, by the day's tonnage.

* act: Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; jurisdiction `fbih`, rank `bylaw`;
  version: 51/11 with 55/12, 5/16 and 62/21 applied (corpus/, MH-707); none of the amendments touches čl. 5-19.
* situation: A day of examination and control of milk products (ice cream) at the place of production (čl. 10 tač. 3), by the tonnes of the day.
* measures: tone proizvoda od mlijeka u danu (tona; čl. 10 tač. 3 a: "a) do 3 t 10,00 KM").
* gap domain: every day of examination of milk products at the place of production ('3. Proizvodi od mlijeka (sladoled) po toni:') (čl. 10: "Za veterinarsko-zdravstveni pregled i kontrolu namirnica životinjskog porijekla na mjestu proizvodnje plaća se dnevno naknada za:").
* reading: Measure: the tonnes of milk products of one day in whole tonnes (the rate is 'po toni'); 'do 3 t' and 'preko 3 t' meet at 3 t, so a tonnage that is not whole adds no case.
* reading: 'do N' and 'od N' are read inclusively, as the method reads 'do' and 'od' (BIH-0270, BIH-0601), 'iznad'/'preko' strictly; where one band ends 'do N' and the next begins 'od N' both include N, and whether the drafter meant the lower band to stop below N is a reading the text does not settle.
* reading: The outcome is the rate the point fixes for the case; one charge carries one rate, so two different rates clash (Outcomes.exact).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihVetNaknade10_3

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the charge the rule fixes for the case. -/
inductive Outcome where
  /-- 10,00 KM -/
  | k10_00
  /-- 6,00 KM -/
  | k6_00
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "tone proizvoda od mlijeka u danu", unit := "tona" }]

/-- čl. 10 tač. 3 a, its own conditions: "a) do 3 t 10,00 KM" -/
def c10_3a : FRule Features Outcome :=
  ⟨"čl. 10 tač. 3 a", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "tona"))⟩], Outcome.k10_00⟩
def g10_3a : FRule Features Outcome := c10_3a
/-- čl. 10 tač. 3 b, its own conditions: "b) preko 3 t 6,00 KM" -/
def c10_3b : FRule Features Outcome :=
  ⟨"čl. 10 tač. 3 b", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "tona"))⟩], Outcome.k6_00⟩
def g10_3b : FRule Features Outcome := c10_3b

def rules : List (FRule Features Outcome) :=
  [g10_3a, g10_3b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every day of examination of milk products at the place of production ('3. Proizvodi od mlijeka (sladoled) po toni:'). -/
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

theorem text_reach_c10_3a : Text.g10_3a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_3a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_3b : Text.g10_3b.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_3b.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihVetNaknade10_3
