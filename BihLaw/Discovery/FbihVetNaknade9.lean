import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihVetNaknade9

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-vet-naknade-9.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede (51/11 …) čl. 9: the monthly charge for meat processing in craft establishments, by the month's tonnage.

* act: Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; jurisdiction `fbih`, rank `bylaw`;
  version: 51/11 with 55/12, 5/16 and 62/21 applied (corpus/, MH-707); none of the amendments touches čl. 5-19.
* situation: A month of meat processing in a craft establishment of čl. 9, by the tonnes of the month.
* measures: tone mjesečno (tona; čl. 9 tač. 2: "2. od 5 do 10 tona 175,00 KM").
* gap domain: every month of meat processing in such an establishment: the charge is paid monthly ('plaća se mjesečno naknada') (čl. 9: "Za veterinarsko-zdravstveni pregled i kontrolu prerade mesa u objektima manjeg kapaciteta (obrtnički-zanatski objekti) gdje se meso obrađuje, prerađuje ili dorađuje plaća se mjesečno naknada u visini:").
* reading: Measure: the tonnes processed in one month, counted in whole started tonnes as tač. 3 counts them ('za svaku započetu tonu'); a tonnage that is not whole is outside this grid.
* reading: 'do N' and 'od N' are read inclusively, as the method reads 'do' and 'od' (BIH-0270, BIH-0601), 'iznad'/'preko' strictly; where one band ends 'do N' and the next begins 'od N' both include N, and whether the drafter meant the lower band to stop below N is a reading the text does not settle.
* reading: The outcome is the rate the point fixes for the case; one charge carries one rate, so two different rates clash (Outcomes.exact).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihVetNaknade9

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
  /-- 125,00 KM -/
  | k125_00
  /-- 175,00 KM -/
  | k175_00
  /-- 15,00 KM -/
  | k15_00
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "tone mjesečno", unit := "tona" }]

/-- čl. 9 tač. 1, its own conditions: "1. do 5 tona 125,00 KM" -/
def c9_1 : FRule Features Outcome :=
  ⟨"čl. 9 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 5 "tona"))⟩], Outcome.k125_00⟩
def g9_1 : FRule Features Outcome := c9_1
/-- čl. 9 tač. 2, its own conditions: "2. od 5 do 10 tona 175,00 KM" -/
def c9_2 : FRule Features Outcome :=
  ⟨"čl. 9 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "tona")) (.atom (.cmp 0 .le 10 "tona")))⟩], Outcome.k175_00⟩
def g9_2 : FRule Features Outcome := c9_2
/-- čl. 9 tač. 3, its own conditions: "3. za svaku započetu tonu iznad 10 tona 15,00 KM" -/
def c9_3 : FRule Features Outcome :=
  ⟨"čl. 9 tač. 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 10 "tona"))⟩], Outcome.k15_00⟩
def g9_3 : FRule Features Outcome := c9_3

def rules : List (FRule Features Outcome) :=
  [g9_1, g9_2, g9_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every month of meat processing in such an establishment: the charge is paid monthly ('plaća se mjesečno naknada'). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 9 tač. 1", "čl. 9 tač. 2"),
      ([5], "čl. 9 tač. 2", "čl. 9 tač. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c9_1 : Text.g9_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c9_2 : Text.g9_2.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_2.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c9_3 : Text.g9_3.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_3.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A month of meat processing in a craft establishment of čl. 9, by the tonnes of the month. -/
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

/-- čl. 9 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c9_1 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9 tač. 1") Text.c9_1 []

/-- čl. 9 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c9_2 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9 tač. 2") Text.c9_2 []

theorem collide_c9_1_c9_2 : Collide n_c9_1 n_c9_2 ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 tač. 1 only, one under čl. 9 tač. 2 only): no
priority rule settles the collision. -/
theorem genuine_c9_1_c9_2 : GenuineConflictAt n_c9_1 n_c9_2 ⟨5⟩ :=
  ⟨collide_c9_1_c9_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihVetNaknade9
