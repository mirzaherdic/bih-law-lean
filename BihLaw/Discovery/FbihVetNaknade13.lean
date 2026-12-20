import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihVetNaknade13

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-vet-naknade-13.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede (51/11 …) čl. 13: the monthly charge in fish product establishments, by the month's tonnage.

* act: Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; jurisdiction `fbih`, rank `bylaw`;
  version: 51/11 with 55/12, 5/16 and 62/21 applied (corpus/, MH-707); none of the amendments touches čl. 5-19.
* situation: A month in an establishment for handling or processing fish products (čl. 13), by its tonnes in the month.
* measures: tone mjesečno (tona; čl. 13 tač. 2: "2. od 1 do 2 tone 40,00 KM").
* gap domain: every month of such an establishment ('plaća se mjesečna naknada') (čl. 13: "Za veterinarsko-zdravstveni pregled i kontrolu u objektima za obradu, preradu ili doradu ribljih proizvoda plaća se mjesečna naknada u visini:").
* reading: Measure: the tonnes of one month, counted in whole started tonnes as tač. 4 counts them ('za svaku započetu tonu').
* reading: 'do N' and 'od N' are read inclusively, as the method reads 'do' and 'od' (BIH-0270, BIH-0601), 'iznad'/'preko' strictly; where one band ends 'do N' and the next begins 'od N' both include N, and whether the drafter meant the lower band to stop below N is a reading the text does not settle.
* reading: The outcome is the rate the point fixes for the case; one charge carries one rate, so two different rates clash (Outcomes.exact).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihVetNaknade13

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
  /-- 8,00 KM -/
  | k8_00
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "tone mjesečno", unit := "tona" }]

/-- čl. 13 tač. 1, its own conditions: "1. do 1 tone 30,00 KM" -/
def c13_1 : FRule Features Outcome :=
  ⟨"čl. 13 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "tona"))⟩], Outcome.k30_00⟩
def g13_1 : FRule Features Outcome := c13_1
/-- čl. 13 tač. 2, its own conditions: "2. od 1 do 2 tone 40,00 KM" -/
def c13_2 : FRule Features Outcome :=
  ⟨"čl. 13 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 1 "tona")) (.atom (.cmp 0 .le 2 "tona")))⟩], Outcome.k40_00⟩
def g13_2 : FRule Features Outcome := c13_2
/-- čl. 13 tač. 3, its own conditions: "3. od 2 do 5 tona 80,00 KM" -/
def c13_3 : FRule Features Outcome :=
  ⟨"čl. 13 tač. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 2 "tona")) (.atom (.cmp 0 .le 5 "tona")))⟩], Outcome.k80_00⟩
def g13_3 : FRule Features Outcome := c13_3
/-- čl. 13 tač. 4, its own conditions: "4. za svaku započetu tonu iznad 5 tona 8,00 KM" -/
def c13_4 : FRule Features Outcome :=
  ⟨"čl. 13 tač. 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "tona"))⟩], Outcome.k8_00⟩
def g13_4 : FRule Features Outcome := c13_4

def rules : List (FRule Features Outcome) :=
  [g13_1, g13_2, g13_3, g13_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every month of such an establishment ('plaća se mjesečna naknada'). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([1], "čl. 13 tač. 1", "čl. 13 tač. 2"),
      ([1], "čl. 13 tač. 2", "čl. 13 tač. 1"),
      ([2], "čl. 13 tač. 2", "čl. 13 tač. 3"),
      ([2], "čl. 13 tač. 3", "čl. 13 tač. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c13_1 : Text.g13_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_2 : Text.g13_2.Holds a0 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_2.cond a0) = .found [[1]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_3 : Text.g13_3.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_3.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_4 : Text.g13_4.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_4.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A month in an establishment for handling or processing fish products (čl. 13), by its tonnes in the month. -/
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

/-- čl. 13 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c13_1 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 tač. 1") Text.c13_1 []

/-- čl. 13 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c13_2 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 tač. 2") Text.c13_2 []

/-- čl. 13 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c13_3 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 tač. 3") Text.c13_3 []

theorem collide_c13_1_c13_2 : Collide n_c13_1 n_c13_2 ⟨1⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 13 tač. 1 only, one under čl. 13 tač. 2 only): no
priority rule settles the collision. -/
theorem genuine_c13_1_c13_2 : GenuineConflictAt n_c13_1 n_c13_2 ⟨1⟩ :=
  ⟨collide_c13_1_c13_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨2⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c13_2_c13_3 : Collide n_c13_2 n_c13_3 ⟨2⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 13 tač. 2 only, one under čl. 13 tač. 3 only): no
priority rule settles the collision. -/
theorem genuine_c13_2_c13_3 : GenuineConflictAt n_c13_2 n_c13_3 ⟨2⟩ :=
  ⟨collide_c13_2_c13_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨1⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihVetNaknade13
