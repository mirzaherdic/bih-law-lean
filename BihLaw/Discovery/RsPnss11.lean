import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPnss11

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-pnss-11.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Pravilnik o normativima i standardima za finansiranje srednjih škola čl. 11: the post of coordinator of practical teaching, by the number of pupils in practice with an employer.

* act: Правилник о нормативима и стандардима за финансирање средњих школа, Službeni glasnik Republike Srpske 109/23, 5/24 (Исправка); jurisdiction `rs`, rank `bylaw`;
  version: 109/23 with the correction 5/24 applied in corpus/.
* situation: A secondary school, by the number of its pupils in practical teaching with an employer.
* measures: ученици на практичној настави код послодавца (učenik; čl. 11 st. 1: "има од 40 до 80 ученика на практичној настави код послодавца").
* no gap search: čl. 11 allows the post from 40 pupils on and does not say that every school has one.
* reading: Whole pupils: 80 and 81 meet; 'више од 160' starts at 161.
* reading: St. 3 gives 'још једно' post for every further 100 pupils on top of the full post of st. 2; that a school above 160 keeps the full post is read from 'још једно' and 'додатних'.
* not modelled (unsupported): čl. 11 st. 3, "за сваких додатних 100 ученика": the number of further posts is computed from the pupils above 160.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPnss11

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Правилник о нормативима и стандардима за финансирање средњих школа (Službeni glasnik Republike Srpske 109/23, 5/24 (Исправка)). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о нормативима и стандардима за финансирање средњих школа",
    gazette := "Službeni glasnik Republike Srpske 109/23, 5/24 (Исправка)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the post of coordinator the school may systematise. -/
inductive Outcome where
  /-- са непуним радним временом (50%) -/
  | half
  /-- са пуним радним временом (100%) -/
  | full
  /-- још једно радно мјесто -/
  | extra
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "ученици на практичној настави код послодавца", unit := "učenik" }]

/-- čl. 11 st. 1, its own conditions: "Школа која има од 40 до 80 ученика на практичној настави код послодавца у складу са чланом 9. ст. 2. т. 1. може систематизовати радно мјесто стручног сарадника координатор практичне наставе са непуним радним временом (50%)." -/
def c11_1 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 40 "učenik")) (.atom (.cmp 0 .le 80 "učenik")))⟩], Outcome.half⟩
def g11_1 : FRule Features Outcome := c11_1
/-- čl. 11 st. 2, its own conditions: "Школа која има од 81-160 ученика на практичној настави код послодавца у складу са чланом 9. ст. 2. т 1. може систематизовати радно мјесто стручног сарадника координатор практичне наставе са пуним радним временом (100%)." -/
def c11_2 : FRule Features Outcome :=
  ⟨"čl. 11 st. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 81 "učenik")) (.atom (.cmp 0 .le 160 "učenik")))⟩], Outcome.full⟩
def g11_2 : FRule Features Outcome := c11_2
/-- čl. 11 st. 3, its own conditions: "Школа која има више од 160 ученика на практичној настави код послодавца у складу са чланом 9. ст.2. т. 1. за сваких додатних 100 ученика може систематизовати још једно радно мјесто стручног сарадника координатор практичне наставе са непуним радним временом (50%)." -/
def c11_3 : FRule Features Outcome :=
  ⟨"čl. 11 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 160 "učenik"))⟩], Outcome.extra⟩
def g11_3 : FRule Features Outcome := c11_3

def rules : List (FRule Features Outcome) :=
  [g11_1, g11_2, g11_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c11_1 : Text.g11_1.Holds a0 (Logic.vecFun [40]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1.cond a0) = .found [[40]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_2 : Text.g11_2.Holds a0 (Logic.vecFun [81]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_2.cond a0) = .found [[81]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_3 : Text.g11_3.Holds a0 (Logic.vecFun [161]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_3.cond a0) = .found [[161]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsPnss11
