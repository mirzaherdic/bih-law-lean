import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsKup12

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-kup-12.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS collective agreement for the police čl. 12 st. 1–2: daily working time, by whether the work is organised in long shifts (turnusi).

* act: Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo, Službene novine Kantona Sarajevo 13/26; jurisdiction `canton-sarajevo`, rank `bylaw`;
  version: 13/26 as published.
* situation: The daily working time of one employee of the Ministry or the police of Kanton Sarajevo, by whether his work is organised in long shifts (čl. 8 tač. l). The other working time the Ministry or the police may set under st. 5 is left out.
* measures: .
* feature `turnus` (yes/no): the work is organised in long shifts (turnusi) (čl. 12 st. 2: "uposlenike čiji je rad organizovan u turnusima").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every employee: st. 1 speaks of the daily working time of employees without a restriction (čl. 12 st. 1: "Dnevno radno vrijeme uposlenika je osam sati.").
* exception read: čl. 12 st. 1 does not apply where turnus = true (čl. 12 st. 2: "Izuzetno od stava (1) ovog člana, dnevno radno vrijeme za uposlenike čiji je rad organizovan u turnusima"): st. 2 says itself that it is an exception to st. 1 ('Izuzetno od stava (1)'), for employees who work in long shifts
* reading: The exception of st. 2 is express; the noexc variant shows the collision it removes.
* not modelled (unsupported): čl. 12 st. 5, "mogu odrediti drugo radno vrijeme u skladu sa zakonom": an open power to set another working time; it fixes no value.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsKup12

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw, act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 13/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the work is organised in long shifts (turnusi) (čl. 12 st. 2: "uposlenike čiji je rad organizovan u turnusima") -/
  turnus : Bool
  deriving DecidableEq, Repr

/-- turnus = false -/
def a0 : Features := ⟨false⟩
/-- turnus = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the daily working time. -/
inductive Outcome where
  /-- osam sati -/
  | h8
  /-- 12 sati -/
  | h12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 12 st. 1, its own conditions: "Dnevno radno vrijeme uposlenika je osam sati." -/
def c12_1 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1", [⟨fun _ => true, .always⟩], Outcome.h8⟩
/-- čl. 12 st. 1 as the grid takes it, minus its exceptions (čl. 12 st. 2: "Izuzetno od stava (1) ovog člana, dnevno radno vrijeme za uposlenike čiji je rad organizovan u turnusima"). -/
def g12_1 : FRule Features Outcome := c12_1.minus [(fun f => decide (f.turnus = true))]
/-- čl. 12 st. 2, its own conditions: "Izuzetno od stava (1) ovog člana, dnevno radno vrijeme za uposlenike čiji je rad organizovan u turnusima je 12 sati." -/
def c12_2 : FRule Features Outcome :=
  ⟨"čl. 12 st. 2", [⟨fun f => decide (f.turnus = true), .always⟩], Outcome.h12⟩
def g12_2 : FRule Features Outcome := c12_2

def rules : List (FRule Features Outcome) :=
  [g12_1, g12_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every employee: st. 1 speaks of the daily working time of employees without a restriction. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 12 st. 1, its own conditions: "Dnevno radno vrijeme uposlenika je osam sati." -/
def c12_1 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1", [⟨fun _ => true, .always⟩], Outcome.h8⟩
def g12_1 : FRule Features Outcome := c12_1
/-- čl. 12 st. 2, its own conditions: "Izuzetno od stava (1) ovog člana, dnevno radno vrijeme za uposlenike čiji je rad organizovan u turnusima je 12 sati." -/
def c12_2 : FRule Features Outcome :=
  ⟨"čl. 12 st. 2", [⟨fun f => decide (f.turnus = true), .always⟩], Outcome.h12⟩
def g12_2 : FRule Features Outcome := c12_2

def rules : List (FRule Features Outcome) :=
  [g12_1, g12_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every employee: st. 1 speaks of the daily working time of employees without a restriction. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c12_1 : Text.g12_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_2 : Text.g12_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 12 st. 1", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 12 st. 1")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c12_1 : Noexc.g12_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c12_2 : Noexc.g12_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g12_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The daily working time of one employee of the Ministry or the police of Kanton Sarajevo, by whether his work is organised in long shifts (čl. 8 tač. l). The other working time the Ministry or the police may set under st. 5 is left out. -/
structure KsDailyWorkingTime where
  /-- the work is organised in long shifts (turnusi) -/
  turnus : Bool
  deriving DecidableEq, Repr

/-- The measures of a `KsDailyWorkingTime`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading KsDailyWorkingTime where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `KsDailyWorkingTime`. -/
def feat (s : KsDailyWorkingTime) : Features := ⟨s.turnus⟩

/-- čl. 12 st. 1, a duty with its exceptions čl. 12 st. 2. -/
abbrev n_c12_1 : Norm KsDailyWorkingTime Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1") Text.c12_1 [(src "čl. 12 st. 2", fun f => decide (f.turnus = true))]

/-- čl. 12 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c12_2 : Norm KsDailyWorkingTime Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 2") Text.c12_2 []

/-- Without the exceptions čl. 12 st. 1 and čl. 12 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c12_1_c12_2 : ∀ s, ¬ Collide n_c12_1 n_c12_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.KsKup12
