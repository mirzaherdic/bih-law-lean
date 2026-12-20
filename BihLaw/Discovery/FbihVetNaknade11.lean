import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihVetNaknade11

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-vet-naknade-11.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o visini naknade … veterinarsko-zdravstvene preglede (51/11 …) čl. 11 st. 1: the charge per litre in milk establishments, by the day's litres of raw milk received.

* act: Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21; jurisdiction `fbih`, rank `bylaw`;
  version: 51/11 with 55/12, 5/16 and 62/21 applied (corpus/, MH-707); none of the amendments touches čl. 5-19.
* situation: A day in a milk handling or processing establishment of čl. 11 st. 1, by the litres of raw milk received that day.
* measures: litre zaprimljenog sirovog mlijeka u toku dana (litra; čl. 11 st. 1 tač. 2: "2. od 10.000 do 50.000 litara 0,0015 KM").
* gap domain: every day such an establishment receives raw milk ('plaća se naknada po litri zaprimljenog sirovog mlijeka u toku dana') (čl. 11 st. 1: "Za veterinarsko-zdravstveni pregled i kontrolu u objektima za obradu i preradu mlijeka plaća se naknada po litri zaprimljenog sirovog mlijeka u toku dana i to:").
* reading: Measure: the litres of raw milk received in one day, counted in whole litres (the rate is per litre, 'po litri').
* reading: 'do N' and 'od N' are read inclusively, as the method reads 'do' and 'od' (BIH-0270, BIH-0601), 'iznad'/'preko' strictly; where one band ends 'do N' and the next begins 'od N' both include N, and whether the drafter meant the lower band to stop below N is a reading the text does not settle.
* reading: The outcome is the rate the point fixes for the case; one charge carries one rate, so two different rates clash (Outcomes.exact).
* reading: St. 2 (craft establishments: 10,00 KM for the first quantity of the week, then st. 1) is a different charge for a narrower set of establishments and is not on this grid (outside).
* not modelled (unsupported): čl. 11 st. 2, "U objektima iz stava 1. ovog člana manjeg kapaciteta (obrtničko-zanatski objekti) se plaća naknada u visini 10,00 KM za prvu zaprimljenu količinu mlijeka u sedmici": a weekly first-quantity charge for craft establishments that refers back to st. 1; no threshold on the litres, read by hand (semantic).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihVetNaknade11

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
  /-- 0,004 KM -/
  | k0_004
  /-- 0,0015 KM -/
  | k0_0015
  /-- 0,0009 KM -/
  | k0_0009
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "litre zaprimljenog sirovog mlijeka u toku dana", unit := "litra" }]

/-- čl. 11 st. 1 tač. 1, its own conditions: "1. do 10.000 litara 0,004 KM" -/
def c11_1_1 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 10000 "litra"))⟩], Outcome.k0_004⟩
def g11_1_1 : FRule Features Outcome := c11_1_1
/-- čl. 11 st. 1 tač. 2, its own conditions: "2. od 10.000 do 50.000 litara 0,0015 KM" -/
def c11_1_2 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10000 "litra")) (.atom (.cmp 0 .le 50000 "litra")))⟩], Outcome.k0_0015⟩
def g11_1_2 : FRule Features Outcome := c11_1_2
/-- čl. 11 st. 1 tač. 3, its own conditions: "3. Preko 50.000 litara 0,0009 KM" -/
def c11_1_3 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1 tač. 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 50000 "litra"))⟩], Outcome.k0_0009⟩
def g11_1_3 : FRule Features Outcome := c11_1_3

def rules : List (FRule Features Outcome) :=
  [g11_1_1, g11_1_2, g11_1_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every day such an establishment receives raw milk ('plaća se naknada po litri zaprimljenog sirovog mlijeka u toku dana'). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10000], "čl. 11 st. 1 tač. 1", "čl. 11 st. 1 tač. 2"),
      ([10000], "čl. 11 st. 1 tač. 2", "čl. 11 st. 1 tač. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c11_1_1 : Text.g11_1_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_1_2 : Text.g11_1_2.Holds a0 (Logic.vecFun [10000]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1_2.cond a0) = .found [[10000]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_1_3 : Text.g11_1_3.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1_3.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A day in a milk handling or processing establishment of čl. 11 st. 1, by the litres of raw milk received that day. -/
structure Day where
  /-- litre zaprimljenog sirovog mlijeka u toku dana, in litra -/
  litres : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Day`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Day where
  measures := Text.measures
  read s _ := s.litres
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Day`. -/
def feat (s : Day) : Features := ⟨⟩

/-- čl. 11 st. 1 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c11_1_1 : Norm Day Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 1 tač. 1") Text.c11_1_1 []

/-- čl. 11 st. 1 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c11_1_2 : Norm Day Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 1 tač. 2") Text.c11_1_2 []

theorem collide_c11_1_1_c11_1_2 : Collide n_c11_1_1 n_c11_1_2 ⟨10000⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 11 st. 1 tač. 1 only, one under čl. 11 st. 1 tač. 2 only): no
priority rule settles the collision. -/
theorem genuine_c11_1_1_c11_1_2 : GenuineConflictAt n_c11_1_1 n_c11_1_2 ⟨10000⟩ :=
  ⟨collide_c11_1_1_c11_1_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihVetNaknade11
