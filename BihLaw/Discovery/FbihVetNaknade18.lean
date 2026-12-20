import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihVetNaknade18

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-vet-naknade-18.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede (51/11 …) čl. 18: the monthly charge in chilling, freezing and storage establishments, by the month's dispatched consignments.

* act: Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; jurisdiction `fbih`, rank `bylaw`;
  version: 51/11 with 55/12, 5/16 and 62/21 applied (corpus/, MH-707); none of the amendments touches čl. 5-19.
* situation: A month of a chilling, freezing and storage establishment in internal trade (čl. 18), by the total tonnes of consignments dispatched.
* measures: ukupna količina otpremljenih pošiljaka u tonama (tona; čl. 18 tač. 2: "2. Od 10 do 25 t 300,00 KM").
* gap domain: every month of such an establishment ('prema ukupnoj količini otpremljenih pošiljaka, plaća se mjesečna naknada') (čl. 18: "Za obavljene veterinarsko-zdravstvene preglede i kontrolu u objektima za hlađenje, zamrzavanje i uskladištenje proizvoda i sirovina životinjskog porijekla u unutrašnjem prometu, prema ukupnoj količini otpremljenih pošiljaka, plaća se mjesečna naknada:").
* reading: Measure: the month's total dispatched consignments in whole tonnes; the bands share their end points (10, 25 t) or meet at 'Preko 50 t', so a tonnage that is not whole adds no case.
* reading: 'do N' and 'od N' are read inclusively, as the method reads 'do' and 'od' (BIH-0270, BIH-0601), 'iznad'/'preko' strictly; where one band ends 'do N' and the next begins 'od N' both include N, and whether the drafter meant the lower band to stop below N is a reading the text does not settle.
* reading: The outcome is the rate the point fixes for the case; one charge carries one rate, so two different rates clash (Outcomes.exact).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihVetNaknade18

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
  /-- 230,00 KM -/
  | k230_00
  /-- 300,00 KM -/
  | k300_00
  /-- 350,00 KM -/
  | k350_00
  /-- 400,00 KM -/
  | k400_00
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "ukupna količina otpremljenih pošiljaka u tonama", unit := "tona" }]

/-- čl. 18 tač. 1, its own conditions: "1. Do 10 t 230,00 KM" -/
def c18_1 : FRule Features Outcome :=
  ⟨"čl. 18 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 10 "tona"))⟩], Outcome.k230_00⟩
def g18_1 : FRule Features Outcome := c18_1
/-- čl. 18 tač. 2, its own conditions: "2. Od 10 do 25 t 300,00 KM" -/
def c18_2 : FRule Features Outcome :=
  ⟨"čl. 18 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "tona")) (.atom (.cmp 0 .le 25 "tona")))⟩], Outcome.k300_00⟩
def g18_2 : FRule Features Outcome := c18_2
/-- čl. 18 tač. 3, its own conditions: "3. Od 25 do 50 t 350,00 KM" -/
def c18_3 : FRule Features Outcome :=
  ⟨"čl. 18 tač. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 25 "tona")) (.atom (.cmp 0 .le 50 "tona")))⟩], Outcome.k350_00⟩
def g18_3 : FRule Features Outcome := c18_3
/-- čl. 18 tač. 4, its own conditions: "4. Preko 50 t 400,00 KM" -/
def c18_4 : FRule Features Outcome :=
  ⟨"čl. 18 tač. 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 50 "tona"))⟩], Outcome.k400_00⟩
def g18_4 : FRule Features Outcome := c18_4

def rules : List (FRule Features Outcome) :=
  [g18_1, g18_2, g18_3, g18_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every month of such an establishment ('prema ukupnoj količini otpremljenih pošiljaka, plaća se mjesečna naknada'). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10], "čl. 18 tač. 1", "čl. 18 tač. 2"),
      ([10], "čl. 18 tač. 2", "čl. 18 tač. 1"),
      ([25], "čl. 18 tač. 2", "čl. 18 tač. 3"),
      ([25], "čl. 18 tač. 3", "čl. 18 tač. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c18_1 : Text.g18_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2 : Text.g18_2.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_3 : Text.g18_3.Holds a0 (Logic.vecFun [25]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_3.cond a0) = .found [[25]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_4 : Text.g18_4.Holds a0 (Logic.vecFun [51]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_4.cond a0) = .found [[51]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A month of a chilling, freezing and storage establishment in internal trade (čl. 18), by the total tonnes of consignments dispatched. -/
structure Month where
  /-- ukupna količina otpremljenih pošiljaka u tonama, in tona -/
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

/-- čl. 18 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c18_1 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 18 tač. 1") Text.c18_1 []

/-- čl. 18 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c18_2 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 18 tač. 2") Text.c18_2 []

/-- čl. 18 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c18_3 : Norm Month Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 18 tač. 3") Text.c18_3 []

theorem collide_c18_1_c18_2 : Collide n_c18_1 n_c18_2 ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 18 tač. 1 only, one under čl. 18 tač. 2 only): no
priority rule settles the collision. -/
theorem genuine_c18_1_c18_2 : GenuineConflictAt n_c18_1 n_c18_2 ⟨10⟩ :=
  ⟨collide_c18_1_c18_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c18_2_c18_3 : Collide n_c18_2 n_c18_3 ⟨25⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 18 tač. 2 only, one under čl. 18 tač. 3 only): no
priority rule settles the collision. -/
theorem genuine_c18_2_c18_3 : GenuineConflictAt n_c18_2 n_c18_3 ⟨25⟩ :=
  ⟨collide_c18_2_c18_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨26⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihVetNaknade18
