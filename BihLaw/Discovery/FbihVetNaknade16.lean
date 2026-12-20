import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihVetNaknade16

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-vet-naknade-16.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede (51/11 …) čl. 16: the charge per kg in raw hide, fur and wool establishments, by the month's intake.

* act: Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; jurisdiction `fbih`, rank `bylaw`;
  version: 51/11 with 55/12, 5/16 and 62/21 applied (corpus/, MH-707); none of the amendments touches čl. 5-19.
* situation: A month of an establishment for collecting, preserving, storing and trading raw hides, fur and wool (čl. 16), by its intake in tonnes.
* measures: mjesečni ulazak u tonama (tona; čl. 16 tač. 2: "mjesečnog ulaska od 10 do 50 t").
* gap domain: every month of such an establishment: each point charges by its monthly intake ('mjesečnog ulaska') (čl. 16: "Za veterinarsko-zdravstveni pregled i kontrolu objekata za sakupljanje, konzerviranje, skladištenje i promet sirovom kožom, krznom, vunom i dlakom životinja plaća se naknada u visini:").
* reading: Measure: the monthly intake in whole tonnes; the bands share their end points (10, 50, 100 t), so an intake that is not whole falls in one band only and adds no case.
* reading: 'do N' and 'od N' are read inclusively, as the method reads 'do' and 'od' (BIH-0270, BIH-0601), 'iznad'/'preko' strictly; where one band ends 'do N' and the next begins 'od N' both include N, and whether the drafter meant the lower band to stop below N is a reading the text does not settle. 'od 50 - 100 t' is read as from 50 to 100 t inclusive, and tač. 4 'od 100 t' (no upper end) as 100 t and more.
* reading: The outcome is the rate the point fixes for the case; one charge carries one rate, so two different rates clash (Outcomes.exact).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihVetNaknade16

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
  /-- 0,005 KM -/
  | k0_005
  /-- 0,003 KM -/
  | k0_003
  /-- 0,002 KM -/
  | k0_002
  /-- 0,0015 KM -/
  | k0_0015
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "mjesečni ulazak u tonama", unit := "tona" }]

/-- čl. 16 tač. 1, its own conditions: "mjesečnog ulaska do 10 t po kg primljene sirovine 0,005 KM" -/
def c16_1 : FRule Features Outcome :=
  ⟨"čl. 16 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 10 "tona"))⟩], Outcome.k0_005⟩
def g16_1 : FRule Features Outcome := c16_1
/-- čl. 16 tač. 2, its own conditions: "mjesečnog ulaska od 10 do 50 t po kg primljene sirovine 0,003 KM" -/
def c16_2 : FRule Features Outcome :=
  ⟨"čl. 16 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "tona")) (.atom (.cmp 0 .le 50 "tona")))⟩], Outcome.k0_003⟩
def g16_2 : FRule Features Outcome := c16_2
/-- čl. 16 tač. 3, its own conditions: "mjesečnog ulaska od 50 - 100 t po kg primljene sirovine 0,002 KM" -/
def c16_3 : FRule Features Outcome :=
  ⟨"čl. 16 tač. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 50 "tona")) (.atom (.cmp 0 .le 100 "tona")))⟩], Outcome.k0_002⟩
def g16_3 : FRule Features Outcome := c16_3
/-- čl. 16 tač. 4, its own conditions: "mjesečnog ulaska od 100 t po kg primljene sirovine 0,0015 KM" -/
def c16_4 : FRule Features Outcome :=
  ⟨"čl. 16 tač. 4", [⟨fun _ => true, (.atom (.cmp 0 .ge 100 "tona"))⟩], Outcome.k0_0015⟩
def g16_4 : FRule Features Outcome := c16_4

def rules : List (FRule Features Outcome) :=
  [g16_1, g16_2, g16_3, g16_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every month of such an establishment: each point charges by its monthly intake ('mjesečnog ulaska'). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10], "čl. 16 tač. 1", "čl. 16 tač. 2"),
      ([10], "čl. 16 tač. 2", "čl. 16 tač. 1"),
      ([50], "čl. 16 tač. 2", "čl. 16 tač. 3"),
      ([50], "čl. 16 tač. 3", "čl. 16 tač. 2"),
      ([100], "čl. 16 tač. 3", "čl. 16 tač. 4"),
      ([100], "čl. 16 tač. 4", "čl. 16 tač. 3")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c16_1 : Text.g16_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2 : Text.g16_2.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_3 : Text.g16_3.Holds a0 (Logic.vecFun [50]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_3.cond a0) = .found [[50]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_4 : Text.g16_4.Holds a0 (Logic.vecFun [100]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_4.cond a0) = .found [[100]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A month of an establishment for collecting, preserving, storing and trading raw hides, fur and wool (čl. 16), by its intake in tonnes. -/
structure Month where
  /-- mjesečni ulazak u tonama, in tona -/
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

/-- čl. 16 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c16_1 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 tač. 1") Text.c16_1 []

/-- čl. 16 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c16_2 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 tač. 2") Text.c16_2 []

/-- čl. 16 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c16_3 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 tač. 3") Text.c16_3 []

/-- čl. 16 tač. 4, a duty with no exception written elsewhere. -/
abbrev n_c16_4 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 tač. 4") Text.c16_4 []

theorem collide_c16_1_c16_2 : Collide n_c16_1 n_c16_2 ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 16 tač. 1 only, one under čl. 16 tač. 2 only): no
priority rule settles the collision. -/
theorem genuine_c16_1_c16_2 : GenuineConflictAt n_c16_1 n_c16_2 ⟨10⟩ :=
  ⟨collide_c16_1_c16_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c16_2_c16_3 : Collide n_c16_2 n_c16_3 ⟨50⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 16 tač. 2 only, one under čl. 16 tač. 3 only): no
priority rule settles the collision. -/
theorem genuine_c16_2_c16_3 : GenuineConflictAt n_c16_2 n_c16_3 ⟨50⟩ :=
  ⟨collide_c16_2_c16_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨51⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c16_3_c16_4 : Collide n_c16_3 n_c16_4 ⟨100⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 16 tač. 3 only, one under čl. 16 tač. 4 only): no
priority rule settles the collision. -/
theorem genuine_c16_3_c16_4 : GenuineConflictAt n_c16_3 n_c16_4 ⟨100⟩ :=
  ⟨collide_c16_3_c16_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨50⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨101⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihVetNaknade16
