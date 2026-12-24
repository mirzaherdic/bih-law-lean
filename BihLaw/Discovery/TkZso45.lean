import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZso45

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zso-45.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o srednjem obrazovanju i odgoju čl. 45 st. 1–2 and čl. 165 st. 1 tač. a: whether a pupil may have a number of lessons a week.

* act: Закон о средњем образовању и одгоју, Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 10/20 (consolidated text) with the amendments to 18/25 applied (not an official consolidated text as a whole).
* situation: A pupil's lessons and other direct educational work in one week, and whether they make up lost lessons on the Ministry's special decision.
* measures: sedmični časovi nastave i ostalih vidova neposrednog rada (sat; čl. 45 st. 1: "не може износити више од 35 часова седмично").
* feature `decision` (yes/no): lost lessons made up on the Ministry's special decision (čl. 45 st. 2) (čl. 45 st. 2: "у случају надокнаде часова интензивном наставом, а на основу посебне одлуке Министарства").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: up to 35 hours a week no provision forbids anything, which is the meaning of st. 1 ('не може износити више од 35 часова'), not a gap.
* exception read: čl. 45 st. 1 does not apply where decision = true (čl. 45 st. 2: "Изузетно, школа може оптеретити ученика"): st. 2 opens with 'Изузетно' and allows the longer week for lessons made up on the Ministry's special decision
* exception read: čl. 165 st. 1 tač. a does not apply where decision = true (čl. 45 st. 2: "Изузетно, школа може оптеретити ученика"): st. 2 opens with 'Изузетно' and allows the longer week for lessons made up on the Ministry's special decision
* reading: Hours are whole lessons a week, teaching and other direct work together, as all three provisions count them. St. 1 'не може износити више од 35 часова' forbids every load above 35.
* reading: The offence of čl. 165 st. 1 tač. a is a load 'suprotno odredbi članka 45. stavak (1)'; a week allowed by the exception of st. 2 is not contrary to st. 1. The variant without the exception shows what this reading removes.
* not modelled (unsupported): čl. 45 st. 1, "у току дана ученик не може имати више од седам наставних часова": lessons in a day: another measure with one bound; st. 2 lifts only the weekly limit.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZso45

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о средњем образовању и одгоју (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- lost lessons made up on the Ministry's special decision (čl. 45 st. 2) (čl. 45 st. 2: "у случају надокнаде часова интензивном наставом, а на основу посебне одлуке Министарства") -/
  decision : Bool
  deriving DecidableEq, Repr

/-- decision = false -/
def a0 : Features := ⟨false⟩
/-- decision = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the week is allowed. -/
inductive Outcome where
  /-- може оптеретити -/
  | allowed
  /-- suprotno odredbi -/
  | barred
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "sedmični časovi nastave i ostalih vidova neposrednog rada", unit := "sat" }]

/-- čl. 45 st. 1, its own conditions: "Школа је дужна обезбиједити да укупно оптерећење ученика наставом и осталим видовима непосредног образовно-одгојног рада не може износити више од 35 часова седмично" -/
def c45_1 : FRule Features Outcome :=
  ⟨"čl. 45 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 35 "sat"))⟩], Outcome.barred⟩
/-- čl. 45 st. 1 as the grid takes it, minus its exceptions (čl. 45 st. 2: "Изузетно, школа може оптеретити ученика"). -/
def g45_1 : FRule Features Outcome := c45_1.minus [(fun f => decide (f.decision = true))]
/-- čl. 45 st. 2, its own conditions: "Изузетно, школа може оптеретити ученика наставом и осталим видовима непосредног одгојно- образовног рада са више од 35 часова седмично у случају надокнаде часова интензивном наставом, а на основу посебне одлуке Министарства" -/
def c45_2 : FRule Features Outcome :=
  ⟨"čl. 45 st. 2", [⟨fun f => decide (f.decision = true), (.atom (.cmp 0 .gt 35 "sat"))⟩], Outcome.allowed⟩
def g45_2 : FRule Features Outcome := c45_2
/-- čl. 165 st. 1 tač. a, its own conditions: "a) učenici u toku dana imaju više od sedam, odnosno u toku tjedna imaju više od 35 časova nastave i ostalih vidova neposrednog obrazovno-odgojnog rada suprotno odredbi članka 45. stavak (1)" -/
def c165_1_a : FRule Features Outcome :=
  ⟨"čl. 165 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .gt 35 "sat"))⟩], Outcome.barred⟩
/-- čl. 165 st. 1 tač. a as the grid takes it, minus its exceptions (čl. 45 st. 2: "Изузетно, школа може оптеретити ученика"). -/
def g165_1_a : FRule Features Outcome := c165_1_a.minus [(fun f => decide (f.decision = true))]

