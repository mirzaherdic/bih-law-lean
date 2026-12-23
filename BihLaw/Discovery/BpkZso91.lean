import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZso91

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zso-91.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o srednjem obrazovanju i odgoju čl. 91 st. 1–2: when a pupil sits the make-up exam, by the number of failing grades and the final grade.

* act: Закон о средњем образовању и одгоју, Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 10/11 (Serbian edition, Cyrillic) with 5/16, 9/20, 4/24 and 6/25 applied.
* situation: A secondary school pupil at the end of the second half-year, by the number of failing grades and whether the grade is the final one.
* measures: broj nedovoljnih ocjena na kraju drugog polugodišta (nedovoljna ocjena; čl. 91 st. 1: "има једну или двије недовољне оцјене").
* feature `final` (yes/no): a pupil of the final grade (čl. 91 st. 2: "ученик завршног разреда").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: three or more failing grades are outside čl. 91; čl. 80 st. 1 (the pupil who does not complete the grade may repeat it) and čl. 92 give their outcome without a number, so a hole of the grid there would not be a gap of the act.
* reading: 'једну или двије' is one to two; 'има једну недовољну оцјену' names no endpoint and is exactly one, since st. 1 writes 'једну или двије' for both. St. 2 opens with 'Изузетно' and permits an earlier exam.
* not modelled (unsupported): čl. 91 st. 3, "Ученик који не положи поправни испит, упућује се да понови разред.": the result of the exam, a later step.
* not modelled (unsupported): čl. 91 st. 4, "не положи поправни испит из једног предмета у редовном августовском року": subjects failed at the exam, a later step and another measure; an express exception to st. 3.
* not modelled (unsupported): čl. 80 st. 1, "Редован ученик који са успјехом не заврши разред, има право да понови разред.": names no number of failing grades; read, it is the outcome for three or more.
* not modelled (unsupported): čl. 92, "Ученик је завршио разред, односно образовање, када је успјешно завршио све обавезе": an open condition, no count.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZso91

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о средњем образовању и одгоју (Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- a pupil of the final grade (čl. 91 st. 2: "ученик завршног разреда") -/
  final : Bool
  deriving DecidableEq, Repr

/-- final = false -/
def a0 : Features := ⟨false⟩
/-- final = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- when the make-up exam is sat. -/
inductive Outcome where
  /-- у августовском испитном року -/
  | august
  /-- 15 дана након завршетка наставне године -/
  | early
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj nedovoljnih ocjena na kraju drugog polugodišta", unit := "nedovoljna ocjena" }]

/-- čl. 91 st. 1, its own conditions: "Ученик који на крају другог полугодишта односно образовања, има једну или двије недовољне оцјене упућује се на поправни испит у августовском испитном року." -/
def c91_1 : FRule Features Outcome :=
  ⟨"čl. 91 st. 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 1 "nedovoljna ocjena")) (.atom (.cmp 0 .le 2 "nedovoljna ocjena")))⟩], Outcome.august⟩
def g91_1 : FRule Features Outcome := c91_1
/-- čl. 91 st. 2, its own conditions: "Изузетно, ученик завршног разреда који на крају другог полугодишта односно образовања, има једну недовољну оцјену, може полагати поправни испит 15 дана након завршетка наставне године" -/
def c91_2 : FRule Features Outcome :=
  ⟨"čl. 91 st. 2", [⟨fun f => decide (f.final = true), (.atom (.cmp 0 .eq 1 "nedovoljna ocjena"))⟩], Outcome.early⟩
def g91_2 : FRule Features Outcome := c91_2

def rules : List (FRule Features Outcome) :=
  [g91_1, g91_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([1], "čl. 91 st. 1", "čl. 91 st. 2"),
      ([1], "čl. 91 st. 2", "čl. 91 st. 1")] := by decide

theorem text_reach_c91_1 : Text.g91_1.Holds a0 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g91_1.cond a0) = .found [[1]] by decide)
    (List.Mem.head _)

theorem text_reach_c91_2 : Text.g91_2.Holds a1 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g91_2.cond a1) = .found [[1]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A secondary school pupil at the end of the second half-year, by the number of failing grades and whether the grade is the final one. -/
structure Pupil where
  /-- a pupil of the final grade -/
  final : Bool
  /-- broj nedovoljnih ocjena na kraju drugog polugodišta, in nedovoljna ocjena -/
  fails : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Pupil`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Pupil where
  measures := Text.measures
  read s _ := s.fails
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Pupil`. -/
def feat (s : Pupil) : Features := ⟨s.final⟩

/-- čl. 91 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c91_1 : Norm Pupil Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 91 st. 1") Text.c91_1 []

/-- čl. 91 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c91_2 : Norm Pupil Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 91 st. 2") Text.c91_2 []

theorem collide_c91_1_c91_2 : Collide n_c91_1 n_c91_2 ⟨true, 1⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 91 st. 2 is strictly narrower than čl. 91 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c91_1_c91_2 : Settled n_c91_2 n_c91_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 1⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c91_1_c91_2 : ¬ GenuineConflict n_c91_1 n_c91_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c91_1_c91_2)

end BihLaw.Discovery.BpkZso91
