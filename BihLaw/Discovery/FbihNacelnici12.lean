import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihNacelnici12

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-nacelnici-12.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH law on municipal mayors (19/08) čl. 12: months of full pay after the mayor's office ends, by years of service (radni staž).

* act: Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 19/08; jurisdiction `fbih`, rank `law`;
  version: 19/08 as published, no amending act found.
* situation: The pay of a municipal mayor whose office has ended and who has neither other pay nor the conditions for a pension (čl. 12), by the mayor's completed years of service.
* measures: radni staž (godina; čl. 12 st. 1 row 1: "sa radnim stažom do pet godina, tri mjeseca na naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti, a sljedećih devet mjeseci 50% od te plaće").
* gap domain: every mayor whose office has ended: the article gives the right to all of them and sorts them by years of service only (čl. 12 st. 1: "Nakon prestanka dužnosti načelnika").
* reading: 'do pet godina' and 'od pet do 15 godina' are read with their ends included: 'preko 25 godina' in the last line leaves exactly 25 years to 'od 15 do 25 godina', so 'do' includes its end there.
* not modelled (unsupported): čl. 12 st. 1, "a do početka ostvarivanja plaće po drugom osnovu ili do ispunjavanja uvjeta za penziju": the event that ends the right early; it bears on every line alike and sorts no case, so it is not a condition of the grid. Each line's second period (9, 6 or 3 months at 50%) completes 12 months and follows from the first, so it is not a second outcome.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihNacelnici12

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 19/08). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/08", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of months for which the former mayor receives the full pay (the rest of the 12 months is paid at 50%). -/
inductive Outcome where
  /-- tri mjeseca na naknadu plaće -/
  | m3
  /-- šest mjeseci naknadu plaće -/
  | m6
  /-- devet mjeseci naknadu plaće -/
  | m9
  /-- 12 mjeseci naknadu plaće -/
  | m12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radni staž", unit := "godina" }]

/-- čl. 12 st. 1 row 1, its own conditions: "sa radnim stažom do pet godina, tri mjeseca na naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti, a sljedećih devet mjeseci 50% od te plaće" -/
def c12_1_r1 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 row 1", [⟨fun _ => true, (.atom (.cmp 0 .le 5 "godina"))⟩], Outcome.m3⟩
def g12_1_r1 : FRule Features Outcome := c12_1_r1
/-- čl. 12 st. 1 row 2, its own conditions: "sa radnim stažom od pet do 15 godina, šest mjeseci naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti, a sljedećih šest mjeseci 50% od te plaće" -/
def c12_1_r2 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.m6⟩
def g12_1_r2 : FRule Features Outcome := c12_1_r2
/-- čl. 12 st. 1 row 3, its own conditions: "sa radnim stažom od 15 do 25 godina, devet mjeseci naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti, a sljedeća tri mjeseca 50% od te plaće" -/
def c12_1_r3 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.m9⟩
def g12_1_r3 : FRule Features Outcome := c12_1_r3
/-- čl. 12 st. 1 row 4, its own conditions: "sa radnim stažom preko 25 godina, 12 mjeseci naknadu plaće koju su ostvarivali dok su bili na javnoj dužnosti" -/
def c12_1_r4 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 row 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.m12⟩
def g12_1_r4 : FRule Features Outcome := c12_1_r4

def rules : List (FRule Features Outcome) :=
  [g12_1_r1, g12_1_r2, g12_1_r3, g12_1_r4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every mayor whose office has ended: the article gives the right to all of them and sorts them by years of service only. -/
def domain : Condition := (.atom (.cmp 0 .ge 0 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 12 st. 1 row 1", "čl. 12 st. 1 row 2"),
      ([5], "čl. 12 st. 1 row 2", "čl. 12 st. 1 row 1"),
      ([15], "čl. 12 st. 1 row 2", "čl. 12 st. 1 row 3"),
      ([15], "čl. 12 st. 1 row 3", "čl. 12 st. 1 row 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c12_1_r1 : Text.g12_1_r1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_r1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_r2 : Text.g12_1_r2.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_r2.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_r3 : Text.g12_1_r3.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_r3.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_r4 : Text.g12_1_r4.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_r4.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The pay of a municipal mayor whose office has ended and who has neither other pay nor the conditions for a pension (čl. 12), by the mayor's completed years of service. -/
structure PayAfterOffice where
  /-- radni staž, in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `PayAfterOffice`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading PayAfterOffice where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `PayAfterOffice`. -/
def feat (s : PayAfterOffice) : Features := ⟨⟩

/-- čl. 12 st. 1 row 1, a duty with no exception written elsewhere. -/
abbrev n_c12_1_r1 : Norm PayAfterOffice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 row 1") Text.c12_1_r1 []

/-- čl. 12 st. 1 row 2, a duty with no exception written elsewhere. -/
abbrev n_c12_1_r2 : Norm PayAfterOffice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 row 2") Text.c12_1_r2 []

/-- čl. 12 st. 1 row 3, a duty with no exception written elsewhere. -/
abbrev n_c12_1_r3 : Norm PayAfterOffice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 row 3") Text.c12_1_r3 []

theorem collide_c12_1_r1_c12_1_r2 : Collide n_c12_1_r1 n_c12_1_r2 ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 st. 1 row 1 only, one under čl. 12 st. 1 row 2 only): no
priority rule settles the collision. -/
theorem genuine_c12_1_r1_c12_1_r2 : GenuineConflictAt n_c12_1_r1 n_c12_1_r2 ⟨5⟩ :=
  ⟨collide_c12_1_r1_c12_1_r2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c12_1_r2_c12_1_r3 : Collide n_c12_1_r2 n_c12_1_r3 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 12 st. 1 row 2 only, one under čl. 12 st. 1 row 3 only): no
priority rule settles the collision. -/
theorem genuine_c12_1_r2_c12_1_r3 : GenuineConflictAt n_c12_1_r2 n_c12_1_r3 ⟨15⟩ :=
  ⟨collide_c12_1_r2_c12_1_r3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihNacelnici12
