import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZo7

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zo-7.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obrtu čl. 7 st. 2 and čl. 23 st. 1: whose work a craftsman may use without an employment contract, by occupation.

* act: Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 75/21; jurisdiction `fbih`, rank `law`;
  version: 75/21 as published (no amendment).
* situation: A craftsman at work, by the occupation in which the craft is performed and whether a member of the common household is there to help.
* measures: .
* feature `occupation` (`osnovno` (osnovno zanimanje), `dopunsko` (dopunsko zanimanje), `dodatno` (dodatno zanimanje)): zanimanje (čl. 5 st. 1: "može obavljati obrt u osnovnom, dopunskom i dodatnom zanimanju").
* feature `helper` (yes/no): a member of the common household (čl. 23 st. 2) helps in the craftsman's presence (čl. 23 st. 1: "Članovi zajedničkog domaćinstva mogu u obavljanju obrta pomagati obrtniku").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* no gap search: the act states no domain of cases in which the craftsman's own work or a household member's help must be answered; a craftsman without a helper asks no such question.
* reading: The craftsman of čl. 7 st. 2 is in employment; the pensioner of st. 3, freed from the time limit only, is left out for both rules alike.
* reading: 'Isključivo samostalnim radom' is read as the person's own work without that of others: čl. 78 st. 1 tač. a restates it as 'isključivo svojim radom', and čl. 39 st. 2 sets 'samostalno' beside 'uz pomoć članova zajedničkog domaćinstva' as two ways of working.
* reading: Čl. 23 st. 1 is a permission; the grid's fixed outcomes compare it as the conduct it allows (the household member works along). That a household member is there to help is written as a condition of st. 1. Were it left out, čl. 7 st. 2 would be the narrower rule; whether it is one in law is the doubt to write in the finding.
* reading: Čl. 8 says who runs the craft (the manager), not whose help it may use, so it gives no rule here.
* not modelled (unsupported): čl. 7 st. 2, "najduže 20 sati sedmično": the weekly limit stands alone; no other provision states a limit on the same measure to compare it with.
* not modelled (unsupported): čl. 8, "isključivo putem voditelja obrta": who runs the craft, another question.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZo7

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 75/21). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/21", article }

/-- zanimanje (čl. 5 st. 1: "može obavljati obrt u osnovnom, dopunskom i dodatnom zanimanju"). -/
inductive Occupation where
  /-- osnovno zanimanje (čl. 7 st. 1) -/
  | osnovno
  /-- dopunsko zanimanje (čl. 7 st. 2) -/
  | dopunsko
  /-- dodatno zanimanje (čl. 8) -/
  | dodatno
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- zanimanje (čl. 5 st. 1: "može obavljati obrt u osnovnom, dopunskom i dodatnom zanimanju") -/
  occupation : Occupation
  /-- a member of the common household (čl. 23 st. 2) helps in the craftsman's presence (čl. 23 st. 1: "Članovi zajedničkog domaćinstva mogu u obavljanju obrta pomagati obrtniku") -/
  helper : Bool
  deriving DecidableEq, Repr

/-- occupation = osnovno, helper = false -/
def a0 : Features := ⟨.osnovno, false⟩
/-- occupation = osnovno, helper = true -/
def a1 : Features := ⟨.osnovno, true⟩
/-- occupation = dopunsko, helper = false -/
def a2 : Features := ⟨.dopunsko, false⟩
/-- occupation = dopunsko, helper = true -/
def a3 : Features := ⟨.dopunsko, true⟩
/-- occupation = dodatno, helper = false -/
def a4 : Features := ⟨.dodatno, false⟩
/-- occupation = dodatno, helper = true -/
def a5 : Features := ⟨.dodatno, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whose work the craft is performed with. -/
inductive Outcome where
  /-- isključivo samostalnim radom -/
  | own
  /-- pomagati obrtniku bez zasnivanja radnog odnosa -/
  | help
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 7 st. 2, its own conditions: "može obavljati obrt kao dopunsko zanimanje, isključivo samostalnim radom i to najduže 20 sati sedmično" -/
def c7_2 : FRule Features Outcome :=
  ⟨"čl. 7 st. 2", [⟨fun f => decide (f.occupation = .dopunsko), .always⟩], Outcome.own⟩
def g7_2 : FRule Features Outcome := c7_2
/-- čl. 23 st. 1, its own conditions: "Članovi zajedničkog domaćinstva mogu u obavljanju obrta pomagati obrtniku bez zasnivanja radnog odnosa na način da rade u njegovom prisustvu." -/
def c23_1 : FRule Features Outcome :=
  ⟨"čl. 23 st. 1", [⟨fun f => decide (f.helper = true), .always⟩], Outcome.help⟩
def g23_1 : FRule Features Outcome := c23_1

def rules : List (FRule Features Outcome) :=
  [g7_2, g23_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 7 st. 2", "čl. 23 st. 1"),
      ([], "čl. 23 st. 1", "čl. 7 st. 2")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

theorem text_reach_c7_2 : Text.g7_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_1 : Text.g23_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A craftsman at work, by the occupation in which the craft is performed and whether a member of the common household is there to help. -/
structure CraftWork where
  /-- zanimanje -/
  occupation : Occupation
  /-- a member of the common household (čl. 23 st. 2) helps in the craftsman's presence -/
  helper : Bool
  deriving DecidableEq, Repr

/-- The measures of a `CraftWork`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading CraftWork where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.osnovno, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `CraftWork`. -/
def feat (s : CraftWork) : Features := ⟨s.occupation, s.helper⟩

/-- čl. 7 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c7_2 : Norm CraftWork Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 7 st. 2") Text.c7_2 []

/-- čl. 23 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c23_1 : Norm CraftWork Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 23 st. 1") Text.c23_1 []

theorem collide_c7_2_c23_1 : Collide n_c7_2 n_c23_1 ⟨.dopunsko, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 7 st. 2 only, one under čl. 23 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c7_2_c23_1 : GenuineConflictAt n_c7_2 n_c23_1 ⟨.dopunsko, true⟩ :=
  ⟨collide_c7_2_c23_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.dopunsko, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.osnovno, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZo7
