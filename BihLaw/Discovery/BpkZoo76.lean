import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZoo76

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zoo-76.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o osnovnom odgoju i obrazovanju čl. 76 st. 2–3: whether a teacher may have a number of weekly hours of direct teaching work.

* act: Закон о основном одгоју и образовању, Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 5/16 (Serbian edition, Cyrillic) with 9/20, 8/23 and 6/25 applied.
* situation: A primary school teacher in one working week, by the hours of direct work and whether the exception of st. 3 is in place.
* measures: sedmični časovi neposrednog odgojno-obrazovnog rada (sat; čl. 76 st. 2: "највише 25 часова свих врста и облика непосредног одгојно-образовног рада").
* feature `consent` (yes/no): the exception of st. 3 (the Ministry's prior consent, one half-year, the school's rules) (čl. 76 st. 3: "уз претходну сагласност Министарства").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: above 30 hours with the consent of st. 3 no rule of the grid speaks, only because st. 3 is not read a contrario there; 'до 30' leaves no doubt that more is not allowed, so a hole in the grid would not be a gap of the act.
* exception read: čl. 76 st. 2 (a contrario) does not apply where consent = true (čl. 76 st. 3: "Изузетно, наставник може"): st. 3 opens with 'Изузетно' and raises the same maximum of the same teacher for one half-year
* reading: Hours are whole lessons a week, all forms of direct work, as both paragraphs count them. The feature stands for all the conditions of st. 3 together.
* not modelled (unsupported): čl. 76 st. 4, "не може бити дуже од шест часова, а нити краће од два часа": the daily load, another measure; six hours on five days are the 30 of st. 3.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZoo76

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о основном одгоју и образовању (Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the exception of st. 3 (the Ministry's prior consent, one half-year, the school's rules) (čl. 76 st. 3: "уз претходну сагласност Министарства") -/
  consent : Bool
  deriving DecidableEq, Repr

/-- consent = false -/
def a0 : Features := ⟨false⟩
/-- consent = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the teacher may have that number of hours. -/
inductive Outcome where
  /-- имати -/
  | allowed
  /-- не може имати -/
  | barred
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "sedmični časovi neposrednog odgojno-obrazovnog rada", unit := "sat" }]

/-- čl. 76 st. 2, its own conditions: "Наставник у оквиру 40-сатне радне седмице може имати највише 25 часова свих врста и облика непосредног одгојно-образовног рада" -/
def c76_2 : FRule Features Outcome :=
  ⟨"čl. 76 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 25 "sat"))⟩], Outcome.allowed⟩
def g76_2 : FRule Features Outcome := c76_2
/-- čl. 76 st. 2 (a contrario), its own conditions: "Наставник у оквиру 40-сатне радне седмице може имати највише 25 часова свих врста и облика непосредног одгојно-образовног рада" -/
def c76_2_ac : FRule Features Outcome :=
  ⟨"čl. 76 st. 2 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "sat"))⟩], Outcome.barred⟩
/-- čl. 76 st. 2 (a contrario) as the grid takes it, minus its exceptions (čl. 76 st. 3: "Изузетно, наставник може"). -/
def g76_2_ac : FRule Features Outcome := c76_2_ac.minus [(fun f => decide (f.consent = true))]
/-- čl. 76 st. 3, its own conditions: "Изузетно, наставник може, најдуже за једно полугодиште, под условима утврђеним правилима школе, имати до 30 часова седмично непосредног одгојно-образовног рада са ученицима, уз претходну сагласност Министарства." -/
def c76_3 : FRule Features Outcome :=
  ⟨"čl. 76 st. 3", [⟨fun f => decide (f.consent = true), (.atom (.cmp 0 .le 30 "sat"))⟩], Outcome.allowed⟩
def g76_3 : FRule Features Outcome := c76_3

def rules : List (FRule Features Outcome) :=
  [g76_2, g76_2_ac, g76_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "sedmični časovi neposrednog odgojno-obrazovnog rada", unit := "sat" }]

/-- čl. 76 st. 2, its own conditions: "Наставник у оквиру 40-сатне радне седмице може имати највише 25 часова свих врста и облика непосредног одгојно-образовног рада" -/
def c76_2 : FRule Features Outcome :=
  ⟨"čl. 76 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 25 "sat"))⟩], Outcome.allowed⟩
def g76_2 : FRule Features Outcome := c76_2
/-- čl. 76 st. 2 (a contrario), its own conditions: "Наставник у оквиру 40-сатне радне седмице може имати највише 25 часова свих врста и облика непосредног одгојно-образовног рада" -/
def c76_2_ac : FRule Features Outcome :=
  ⟨"čl. 76 st. 2 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "sat"))⟩], Outcome.barred⟩
def g76_2_ac : FRule Features Outcome := c76_2_ac
/-- čl. 76 st. 3, its own conditions: "Изузетно, наставник може, најдуже за једно полугодиште, под условима утврђеним правилима школе, имати до 30 часова седмично непосредног одгојно-образовног рада са ученицима, уз претходну сагласност Министарства." -/
def c76_3 : FRule Features Outcome :=
  ⟨"čl. 76 st. 3", [⟨fun f => decide (f.consent = true), (.atom (.cmp 0 .le 30 "sat"))⟩], Outcome.allowed⟩
def g76_3 : FRule Features Outcome := c76_3

def rules : List (FRule Features Outcome) :=
  [g76_2, g76_2_ac, g76_3]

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

theorem text_reach_c76_2 : Text.g76_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g76_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c76_2_ac : Text.g76_2_ac.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g76_2_ac.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

theorem text_reach_c76_3 : Text.g76_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g76_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([26], "čl. 76 st. 2 (a contrario)", "čl. 76 st. 3"),
      ([26], "čl. 76 st. 3", "čl. 76 st. 2 (a contrario)")] := by decide

theorem noexc_reach_c76_2 : Noexc.g76_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g76_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c76_2_ac : Noexc.g76_2_ac.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g76_2_ac.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c76_3 : Noexc.g76_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g76_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A primary school teacher in one working week, by the hours of direct work and whether the exception of st. 3 is in place. -/
structure Load where
  /-- the exception of st. 3 (the Ministry's prior consent, one half-year, the school's rules) -/
  consent : Bool
  /-- sedmični časovi neposrednog odgojno-obrazovnog rada, in sat -/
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

/-- čl. 76 st. 2 (a contrario), a duty with its exceptions čl. 76 st. 3. -/
abbrev n_c76_2_ac : Norm Load Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 76 st. 2 (a contrario)") Text.c76_2_ac [(src "čl. 76 st. 3", fun f => decide (f.consent = true))]

/-- čl. 76 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c76_3 : Norm Load Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 76 st. 3") Text.c76_3 []

/-- Without the exceptions čl. 76 st. 2 (a contrario) and čl. 76 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c76_2_ac_c76_3 : ∀ s, ¬ Collide n_c76_2_ac n_c76_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BpkZoo76
