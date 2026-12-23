import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZoo28

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zoo-28.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o osnovnom odgoju i obrazovanju čl. 28 st. 3–4: how many working days teaching lasts, by grade.

* act: Закон о основном одгоју и образовању, Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 5/16 (Serbian edition, Cyrillic) with 9/20, 8/23 and 6/25 applied.
* situation: A grade of a regular or special primary school in one school year.
* measures: .
* feature `grade` (`first` (првих разреда), `middle` (ученици II), `final` (завршном разреду)): razred (čl. 28 st. 4: "Настава у завршном разреду школе").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every grade of a regular or special primary school (čl. 28 st. 3: "Настава у редовној и специјалној основној школи").
* reading: St. 3 is written for every grade, as its words say; st. 4 gives the final and first grades their own number and names the school of st. 3. The overlap is searched, not assumed away. 'middle' stands for grades II to VIII.
* not modelled (unsupported): čl. 28 st. 3, "у оквиру 175 наставних дана, односно 35 наставних седмица": teaching days in which the content is delivered, another measure than the working days.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZoo28

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о основном одгоју и образовању (Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25", article }

/-- razred (čl. 28 st. 4: "Настава у завршном разреду школе"). -/
inductive Grade where
  /-- првих разреда (čl. 28 st. 4) -/
  | first
  /-- ученици II (čl. 59 st. 2) -/
  | middle
  /-- завршном разреду (čl. 28 st. 4) -/
  | final
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- razred (čl. 28 st. 4: "Настава у завршном разреду школе") -/
  grade : Grade
  deriving DecidableEq, Repr

/-- grade = first -/
def a0 : Features := ⟨.first⟩
/-- grade = middle -/
def a1 : Features := ⟨.middle⟩
/-- grade = final -/
def a2 : Features := ⟨.final⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the length of teaching in working days. -/
inductive Outcome where
  /-- 185 радних дана -/
  | d185
  /-- 175 радних дана -/
  | d175
  /-- 180 радних дана -/
  | d180
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 28 st. 3, its own conditions: "Настава у редовној и специјалној основној школи изводи се по полугодиштима и траје 185 радних дана" -/
def c28_3 : FRule Features Outcome :=
  ⟨"čl. 28 st. 3", [⟨fun _ => true, .always⟩], Outcome.d185⟩
def g28_3 : FRule Features Outcome := c28_3
/-- čl. 28 st. 4 clause 1, its own conditions: "Настава у завршном разреду школе, из преТходног става овог члана, траје 175 радних дана" -/
def c28_4_k1 : FRule Features Outcome :=
  ⟨"čl. 28 st. 4 clause 1", [⟨fun f => decide (f.grade = .final), .always⟩], Outcome.d175⟩
def g28_4_k1 : FRule Features Outcome := c28_4_k1
/-- čl. 28 st. 4 clause 3, its own conditions: "настава за ученике првих разреда траје 180 радних дана" -/
def c28_4_k3 : FRule Features Outcome :=
  ⟨"čl. 28 st. 4 clause 3", [⟨fun f => decide (f.grade = .first), .always⟩], Outcome.d180⟩
def g28_4_k3 : FRule Features Outcome := c28_4_k3

def rules : List (FRule Features Outcome) :=
  [g28_3, g28_4_k1, g28_4_k3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every grade of a regular or special primary school. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 28 st. 3", "čl. 28 st. 4 clause 3"),
      ([], "čl. 28 st. 4 clause 3", "čl. 28 st. 3")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 28 st. 3", "čl. 28 st. 4 clause 1"),
      ([], "čl. 28 st. 4 clause 1", "čl. 28 st. 3")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c28_3 : Text.g28_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c28_4_k1 : Text.g28_4_k1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_4_k1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c28_4_k3 : Text.g28_4_k3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_4_k3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A grade of a regular or special primary school in one school year. -/
structure ClassYear where
  /-- razred -/
  grade : Grade
  deriving DecidableEq, Repr

/-- The measures of a `ClassYear`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ClassYear where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.first⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `ClassYear`. -/
def feat (s : ClassYear) : Features := ⟨s.grade⟩

/-- čl. 28 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c28_3 : Norm ClassYear Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 28 st. 3") Text.c28_3 []

/-- čl. 28 st. 4 clause 3, a duty with no exception written elsewhere. -/
abbrev n_c28_4_k3 : Norm ClassYear Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 28 st. 4 clause 3") Text.c28_4_k3 []

/-- čl. 28 st. 4 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c28_4_k1 : Norm ClassYear Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 28 st. 4 clause 1") Text.c28_4_k1 []

theorem collide_c28_3_c28_4_k3 : Collide n_c28_3 n_c28_4_k3 ⟨.first⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 28 st. 4 clause 3 is strictly narrower than čl. 28 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c28_3_c28_4_k3 : Settled n_c28_4_k3 n_c28_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.middle⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c28_3_c28_4_k3 : ¬ GenuineConflict n_c28_3 n_c28_4_k3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c28_3_c28_4_k3)

theorem collide_c28_3_c28_4_k1 : Collide n_c28_3 n_c28_4_k1 ⟨.final⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 28 st. 4 clause 1 is strictly narrower than čl. 28 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c28_3_c28_4_k1 : Settled n_c28_4_k1 n_c28_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.first⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c28_3_c28_4_k1 : ¬ GenuineConflict n_c28_3 n_c28_4_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c28_3_c28_4_k1)

end BihLaw.Discovery.BpkZoo28