def rules : List (FRule Features Outcome) :=
  [g45_1, g45_2, g165_1_a]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "sedmični časovi nastave i ostalih vidova neposrednog rada", unit := "sat" }]

/-- čl. 45 st. 1, its own conditions: "Школа је дужна обезбиједити да укупно оптерећење ученика наставом и осталим видовима непосредног образовно-одгојног рада не може износити више од 35 часова седмично" -/
def c45_1 : FRule Features Outcome :=
  ⟨"čl. 45 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 35 "sat"))⟩], Outcome.barred⟩
def g45_1 : FRule Features Outcome := c45_1
/-- čl. 45 st. 2, its own conditions: "Изузетно, школа може оптеретити ученика наставом и осталим видовима непосредног одгојно- образовног рада са више од 35 часова седмично у случају надокнаде часова интензивном наставом, а на основу посебне одлуке Министарства" -/
def c45_2 : FRule Features Outcome :=
  ⟨"čl. 45 st. 2", [⟨fun f => decide (f.decision = true), (.atom (.cmp 0 .gt 35 "sat"))⟩], Outcome.allowed⟩
def g45_2 : FRule Features Outcome := c45_2
/-- čl. 165 st. 1 tač. a, its own conditions: "a) učenici u toku dana imaju više od sedam, odnosno u toku tjedna imaju više od 35 časova nastave i ostalih vidova neposrednog obrazovno-odgojnog rada suprotno odredbi članka 45. stavak (1)" -/
def c165_1_a : FRule Features Outcome :=
  ⟨"čl. 165 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .gt 35 "sat"))⟩], Outcome.barred⟩
def g165_1_a : FRule Features Outcome := c165_1_a

def rules : List (FRule Features Outcome) :=
  [g45_1, g45_2, g165_1_a]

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

theorem text_reach_c45_1 : Text.g45_1.Holds a0 (Logic.vecFun [36]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g45_1.cond a0) = .found [[36]] by decide)
    (List.Mem.head _)

theorem text_reach_c45_2 : Text.g45_2.Holds a1 (Logic.vecFun [36]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g45_2.cond a1) = .found [[36]] by decide)
    (List.Mem.head _)

theorem text_reach_c165_1_a : Text.g165_1_a.Holds a0 (Logic.vecFun [36]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g165_1_a.cond a0) = .found [[36]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([36], "čl. 45 st. 1", "čl. 45 st. 2"),
      ([36], "čl. 45 st. 2", "čl. 45 st. 1"),
      ([36], "čl. 45 st. 2", "čl. 165 st. 1 tač. a"),
      ([36], "čl. 165 st. 1 tač. a", "čl. 45 st. 2")] := by decide

theorem noexc_reach_c45_1 : Noexc.g45_1.Holds a0 (Logic.vecFun [36]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g45_1.cond a0) = .found [[36]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c45_2 : Noexc.g45_2.Holds a1 (Logic.vecFun [36]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g45_2.cond a1) = .found [[36]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c165_1_a : Noexc.g165_1_a.Holds a0 (Logic.vecFun [36]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g165_1_a.cond a0) = .found [[36]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A pupil's lessons and other direct educational work in one week, and whether they make up lost lessons on the Ministry's special decision. -/
structure WeeklyLoad where
  /-- lost lessons made up on the Ministry's special decision (čl. 45 st. 2) -/
  decision : Bool
  /-- sedmični časovi nastave i ostalih vidova neposrednog rada, in sat -/
  hours : Nat
  deriving DecidableEq, Repr

/-- The measures of a `WeeklyLoad`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading WeeklyLoad where
  measures := Text.measures
  read s _ := s.hours
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `WeeklyLoad`. -/
def feat (s : WeeklyLoad) : Features := ⟨s.decision⟩

/-- čl. 45 st. 1, a duty with its exceptions čl. 45 st. 2. -/
abbrev n_c45_1 : Norm WeeklyLoad Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 45 st. 1") Text.c45_1 [(src "čl. 45 st. 2", fun f => decide (f.decision = true))]

/-- čl. 45 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c45_2 : Norm WeeklyLoad Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 45 st. 2") Text.c45_2 []

/-- čl. 165 st. 1 tač. a, a duty with its exceptions čl. 45 st. 2. -/
abbrev n_c165_1_a : Norm WeeklyLoad Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 165 st. 1 tač. a") Text.c165_1_a [(src "čl. 45 st. 2", fun f => decide (f.decision = true))]

/-- Without the exceptions čl. 45 st. 1 and čl. 45 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c45_1_c45_2 : ∀ s, ¬ Collide n_c45_1 n_c45_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 45 st. 2 and čl. 165 st. 1 tač. a collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c45_2_c165_1_a : ∀ s, ¬ Collide n_c45_2 n_c165_1_a s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.TkZso45
