import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPous26

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-pous-26.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Pravilnik o ocjenjivanju učenika u srednjoj školi čl. 26 st. 1: the conduct grade by the number of unexcused lessons.

* act: Правилник о оцјењивању ученика у настави и полагању испита у средњој школи, Službeni glasnik Republike Srpske 24/19; jurisdiction `rs`, rank `bylaw`;
  version: 24/19 as published (no amendment in the corpus).
* situation: A secondary school pupil in a school year, by the number of lessons missed without excuse.
* measures: неоправдано изостајање са наставе (sat; čl. 26 st. 1 tač. 2: "неоправдано изостајање са наставе од 11 до 15 часова").
* no gap search: čl. 26 st. 1 lowers the grade in the cases it lists and names no domain of absences it must cover: fewer than six lessons lower nothing.
* reading: Only the absence bands are on the grid. The other words of each point (the reprimand, the breach of duties) are taken as met alike in every rule; how they join the absences ('или … и') is discussed in BIH-0302.
* reading: 'од X до Y' is inclusive at both ends, in whole lessons.
* not modelled (unsupported): čl. 26 st. 1 tač. 3, "за укор директора или наставничког вијећа школе": the reprimand is no number; tač. 3 and 4 name the same one (BIH-0302).
* not modelled (unsupported): čl. 26 st. 2, "У случају да ученик направи тежу повреду обавезе, наставничко вијеће школе изриче васпитно-дисциплинску мјеру искључење ученика из школе.": a measure for a breach, with no count of lessons.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPous26

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Правилник о оцјењивању ученика у настави и полагању испита у средњој школи (Službeni glasnik Republike Srpske 24/19). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о оцјењивању ученика у настави и полагању испита у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the descriptive conduct grade, or the end of the status of a regular pupil. -/
inductive Outcome where
  /-- врлодобро -/
  | vrlodobro
  /-- добар -/
  | dobar
  /-- задовољава -/
  | zadovoljava
  /-- лоше -/
  | lose
  /-- престаје му статус редовног ученика -/
  | ends
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "неоправдано изостајање са наставе", unit := "sat" }]

/-- čl. 26 st. 1 tač. 1, its own conditions: "неоправдано изостајање са наставе од шест до десет часова и за неизвршавање школских обавеза, владање се оцјењује описном оцјеном врлодобро" -/
def c26_1_1 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 6 "sat")) (.atom (.cmp 0 .le 10 "sat")))⟩], Outcome.vrlodobro⟩
def g26_1_1 : FRule Features Outcome := c26_1_1
/-- čl. 26 st. 1 tač. 2, its own conditions: "неоправдано изостајање са наставе од 11 до 15 часова и за повреде обавеза, владање се оцјењује описном оцјеном добар" -/
def c26_1_2 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 11 "sat")) (.atom (.cmp 0 .le 15 "sat")))⟩], Outcome.dobar⟩
def g26_1_2 : FRule Features Outcome := c26_1_2
/-- čl. 26 st. 1 tač. 3, its own conditions: "неоправдано изостајање са наставе од 16 до 21 часа и за теже повреде обавеза, владање се оцјењује описном оцјеном задовољава" -/
def c26_1_3 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 16 "sat")) (.atom (.cmp 0 .le 21 "sat")))⟩], Outcome.zadovoljava⟩
def g26_1_3 : FRule Features Outcome := c26_1_3
/-- čl. 26 st. 1 tač. 4, its own conditions: "неоправдано изостајање са наставе од 21 до 26 часова и за теже повреде обавеза, владање се оцјењује описном оцјеном лоше" -/
def c26_1_4 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 21 "sat")) (.atom (.cmp 0 .le 26 "sat")))⟩], Outcome.lose⟩
def g26_1_4 : FRule Features Outcome := c26_1_4
/-- čl. 26 st. 1 tač. 5, its own conditions: "ако ученик неоправдано изостане са наставе више од 26 часова, престаје му статус редовног ученика" -/
def c26_1_5 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. 5", [⟨fun _ => true, (.atom (.cmp 0 .gt 26 "sat"))⟩], Outcome.ends⟩
def g26_1_5 : FRule Features Outcome := c26_1_5

def rules : List (FRule Features Outcome) :=
  [g26_1_1, g26_1_2, g26_1_3, g26_1_4, g26_1_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([21], "čl. 26 st. 1 tač. 3", "čl. 26 st. 1 tač. 4"),
      ([21], "čl. 26 st. 1 tač. 4", "čl. 26 st. 1 tač. 3")] := by decide

theorem text_reach_c26_1_1 : Text.g26_1_1.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_1.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_2 : Text.g26_1_2.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_2.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_3 : Text.g26_1_3.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_3.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_4 : Text.g26_1_4.Holds a0 (Logic.vecFun [21]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_4.cond a0) = .found [[21]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_5 : Text.g26_1_5.Holds a0 (Logic.vecFun [27]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_5.cond a0) = .found [[27]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A secondary school pupil in a school year, by the number of lessons missed without excuse. -/
structure Absence where
  /-- неоправдано изостајање са наставе, in sat -/
  lessons : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Absence`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Absence where
  measures := Text.measures
  read s _ := s.lessons
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Absence`. -/
def feat (s : Absence) : Features := ⟨⟩

/-- čl. 26 st. 1 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c26_1_3 : Norm Absence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 1 tač. 3") Text.c26_1_3 []

/-- čl. 26 st. 1 tač. 4, a duty with no exception written elsewhere. -/
abbrev n_c26_1_4 : Norm Absence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 1 tač. 4") Text.c26_1_4 []

theorem collide_c26_1_3_c26_1_4 : Collide n_c26_1_3 n_c26_1_4 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 1 tač. 3 only, one under čl. 26 st. 1 tač. 4 only): no
priority rule settles the collision. -/
theorem genuine_c26_1_3_c26_1_4 : GenuineConflictAt n_c26_1_3 n_c26_1_4 ⟨21⟩ :=
  ⟨collide_c26_1_3_c26_1_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨22⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsPous26
