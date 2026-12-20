import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihVetNaknade10_1

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-vet-naknade-10-1.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede (51/11 …) čl. 10 tač. 1: the daily charge for eggs at the place of production, by the day's kilograms.

* act: Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; jurisdiction `fbih`, rank `bylaw`;
  version: 51/11 with 55/12, 5/16 and 62/21 applied (corpus/, MH-707); none of the amendments touches čl. 5-19.
* situation: A day of examination and control of eggs at the place of production (čl. 10 tač. 1), by the kilograms of eggs of the day.
* measures: kilogrami jaja u danu (kg; čl. 10 tač. 1 b: "b) od 1.001 kg do 1.500 kg 15,00 KM").
* gap domain: every day of examination of eggs at the place of production: the charge is paid daily for eggs ('plaća se dnevno naknada za: 1. Jaja:'), whatever the quantity (čl. 10: "Za veterinarsko-zdravstveni pregled i kontrolu namirnica životinjskog porijekla na mjestu proizvodnje plaća se dnevno naknada za: 1. Jaja:").
* reading: Measure: the kilograms of eggs of one day, counted in whole started kilograms, as the point itself counts them ('od 1.001 kg', 'za svaki započeti kg'); the holes a fractional kilogram would leave between 'do 1.000 kg' and 'od 1.001 kg' are not read as gaps (the bands are written in whole kilograms).
* reading: Endpoints as written: 'do' inclusive, 'od' inclusive, 'iznad' strictly above. The gazette prints d) as 'iznad 5.000 kg do 10.000 kg' after c) 'od 1.501 kg do 3.000 kg' in all three language texts of 51/11 (vet-prav5111.pdf, read in MH-714); no point names 3.001-5.000 kg.
* reading: The outcome is the rate the point fixes for the case; one charge carries one rate, so two different rates clash (Outcomes.exact). Tač. e is read as the rate for a day above 10.000 kg (per started kilogram).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihVetNaknade10_1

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
  /-- 15,00 KM -/
  | k15_00
  /-- 20,00 KM -/
  | k20_00
  /-- 30,00 KM -/
  | k30_00
  /-- 0,005 KM -/
  | k0_005
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "kilogrami jaja u danu", unit := "kg" }]

/-- čl. 10 tač. 1 a, its own conditions: "a) do 1.000 kg 10,00 KM" -/
def c10_1a : FRule Features Outcome :=
  ⟨"čl. 10 tač. 1 a", [⟨fun _ => true, (.atom (.cmp 0 .le 1000 "kg"))⟩], Outcome.k10_00⟩
def g10_1a : FRule Features Outcome := c10_1a
/-- čl. 10 tač. 1 b, its own conditions: "b) od 1.001 kg do 1.500 kg 15,00 KM" -/
def c10_1b : FRule Features Outcome :=
  ⟨"čl. 10 tač. 1 b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 1001 "kg")) (.atom (.cmp 0 .le 1500 "kg")))⟩], Outcome.k15_00⟩
def g10_1b : FRule Features Outcome := c10_1b
/-- čl. 10 tač. 1 c, its own conditions: "c) od 1.501 kg do 3.000 kg 20,00 KM" -/
def c10_1c : FRule Features Outcome :=
  ⟨"čl. 10 tač. 1 c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 1501 "kg")) (.atom (.cmp 0 .le 3000 "kg")))⟩], Outcome.k20_00⟩
def g10_1c : FRule Features Outcome := c10_1c
/-- čl. 10 tač. 1 d, its own conditions: "d) iznad 5.000 kg do 10.000 kg 30,00 KM" -/
def c10_1d : FRule Features Outcome :=
  ⟨"čl. 10 tač. 1 d", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 5000 "kg")) (.atom (.cmp 0 .le 10000 "kg")))⟩], Outcome.k30_00⟩
def g10_1d : FRule Features Outcome := c10_1d
/-- čl. 10 tač. 1 e, its own conditions: "e) za svaki započeti kg iznad 10.000 kg 0,005 KM" -/
def c10_1e : FRule Features Outcome :=
  ⟨"čl. 10 tač. 1 e", [⟨fun _ => true, (.atom (.cmp 0 .gt 10000 "kg"))⟩], Outcome.k0_005⟩
def g10_1e : FRule Features Outcome := c10_1e

def rules : List (FRule Features Outcome) :=
  [g10_1a, g10_1b, g10_1c, g10_1d, g10_1e]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every day of examination of eggs at the place of production: the charge is paid daily for eggs ('plaća se dnevno naknada za: 1. Jaja:'), whatever the quantity. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[3001]] := by decide

theorem text_reach_c10_1a : Text.g10_1a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_1b : Text.g10_1b.Holds a0 (Logic.vecFun [1001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1b.cond a0) = .found [[1001]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_1c : Text.g10_1c.Holds a0 (Logic.vecFun [1501]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1c.cond a0) = .found [[1501]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_1d : Text.g10_1d.Holds a0 (Logic.vecFun [5001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1d.cond a0) = .found [[5001]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_1e : Text.g10_1e.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1e.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihVetNaknade10_1
