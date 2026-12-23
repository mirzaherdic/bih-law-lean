import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZso118

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zso-118.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o srednjem obrazovanju i odgoju čl. 118 st. 4 and čl. 171 st. 1 tač. 20: a teacher's weekly hours of direct work, permitted up to 30 and fined above 25.

* act: Закон о средњем образовању и одгоју, Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 10/11 (Serbian edition, Cyrillic) with 5/16, 9/20, 4/24 and 6/25 applied.
* situation: A secondary school teacher in one 40-hour week, by the hours of direct work and whether the exception of čl. 118 st. 4 is in place.
* measures: sedmični časovi neposrednog obrazovno-odgojnog rada (sat; čl. 118 st. 2: "има 25 часова непосредног образовно-одгојног рада").
* feature `consent` (yes/no): the director's decision with the Ministry's prior consent (čl. 118 st. 4) (čl. 118 st. 4: "уз претходну сагласност Министарства").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: below 25 hours neither rule speaks: čl. 118 st. 2 fixes the number, which is an outcome and not a band.
* exception read: čl. 171 st. 1 tač. 20 does not apply where consent = true (čl. 118 st. 4: "Изузетно од става (3) овог члана, директор школе може из оправданих разлога утврдити"): the offence names the breach of 'члан 118. став 2.'; a load set under st. 4 is an exception from the 25 hours, so it is no breach of st. 2. St. 4 prints 'од става (3)', which only lists what direct work is; the 25 hours it departs from stand in st. 2
* reading: 'наставних часова свих облика непосредног одгојно-образовног рада' (tač. 20) and 'часова непосредног образовно-одгојног рада' (čl. 118) are one measure: tač. 20 cites čl. 118 st. 2. The variant without the exception shows what the exception reading removes.
* not modelled (unsupported): čl. 118 st. 2, "има 25 часова непосредног образовно-одгојног рада": the norm itself, a fixed number of hours whose breach upward tač. 20 fines; not a condition that sorts cases.
* not modelled (unsupported): čl. 118 st. 5, "не може бити дуже од 6 часова нити краће од два часа теоретске": the daily load, another measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZso118

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о средњем образовању и одгоју (Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the director's decision with the Ministry's prior consent (čl. 118 st. 4) (čl. 118 st. 4: "уз претходну сагласност Министарства") -/
  consent : Bool
  deriving DecidableEq, Repr

/-- consent = false -/
def a0 : Features := ⟨false⟩
/-- consent = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what the act says of that number of hours. -/
inductive Outcome where
  /-- може из оправданих разлога утврдити -/
  | allowed
  /-- казниће се за прекршај школа -/
  | fined
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "sedmični časovi neposrednog obrazovno-odgojnog rada", unit := "sat" }]

/-- čl. 118 st. 4, its own conditions: "Изузетно од става (3) овог члана, директор школе може из оправданих разлога утврдити да наставник има до 30 часова непосредног образовно-одгојног рада, у периоду не дужем од једног полугодишта уз претходну сагласност Министарства." -/
def c118_4 : FRule Features Outcome :=
  ⟨"čl. 118 st. 4", [⟨fun f => decide (f.consent = true), (.atom (.cmp 0 .le 30 "sat"))⟩], Outcome.allowed⟩
def g118_4 : FRule Features Outcome := c118_4
/-- čl. 171 st. 1 tač. 20, its own conditions: "се утврди да наставник у оквиру 40-часовне радне седмице има више од 25 наставних часова свих облика непосредног одгојно-образовног рада (члан 118. став 2.);" -/
def c171_1_20 : FRule Features Outcome :=
  ⟨"čl. 171 st. 1 tač. 20", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "sat"))⟩], Outcome.fined⟩
/-- čl. 171 st. 1 tač. 20 as the grid takes it, minus its exceptions (čl. 118 st. 4: "Изузетно од става (3) овог члана, директор школе може из оправданих разлога утврдити"). -/
def g171_1_20 : FRule Features Outcome := c171_1_20.minus [(fun f => decide (f.consent = true))]

def rules : List (FRule Features Outcome) :=
  [g118_4, g171_1_20]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "sedmični časovi neposrednog obrazovno-odgojnog rada", unit := "sat" }]

/-- čl. 118 st. 4, its own conditions: "Изузетно од става (3) овог члана, директор школе може из оправданих разлога утврдити да наставник има до 30 часова непосредног образовно-одгојног рада, у периоду не дужем од једног полугодишта уз претходну сагласност Министарства." -/
def c118_4 : FRule Features Outcome :=
  ⟨"čl. 118 st. 4", [⟨fun f => decide (f.consent = true), (.atom (.cmp 0 .le 30 "sat"))⟩], Outcome.allowed⟩
def g118_4 : FRule Features Outcome := c118_4
/-- čl. 171 st. 1 tač. 20, its own conditions: "се утврди да наставник у оквиру 40-часовне радне седмице има више од 25 наставних часова свих облика непосредног одгојно-образовног рада (члан 118. став 2.);" -/
def c171_1_20 : FRule Features Outcome :=
  ⟨"čl. 171 st. 1 tač. 20", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "sat"))⟩], Outcome.fined⟩
def g171_1_20 : FRule Features Outcome := c171_1_20

def rules : List (FRule Features Outcome) :=
  [g118_4, g171_1_20]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c118_4 : Text.g118_4.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g118_4.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c171_1_20 : Text.g171_1_20.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g171_1_20.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([26], "čl. 118 st. 4", "čl. 171 st. 1 tač. 20"),
      ([26], "čl. 171 st. 1 tač. 20", "čl. 118 st. 4")] := by decide

theorem noexc_reach_c118_4 : Noexc.g118_4.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g118_4.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c171_1_20 : Noexc.g171_1_20.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g171_1_20.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A secondary school teacher in one 40-hour week, by the hours of direct work and whether the exception of čl. 118 st. 4 is in place. -/
structure Load where
  /-- the director's decision with the Ministry's prior consent (čl. 118 st. 4) -/
  consent : Bool
  /-- sedmični časovi neposrednog obrazovno-odgojnog rada, in sat -/
  hours : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Load`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Load where
  measures := Text.measures
  read s _ := s.hours
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Load`. -/
def feat (s : Load) : Features := ⟨s.consent⟩

/-- čl. 118 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c118_4 : Norm Load Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 118 st. 4") Text.c118_4 []

/-- čl. 171 st. 1 tač. 20, a duty with its exceptions čl. 118 st. 4. -/
abbrev n_c171_1_20 : Norm Load Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 171 st. 1 tač. 20") Text.c171_1_20 [(src "čl. 118 st. 4", fun f => decide (f.consent = true))]

/-- Without the exceptions čl. 118 st. 4 and čl. 171 st. 1 tač. 20 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c118_4_c171_1_20 : ∀ s, ¬ Collide n_c118_4 n_c171_1_20 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BpkZso118
