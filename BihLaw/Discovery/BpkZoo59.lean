import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZoo59

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zoo-59.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o osnovnom odgoju i obrazovanju čl. 59 st. 2, 5, 6, 8: moving up, make-up exam or repeating, by grade and number of failing grades at the end of the teaching year.

* act: Закон о основном одгоју и образовању, Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 5/16 (Serbian edition, Cyrillic) with 9/20, 8/23 and 6/25 applied.
* situation: A primary school pupil at the end of the teaching year, by the band of grades čl. 59 names and the number of failing grades ('недовољан (1)').
* measures: broj ocjena nedovoljan (1) na kraju nastavne godine (nedovoljna ocjena; čl. 59 st. 5: "на крају наставне године има једну или двије оцјене недовољан (1)").
* feature `grade` (`g1` (I разреда), `g24` (II, III и IV), `g58` (V, VI, VII, VIII), `g9` (IX разреда)): razred (čl. 59 st. 2: "Ученици I разреда").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every pupil with at least one failing grade: čl. 59 governs the pupil who does not meet the minimum standards (čl. 59 st. 1: "Уколико ученик не успијева задовољити минималне стандарде").
* reading: Measure: the whole number of failing final grades. 'једну или више' is at least one, 'једну или двије' one to two, 'више од двије' above two; 'има једну оцјену' (st. 8) names no endpoint and is exactly one, because st. 5 writes 'једну или двије' where it means both.
* reading: St. 8 is a permission that expressly derogates from st. 5 ('може бити изузет од одредбе из става 5. овог члана'). It is written without `unless` so that the overlap is searched; its condition is strictly narrower than that of st. 5.
* not modelled (unsupported): čl. 59 st. 3, "који по трећи пут стекне услов за превођење у наредни разред понавља разред": how many times the condition of st. 2 was met, another count; it takes the third-time pupil out of st. 2.
* not modelled (unsupported): čl. 59 st. 4, "могу захтијевати да њихово дијете понавља разред": the parents' request; an express exception to st. 2 decided by the teachers' council.
* not modelled (unsupported): čl. 59 st. 7, "Ученик који не задовољи на поправном испиту понавља разред.": the result of the exam, a later step.
* not modelled (unsupported): čl. 59 st. 9, "У случају да на овом поправном испиту ученик добије оцјену недовољан (1), упућује се да понови разред.": the result of the June exam, a later step.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZoo59

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о основном одгоју и образовању (Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25", article }

/-- razred (čl. 59 st. 2: "Ученици I разреда"). -/
inductive Grade where
  /-- I разреда (čl. 59 st. 2) -/
  | g1
  /-- II, III и IV (čl. 59 st. 2) -/
  | g24
  /-- V, VI, VII, VIII (čl. 59 st. 5) -/
  | g58
  /-- IX разреда (čl. 59 st. 8) -/
  | g9
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- razred (čl. 59 st. 2: "Ученици I разреда") -/
  grade : Grade
  deriving DecidableEq, Repr

/-- grade = g1 -/
def a0 : Features := ⟨.g1⟩
/-- grade = g24 -/
def a1 : Features := ⟨.g24⟩
/-- grade = g58 -/
def a2 : Features := ⟨.g58⟩
/-- grade = g9 -/
def a3 : Features := ⟨.g9⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what the paragraph says happens to the pupil. -/
inductive Outcome where
  /-- преводе се у наредни разред -/
  | prevodi
  /-- упућује се на поправни испит у августовском испитном року -/
  | avgust
  /-- понавља разред -/
  | ponavlja
  /-- у јунском или августовском испитном року -/
  | izbor
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj ocjena nedovoljan (1) na kraju nastavne godine", unit := "nedovoljna ocjena" }]

/-- čl. 59 st. 2, its own conditions: "Ученици I разреда, без обзира на остварени ниво постигнућа, односно ученици II, III и IV који на крају наставне године имају једну или више оцјена недовољан (1) преводе се у наредни разред." | "Ученици I разреда, без обзира на остварени ниво постигнућа, односно ученици II, III и IV који на крају наставне године имају једну или више оцјена недовољан (1) преводе се у наредни разред." -/
def c59_2 : FRule Features Outcome :=
  ⟨"čl. 59 st. 2", [⟨fun f => decide (f.grade = .g1), .always⟩, ⟨fun f => decide (f.grade = .g24), (.atom (.cmp 0 .ge 1 "nedovoljna ocjena"))⟩], Outcome.prevodi⟩
def g59_2 : FRule Features Outcome := c59_2
/-- čl. 59 st. 5, its own conditions: "Ученик V, VI, VII, VIII и IX разреда који на крају наставне године има једну или двије оцјене недовољан (1) упућује се на поправни испит у августовском испитном року." | "Ученик V, VI, VII, VIII и IX разреда који на крају наставне године има једну или двије оцјене недовољан (1) упућује се на поправни испит у августовском испитном року." -/
def c59_5 : FRule Features Outcome :=
  ⟨"čl. 59 st. 5", [⟨fun f => decide (f.grade = .g58), (.and (.atom (.cmp 0 .ge 1 "nedovoljna ocjena")) (.atom (.cmp 0 .le 2 "nedovoljna ocjena")))⟩, ⟨fun f => decide (f.grade = .g9), (.and (.atom (.cmp 0 .ge 1 "nedovoljna ocjena")) (.atom (.cmp 0 .le 2 "nedovoljna ocjena")))⟩], Outcome.avgust⟩
def g59_5 : FRule Features Outcome := c59_5
/-- čl. 59 st. 6, its own conditions: "Ученик V, VI, VII, VIII и IX разреда који на крају наставне године има више од двије оцјене недовољан (1) понавља разред." | "Ученик V, VI, VII, VIII и IX разреда који на крају наставне године има више од двије оцјене недовољан (1) понавља разред." -/
def c59_6 : FRule Features Outcome :=
  ⟨"čl. 59 st. 6", [⟨fun f => decide (f.grade = .g58), (.atom (.cmp 0 .gt 2 "nedovoljna ocjena"))⟩, ⟨fun f => decide (f.grade = .g9), (.atom (.cmp 0 .gt 2 "nedovoljna ocjena"))⟩], Outcome.ponavlja⟩
def g59_6 : FRule Features Outcome := c59_6
/-- čl. 59 st. 8, its own conditions: "Ученик IX разреда који на крају наставне године има једну оцјену недовољан (1) може бити изузет од одредбе из става 5. овог члана и по властитом избору поправни испит полагати у јунском или августовском испитном року." -/
def c59_8 : FRule Features Outcome :=
  ⟨"čl. 59 st. 8", [⟨fun f => decide (f.grade = .g9), (.atom (.cmp 0 .eq 1 "nedovoljna ocjena"))⟩], Outcome.izbor⟩
def g59_8 : FRule Features Outcome := c59_8

def rules : List (FRule Features Outcome) :=
  [g59_2, g59_5, g59_6, g59_8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every pupil with at least one failing grade: čl. 59 governs the pupil who does not meet the minimum standards. -/
def domain : Condition := (.atom (.cmp 0 .ge 1 "nedovoljna ocjena"))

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
    .found [([1], "čl. 59 st. 5", "čl. 59 st. 8"),
      ([1], "čl. 59 st. 8", "čl. 59 st. 5")] := by decide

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

theorem text_reach_c59_2 : Text.g59_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g59_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c59_5 : Text.g59_5.Holds a2 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g59_5.cond a2) = .found [[1]] by decide)
    (List.Mem.head _)

