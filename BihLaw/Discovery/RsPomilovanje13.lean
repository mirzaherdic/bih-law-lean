import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPomilovanje13

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-pomilovanje-13.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS pardon law čl. 13: when a petition for pardon may be repeated, by the sentence.

* act: Zakon o pomilovanju, Službeni glasnik Republike Srpske 31/25; jurisdiction `rs`, rank `law`;
  version: 31/25 as published (no amendment).
* situation: A petition for pardon repeated after a decision, by the sentence imposed.
* measures: .
* feature `short` (yes/no): prison of at most one year or a milder punishment (čl. 13 st. 1: "казна затвора која не прелази једну годину или блажа казна").
* feature `life` (yes/no): life imprisonment (čl. 13 st. 2: "изречена казна доживотног затвора").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every repeated petition (čl. 13 st. 1: "Молба се може поновити").
* exception read: čl. 13 st. 1 clause 1 does not apply where short = true (čl. 13 st. 1 clause 2: "ако је изречена казна затвора која не прелази једну годину или блажа казна"): 'а ако' opens the special case of the same sentence
* exception read: čl. 13 st. 1 clause 1 does not apply where life = true (čl. 13 st. 2: "Када је изречена казна доживотног затвора"): 'тек након' makes the three years the rule for life imprisonment, the special case of the same article
* reading: A sentence of at most one year or milder is never life imprisonment.
* reading: Čl. 13 st. 2 is the special rule for life imprisonment.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPomilovanje13

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pomilovanju (Službeni glasnik Republike Srpske 31/25). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o pomilovanju",
    gazette := "Službeni glasnik Republike Srpske 31/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- prison of at most one year or a milder punishment (čl. 13 st. 1: "казна затвора која не прелази једну годину или блажа казна") -/
  short : Bool
  /-- life imprisonment (čl. 13 st. 2: "изречена казна доживотног затвора") -/
  life : Bool
  deriving DecidableEq, Repr

/-- short = false, life = false -/
def a0 : Features := ⟨false, false⟩
/-- short = false, life = true -/
def a1 : Features := ⟨false, true⟩
/-- short = true, life = false -/
def a2 : Features := ⟨true, false⟩
/-- short = true, life = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the time after the last decision. -/
inductive Outcome where
  /-- једне године -/
  | y1
  /-- шест мјесеци -/
  | m6
  /-- три године -/
  | y3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 13 st. 1 clause 1, its own conditions: "Молба се може поновити након истека једне године од дана посљедње одлуке о молби" -/
def c13_1_k1 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 clause 1", [⟨fun _ => true, .always⟩], Outcome.y1⟩
/-- čl. 13 st. 1 clause 1 as the grid takes it, minus its exceptions (čl. 13 st. 1 clause 2: "ако је изречена казна затвора која не прелази једну годину или блажа казна"; čl. 13 st. 2: "Када је изречена казна доживотног затвора"). -/
def g13_1_k1 : FRule Features Outcome := c13_1_k1.minus [(fun f => decide (f.short = true)), (fun f => decide (f.life = true))]
/-- čl. 13 st. 1 clause 2, its own conditions: "ако је изречена казна затвора која не прелази једну годину или блажа казна, молба се може поновити након шест мјесеци од дана посљедње одлуке о молби." -/
def c13_1_k2 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 clause 2", [⟨fun f => decide (f.short = true) && decide (f.life = false), .always⟩], Outcome.m6⟩
def g13_1_k2 : FRule Features Outcome := c13_1_k2
/-- čl. 13 st. 2, its own conditions: "Када је изречена казна доживотног затвора, нова молба се може поднијети тек након истека три године од дана доношења посљедње одлуке о молби." -/
def c13_2 : FRule Features Outcome :=
  ⟨"čl. 13 st. 2", [⟨fun f => decide (f.life = true), .always⟩], Outcome.y3⟩
def g13_2 : FRule Features Outcome := c13_2

def rules : List (FRule Features Outcome) :=
  [g13_1_k1, g13_1_k2, g13_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every repeated petition. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 13 st. 1 clause 1, its own conditions: "Молба се може поновити након истека једне године од дана посљедње одлуке о молби" -/
def c13_1_k1 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 clause 1", [⟨fun _ => true, .always⟩], Outcome.y1⟩
def g13_1_k1 : FRule Features Outcome := c13_1_k1
/-- čl. 13 st. 1 clause 2, its own conditions: "ако је изречена казна затвора која не прелази једну годину или блажа казна, молба се може поновити након шест мјесеци од дана посљедње одлуке о молби." -/
def c13_1_k2 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 clause 2", [⟨fun f => decide (f.short = true) && decide (f.life = false), .always⟩], Outcome.m6⟩
def g13_1_k2 : FRule Features Outcome := c13_1_k2
/-- čl. 13 st. 2, its own conditions: "Када је изречена казна доживотног затвора, нова молба се може поднијети тек након истека три године од дана доношења посљедње одлуке о молби." -/
def c13_2 : FRule Features Outcome :=
  ⟨"čl. 13 st. 2", [⟨fun f => decide (f.life = true), .always⟩], Outcome.y3⟩
def g13_2 : FRule Features Outcome := c13_2

def rules : List (FRule Features Outcome) :=
  [g13_1_k1, g13_1_k2, g13_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every repeated petition. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c13_1_k1 : Text.g13_1_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_k2 : Text.g13_1_k2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_k2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_2 : Text.g13_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 13 st. 1 clause 1", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 clause 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 13 st. 1 clause 1", "čl. 13 st. 1 clause 2"),
      ([], "čl. 13 st. 1 clause 2", "čl. 13 st. 1 clause 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 13 st. 1 clause 1", "čl. 13 st. 2"),
      ([], "čl. 13 st. 2", "čl. 13 st. 1 clause 1")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c13_1_k1 : Noexc.g13_1_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g13_1_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c13_1_k2 : Noexc.g13_1_k2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g13_1_k2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c13_2 : Noexc.g13_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g13_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A petition for pardon repeated after a decision, by the sentence imposed. -/
structure Repeated where
  /-- prison of at most one year or a milder punishment -/
  short : Bool
  /-- life imprisonment -/
  life : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Repeated`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Repeated where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Repeated`. -/
def feat (s : Repeated) : Features := ⟨s.short, s.life⟩

/-- čl. 13 st. 1 clause 1, a duty with its exceptions čl. 13 st. 1 clause 2, čl. 13 st. 2. -/
abbrev n_c13_1_k1 : Norm Repeated Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1 clause 1") Text.c13_1_k1 [(src "čl. 13 st. 1 clause 2", fun f => decide (f.short = true)), (src "čl. 13 st. 2", fun f => decide (f.life = true))]

/-- čl. 13 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c13_2 : Norm Repeated Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 2") Text.c13_2 []

/-- čl. 13 st. 1 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c13_1_k2 : Norm Repeated Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1 clause 2") Text.c13_1_k2 []

/-- Without the exceptions čl. 13 st. 1 clause 1 and čl. 13 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c13_1_k1_c13_2 : ∀ s, ¬ Collide n_c13_1_k1 n_c13_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 13 st. 1 clause 1 and čl. 13 st. 1 clause 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c13_1_k1_c13_1_k2 : ∀ s, ¬ Collide n_c13_1_k1 n_c13_1_k2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.RsPomilovanje13
