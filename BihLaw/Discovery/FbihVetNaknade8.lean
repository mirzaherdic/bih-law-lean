import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihVetNaknade8

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-vet-naknade-8.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede (51/11 …) čl. 8: the daily charge per tonne for meat processing, by the day's tonnage.

* act: Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; jurisdiction `fbih`, rank `bylaw`;
  version: 51/11 with 55/12, 5/16 and 62/21 applied (corpus/, MH-707); none of the amendments touches čl. 5-19.
* situation: A day of meat processing in an establishment of čl. 8, by the tonnes of product of the day.
* measures: tone proizvoda u danu (tona; čl. 8 tač. 2: "2. od 3 do 10 tona 8,00 KM").
* gap domain: every day of meat processing in such an establishment: the charge is paid daily ('plaća se dnevno naknada po toni proizvoda') (čl. 8: "Za veterinarsko-zdravstveni pregled i kontrolu prerade mesa u objektima, gdje se meso obrađuje, prerađuje i dorađuje plaća se dnevno naknada po toni proizvoda u visini:").
* reading: Measure: the tonnes of product of one day, counted in whole started tonnes as tač. 4 counts them ('za svaku započetu tonu'); a day's tonnage that is not whole is outside this grid.
* reading: 'do N' and 'od N' are read inclusively, as the method reads 'do' and 'od' (BIH-0270, BIH-0601), 'iznad'/'preko' strictly; where one band ends 'do N' and the next begins 'od N' both include N, and whether the drafter meant the lower band to stop below N is a reading the text does not settle.
* reading: The outcome is the rate the point fixes for the case; one charge carries one rate, so two different rates clash (Outcomes.exact). Tač. 4 is read as the rate for a day above 15 t (per started tonne); whether the first 15 t of such a day are charged at the rates of tač. 1-3 does not change which point applies.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihVetNaknade8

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
  /-- 8,00 KM -/
  | k8_00
  /-- 6,00 KM -/
  | k6_00
  /-- 4,00 KM -/
  | k4_00
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "tone proizvoda u danu", unit := "tona" }]

/-- čl. 8 tač. 1, its own conditions: "1. do 3 tone 10,00 KM" -/
def c8_1 : FRule Features Outcome :=
  ⟨"čl. 8 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "tona"))⟩], Outcome.k10_00⟩
def g8_1 : FRule Features Outcome := c8_1
/-- čl. 8 tač. 2, its own conditions: "2. od 3 do 10 tona 8,00 KM" -/
def c8_2 : FRule Features Outcome :=
  ⟨"čl. 8 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "tona")) (.atom (.cmp 0 .le 10 "tona")))⟩], Outcome.k8_00⟩
def g8_2 : FRule Features Outcome := c8_2
/-- čl. 8 tač. 3, its own conditions: "3. od 10 do 15 tona 6,00 KM" -/
def c8_3 : FRule Features Outcome :=
  ⟨"čl. 8 tač. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "tona")) (.atom (.cmp 0 .le 15 "tona")))⟩], Outcome.k6_00⟩
def g8_3 : FRule Features Outcome := c8_3
/-- čl. 8 tač. 4, its own conditions: "4. za svaku započetu tonu iznad 15 tona 4,00 KM" -/
def c8_4 : FRule Features Outcome :=
  ⟨"čl. 8 tač. 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 15 "tona"))⟩], Outcome.k4_00⟩
def g8_4 : FRule Features Outcome := c8_4

def rules : List (FRule Features Outcome) :=
  [g8_1, g8_2, g8_3, g8_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every day of meat processing in such an establishment: the charge is paid daily ('plaća se dnevno naknada po toni proizvoda'). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([3], "čl. 8 tač. 1", "čl. 8 tač. 2"),
      ([3], "čl. 8 tač. 2", "čl. 8 tač. 1"),
      ([10], "čl. 8 tač. 2", "čl. 8 tač. 3"),
      ([10], "čl. 8 tač. 3", "čl. 8 tač. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c8_1 : Text.g8_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_2 : Text.g8_2.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_3 : Text.g8_3.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_3.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_4 : Text.g8_4.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_4.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A day of meat processing in an establishment of čl. 8, by the tonnes of product of the day. -/
structure Day where
  /-- tone proizvoda u danu, in tona -/
  tonnes : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Day`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Day where
  measures := Text.measures
  read s _ := s.tonnes
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Day`. -/
def feat (s : Day) : Features := ⟨⟩

/-- čl. 8 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c8_1 : Norm Day Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 tač. 1") Text.c8_1 []

/-- čl. 8 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c8_2 : Norm Day Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 tač. 2") Text.c8_2 []

/-- čl. 8 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c8_3 : Norm Day Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 tač. 3") Text.c8_3 []

theorem collide_c8_1_c8_2 : Collide n_c8_1 n_c8_2 ⟨3⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 8 tač. 1 only, one under čl. 8 tač. 2 only): no
priority rule settles the collision. -/
theorem genuine_c8_1_c8_2 : GenuineConflictAt n_c8_1 n_c8_2 ⟨3⟩ :=
  ⟨collide_c8_1_c8_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c8_2_c8_3 : Collide n_c8_2 n_c8_3 ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 8 tač. 2 only, one under čl. 8 tač. 3 only): no
priority rule settles the collision. -/
theorem genuine_c8_2_c8_3 : GenuineConflictAt n_c8_2 n_c8_3 ⟨10⟩ :=
  ⟨collide_c8_2_c8_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihVetNaknade8