theorem text_reach_c59_6 : Text.g59_6.Holds a2 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g59_6.cond a2) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c59_8 : Text.g59_8.Holds a3 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g59_8.cond a3) = .found [[1]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A primary school pupil at the end of the teaching year, by the band of grades čl. 59 names and the number of failing grades ('недовољан (1)'). -/
structure Pupil where
  /-- razred -/
  grade : Grade
  /-- broj ocjena nedovoljan (1) na kraju nastavne godine, in nedovoljna ocjena -/
  fails : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Pupil`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Pupil where
  measures := Text.measures
  read s _ := s.fails
  build x := ⟨.g1, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Pupil`. -/
def feat (s : Pupil) : Features := ⟨s.grade⟩

/-- čl. 59 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c59_5 : Norm Pupil Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 59 st. 5") Text.c59_5 []

/-- čl. 59 st. 8, a duty with no exception written elsewhere. -/
abbrev n_c59_8 : Norm Pupil Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 59 st. 8") Text.c59_8 []

theorem collide_c59_5_c59_8 : Collide n_c59_5 n_c59_8 ⟨.g9, 1⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 59 st. 8 is strictly narrower than čl. 59 st. 5 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c59_5_c59_8 : Settled n_c59_8 n_c59_5 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.g58, 1⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c59_5_c59_8 : ¬ GenuineConflict n_c59_5 n_c59_8 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c59_5_c59_8)

end BihLaw.Discovery.BpkZoo59
