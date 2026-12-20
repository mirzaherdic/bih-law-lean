import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihVetNaknade14

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-vet-naknade-14.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede (51/11 …) čl. 14: the monthly charge in repacking and packaging establishments, by the month's tonnage.

* act: Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; jurisdiction `fbih`, rank `bylaw`;
  version: 51/11 with 55/12, 5/16 and 62/21 applied (corpus/, MH-707); none of the amendments touches čl. 5-19.
* situation: A month in an establishment repacking or packaging products of animal origin (čl. 14), by its tonnes in the month.
* measures: tone mjesečno (tona; čl. 14 tač. 2: "2. od 1 do 3 tone 40,00 KM").
* gap domain: every month of such an establishment ('plaća se mjesečna naknada') (čl. 14: "Za veterinarsko-zdravstveni pregled i kontrolu u objektima koji se bave poslovima prepakiranja i ambalažiranja proizvoda animalnog porijekla plaća se mjesečna naknada u visini:").
* reading: Measure: the tonnes of one month, counted in whole started tonnes as tač. 4 counts them ('za svaku započetu tonu').
* reading: 'do N' and 'od N' are read inclusively, as the method reads 'do' and 'od' (BIH-0270, BIH-0601), 'iznad'/'preko' strictly; where one band ends 'do N' and the next begins 'od N' both include N, and whether the drafter meant the lower band to stop below N is a reading the text does not settle.
* reading: The outcome is the rate the point fixes for the case; one charge carries one rate, so two different rates clash (Outcomes.exact).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihVetNaknade14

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
  /-- 30,00 KM -/
  | k30_00
  /-- 40,00 KM -/
  | k40_00
  /-- 80,00 KM -/
  | k80_00
  /-- 10,00 KM -/
  | k10_00
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "tone mjesečno", unit := "tona" }]

/-- čl. 14 tač. 1, its own conditions: "1. do 1 tone 30,00 KM" -/
def c14_1 : FRule Features Outcome :=
  ⟨"čl. 14 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "tona"))⟩], Outcome.k30_00⟩
def g14_1 : FRule Features Outcome := c14_1
/-- čl. 14 tač. 2, its own conditions: "2. od 1 do 3 tone 40,00 KM" -/
def c14_2 : FRule Features Outcome :=
  ⟨"čl. 14 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 1 "tona")) (.atom (.cmp 0 .le 3 "tona")))⟩], Outcome.k40_00⟩
def g14_2 : FRule Features Outcome := c14_2
/-- čl. 14 tač. 3, its own conditions: "3. od 3 do 5 tona 80,00 KM" -/
def c14_3 : FRule Features Outcome :=
  ⟨"čl. 14 tač. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "tona")) (.atom (.cmp 0 .le 5 "tona")))⟩], Outcome.k80_00⟩
def g14_3 : FRule Features Outcome := c14_3
/-- čl. 14 tač. 4, its own conditions: "4. za svaku započetu tonu iznad 5 tona 10,00 KM" -/
def c14_4 : FRule Features Outcome :=
  ⟨"čl. 14 tač. 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "tona"))⟩], Outcome.k10_00⟩
def g14_4 : FRule Features Outcome := c14_4

def rules : List (FRule Features Outcome) :=
  [g14_1, g14_2, g14_3, g14_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every month of such an establishment ('plaća se mjesečna naknada'). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([1], "čl. 14 tač. 1", "čl. 14 tač. 2"),
      ([1], "čl. 14 tač. 2", "čl. 14 tač. 1"),
      ([3], "čl. 14 tač. 2", "čl. 14 tač. 3"),
      ([3], "čl. 14 tač. 3", "čl. 14 tač. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c14_1 : Text.g14_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_2 : Text.g14_2.Holds a0 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_2.cond a0) = .found [[1]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_3 : Text.g14_3.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_3.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_4 : Text.g14_4.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_4.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A month in an establishment repacking or packaging products of animal origin (čl. 14), by its tonnes in the month. -/
structure Month where
  /-- tone mjesečno, in tona -/
  tonnes : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Month`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Month where
  measures := Text.measures
  read s _ := s.tonnes
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Month`. -/
def feat (s : Month) : Features := ⟨⟩

/-- čl. 14 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c14_1 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 tač. 1") Text.c14_1 []

/-- čl. 14 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c14_2 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 tač. 2") Text.c14_2 []

/-- čl. 14 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c14_3 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 tač. 3") Text.c14_3 []

theorem collide_c14_1_c14_2 : Collide n_c14_1 n_c14_2 ⟨1⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 tač. 1 only, one under čl. 14 tač. 2 only): no
priority rule settles the collision. -/
theorem genuine_c14_1_c14_2 : GenuineConflictAt n_c14_1 n_c14_2 ⟨1⟩ :=
  ⟨collide_c14_1_c14_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨2⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c14_2_c14_3 : Collide n_c14_2 n_c14_3 ⟨3⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 tač. 2 only, one under čl. 14 tač. 3 only): no
priority rule settles the collision. -/
theorem genuine_c14_2_c14_3 : GenuineConflictAt n_c14_2 n_c14_3 ⟨3⟩ :=
  ⟨collide_c14_2_c14_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨1⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihVetNaknade14
