import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsUms54

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-ums-54.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton Sarajevo decree on medical devices čl. 54 st. 2 a and 57 st. 1, 2: means of measuring blood sugar for an insured person on insulin, by age, therapy and type.

* act: Uredba o obimu, uslovima i načinu ostvarivanja prava osiguranih lica Kantona Sarajevo na medicinska sredstva, Službene novine Kantona Sarajevo 22/20, 30/21, 42/22, 48/22, 21/23, 1/24, 39/26; jurisdiction `canton-sarajevo`, rank `bylaw`;
  version: 22/20 with the six amendments to 39/26 applied (corpus/).
* situation: An insured person with diabetes who takes insulin, by whether they are over 18, on intensified therapy, and have type 1.
* measures: .
* feature `adult` (yes/no): u dobi iznad 18 godina (čl. 54 st. 2 tač. a: "osigurano lice u dobi iznad 18 godina koje prima insulin").
* feature `intensified` (yes/no): na intenziviranoj terapiji insulinom (čl. 57 st. 1: "na intenziviranoj terapiji insulinom").
* feature `type1` (yes/no): šećerna bolest tip 1 (čl. 57 st. 2: "oboljelom od šećerne bolesti tip 1").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* gap domain: every insured person with diabetes on insulin (čl. 54 st. 1: "Osiguranom licu oboljelom od šećerne bolesti na terapiji insulinom").
* reading: Tač. a names one, two, three and more insulin doses a day; every number of doses gives strips, so the number is left out.
* reading: Čl. 54 st. 1 grants strips 'u skladu sa Listom' and is the domain, not a rule: the List (E 5 row 4) has them only for persons over 18.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsUms54

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Uredba o obimu, uslovima i načinu ostvarivanja prava osiguranih lica Kantona Sarajevo na medicinska sredstva (Službene novine Kantona Sarajevo 22/20, 30/21, 42/22, 48/22, 21/23, 1/24, 39/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw, act := "Uredba o obimu, uslovima i načinu ostvarivanja prava osiguranih lica Kantona Sarajevo na medicinska sredstva",
    gazette := "Službene novine Kantona Sarajevo 22/20, 30/21, 42/22, 48/22, 21/23, 1/24, 39/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- u dobi iznad 18 godina (čl. 54 st. 2 tač. a: "osigurano lice u dobi iznad 18 godina koje prima insulin") -/
  adult : Bool
  /-- na intenziviranoj terapiji insulinom (čl. 57 st. 1: "na intenziviranoj terapiji insulinom") -/
  intensified : Bool
  /-- šećerna bolest tip 1 (čl. 57 st. 2: "oboljelom od šećerne bolesti tip 1") -/
  type1 : Bool
  deriving DecidableEq, Repr

/-- adult = false, intensified = false, type1 = false -/
def a0 : Features := ⟨false, false, false⟩
/-- adult = false, intensified = false, type1 = true -/
def a1 : Features := ⟨false, false, true⟩
/-- adult = false, intensified = true, type1 = false -/
def a2 : Features := ⟨false, true, false⟩
/-- adult = false, intensified = true, type1 = true -/
def a3 : Features := ⟨false, true, true⟩
/-- adult = true, intensified = false, type1 = false -/
def a4 : Features := ⟨true, false, false⟩
/-- adult = true, intensified = false, type1 = true -/
def a5 : Features := ⟨true, false, true⟩
/-- adult = true, intensified = true, type1 = false -/
def a6 : Features := ⟨true, true, false⟩
/-- adult = true, intensified = true, type1 = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- what the insured person gets to measure blood sugar. -/
inductive Outcome where
  /-- dijagnostičke trake -/
  | strips
  /-- aparat za kontinuirano mjerenje -/
  | sensor
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 54 st. 2 tač. a, its own conditions: "osigurano lice u dobi iznad 18 godina koje prima insulin jednom dnevno ostvaruje pravo na jednu traku dnevno" -/
def c54_2_a : FRule Features Outcome :=
  ⟨"čl. 54 st. 2 tač. a", [⟨fun f => decide (f.adult = true), .always⟩], Outcome.strips⟩
def g54_2_a : FRule Features Outcome := c54_2_a
/-- čl. 57 st. 1, its own conditions: "Osiguranom licu oboljelom od šećerne bolesti na intenziviranoj terapiji insulinom u dobi do 18 godina odobrava se aparat za kontinuirano mjerenje šećera u krvi" -/
def c57_1 : FRule Features Outcome :=
  ⟨"čl. 57 st. 1", [⟨fun f => decide (f.adult = false) && decide (f.intensified = true), .always⟩], Outcome.sensor⟩
def g57_1 : FRule Features Outcome := c57_1
/-- čl. 57 st. 2, its own conditions: "Osiguranom licu oboljelom od šećerne bolesti tip 1 na intenziviranoj terapiji insulinom u dobi iznad 18 godina, odobrava se aparat za kontinuirano mjerenje šećera u krvi" -/
def c57_2 : FRule Features Outcome :=
  ⟨"čl. 57 st. 2", [⟨fun f => decide (f.adult = true) && decide (f.intensified = true) && decide (f.type1 = true), .always⟩], Outcome.sensor⟩
def g57_2 : FRule Features Outcome := c57_2

def rules : List (FRule Features Outcome) :=
  [g54_2_a, g57_1, g57_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every insured person with diabetes on insulin. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 54 st. 2 tač. a", "čl. 57 st. 2"),
      ([], "čl. 57 st. 2", "čl. 54 st. 2 tač. a")] := by decide

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[]] := by decide

/-- Text, a1: values of the domain with no outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .found [[]] := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

theorem text_reach_c54_2_a : Text.g54_2_a.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g54_2_a.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c57_1 : Text.g57_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g57_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c57_2 : Text.g57_2.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g57_2.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An insured person with diabetes who takes insulin, by whether they are over 18, on intensified therapy, and have type 1. -/
structure InsulinPatient where
  /-- u dobi iznad 18 godina -/
  adult : Bool
  /-- na intenziviranoj terapiji insulinom -/
  intensified : Bool
  /-- šećerna bolest tip 1 -/
  type1 : Bool
  deriving DecidableEq, Repr

/-- The measures of a `InsulinPatient`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading InsulinPatient where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `InsulinPatient`. -/
def feat (s : InsulinPatient) : Features := ⟨s.adult, s.intensified, s.type1⟩

/-- čl. 54 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c54_2_a : Norm InsulinPatient Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 54 st. 2 tač. a") Text.c54_2_a []

/-- čl. 57 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c57_2 : Norm InsulinPatient Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 57 st. 2") Text.c57_2 []

theorem collide_c54_2_a_c57_2 : Collide n_c54_2_a n_c57_2 ⟨true, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 57 st. 2 is strictly narrower than čl. 54 st. 2 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c54_2_a_c57_2 : Settled n_c57_2 n_c54_2_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c54_2_a_c57_2 : ¬ GenuineConflict n_c54_2_a n_c57_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c54_2_a_c57_2)

end BihLaw.Discovery.KsUms54
