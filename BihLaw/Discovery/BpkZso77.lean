import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZso77

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zso-77.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o srednjem obrazovanju i odgoju čl. 77 st. 8–10 and čl. 78 st. 1: whether an applicant must take the entrance exam, by kind of school and exemption.

* act: Закон о средњем образовању и одгоју, Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 10/11 (Serbian edition, Cyrillic) with 5/16, 9/20, 4/24 and 6/25 applied.
* situation: An applicant for the first grade of a secondary school in the first round, by the kind of school and whether čl. 77 st. 9 exempts the applicant.
* measures: .
* feature `school` (`gim` (гимназија), `teh` (средња техничка школа), `umj` (средња умјетничка школа), `vje` (средња вјерска школа), `str` (средња стручна школа)): vrsta srednje škole (čl. 57 st. 1: "На подручју Кантона могу се основати сљедеће школе").
* feature `exempt` (yes/no): an applicant of čl. 77 st. 9 (excellent in every subject and exemplary behaviour, or with developmental difficulties under an adapted curriculum) (čl. 77 st. 9: "Од полагања пријемног испита ослобађају се ученици који су имали одличан успјех из свих предмета").
* the search runs once per feature assignment (10, `assignments`), each a threshold grid.
* gap domain: every applicant for the first grade of the five kinds of school (čl. 77 st. 1: "У први разред школе уписује се лице као редовни ученик").
* exception read: čl. 77 st. 8 does not apply where exempt = true (čl. 77 st. 9: "Од полагања пријемног испита ослобађају се ученици"): st. 9 releases from the exam the paragraph before it prescribes
* reading: St. 9 names no kind of school and is written for every applicant. Čl. 78 st. 1 permits enrolment 'ако положе пријемни испит': without the exam there is none, so the exam is needed.
* reading: St. 9 is read as an exception to st. 8 only. Whether it also reaches the exam of čl. 78 st. 1 is what BIH-0732 leaves open, so that pair is searched without `unless`.
* reading: Only the first round is in the situation, as st. 8 says; schools for pupils with developmental difficulties, mixed schools and centres are left out for every rule alike.
* not modelled (unsupported): čl. 77 st. 8, "осим стручног дијела испита – практичног рада у умјетничким школама": the eliminatory part of the art schools' exam: whether st. 9 releases from it is the doubt written in BIH-0732.
* not modelled (unsupported): čl. 77 st. 1, "није старије од 18 година у моменту уписа": the age at enrolment, one threshold, another question.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZso77

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о средњем образовању и одгоју (Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25", article }

/-- vrsta srednje škole (čl. 57 st. 1: "На подручју Кантона могу се основати сљедеће школе"). -/
inductive School where
  /-- гимназија (čl. 57 st. 1 tač. a) -/
  | gim
  /-- средња техничка школа (čl. 57 st. 1 tač. v) -/
  | teh
  /-- средња умјетничка школа (čl. 57 st. 1 tač. b) -/
  | umj
  /-- средња вјерска школа (čl. 57 st. 1 tač. e) -/
  | vje
  /-- средња стручна школа (čl. 57 st. 1 tač. g) -/
  | str
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta srednje škole (čl. 57 st. 1: "На подручју Кантона могу се основати сљедеће школе") -/
  school : School
  /-- an applicant of čl. 77 st. 9 (excellent in every subject and exemplary behaviour, or with developmental difficulties under an adapted curriculum) (čl. 77 st. 9: "Од полагања пријемног испита ослобађају се ученици који су имали одличан успјех из свих предмета") -/
  exempt : Bool
  deriving DecidableEq, Repr

/-- school = gim, exempt = false -/
def a0 : Features := ⟨.gim, false⟩
/-- school = gim, exempt = true -/
def a1 : Features := ⟨.gim, true⟩
/-- school = teh, exempt = false -/
def a2 : Features := ⟨.teh, false⟩
/-- school = teh, exempt = true -/
def a3 : Features := ⟨.teh, true⟩
/-- school = umj, exempt = false -/
def a4 : Features := ⟨.umj, false⟩
/-- school = umj, exempt = true -/
def a5 : Features := ⟨.umj, true⟩
/-- school = vje, exempt = false -/
def a6 : Features := ⟨.vje, false⟩
/-- school = vje, exempt = true -/
def a7 : Features := ⟨.vje, true⟩
/-- school = str, exempt = false -/
def a8 : Features := ⟨.str, false⟩
/-- school = str, exempt = true -/
def a9 : Features := ⟨.str, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the entrance exam is needed. -/
inductive Outcome where
  /-- полажу пријемни испит -/
  | needed
  /-- не полажу пријемни испит -/
  | none
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 77 st. 8, its own conditions: "Ученици који конкуришу у гимназије, техничке и сродне школе и умјетничке школе у првом конкурсном року полажу пријемни испит" | "Ученици који конкуришу у гимназије, техничке и сродне школе и умјетничке школе у првом конкурсном року полажу пријемни испит" | "Ученици који конкуришу у гимназије, техничке и сродне школе и умјетничке школе у првом конкурсном року полажу пријемни испит" -/
def c77_8 : FRule Features Outcome :=
  ⟨"čl. 77 st. 8", [⟨fun f => decide (f.school = .gim), .always⟩, ⟨fun f => decide (f.school = .teh), .always⟩, ⟨fun f => decide (f.school = .umj), .always⟩], Outcome.needed⟩
/-- čl. 77 st. 8 as the grid takes it, minus its exceptions (čl. 77 st. 9: "Од полагања пријемног испита ослобађају се ученици"). -/
def g77_8 : FRule Features Outcome := c77_8.minus [(fun f => decide (f.exempt = true))]
/-- čl. 77 st. 9, its own conditions: "Од полагања пријемног испита ослобађају се ученици који су имали одличан успјех из свих предмета" -/
def c77_9 : FRule Features Outcome :=
  ⟨"čl. 77 st. 9", [⟨fun f => decide (f.exempt = true), .always⟩], Outcome.none⟩
def g77_9 : FRule Features Outcome := c77_9
/-- čl. 77 st. 10, its own conditions: "Ученици који конкуришу у средње стручне школе не полажу пријемни испит." -/
def c77_10 : FRule Features Outcome :=
  ⟨"čl. 77 st. 10", [⟨fun f => decide (f.school = .str), .always⟩], Outcome.none⟩
def g77_10 : FRule Features Outcome := c77_10
/-- čl. 78 st. 1, its own conditions: "У средњу умјетничку и средњу вјерску школу могу се уписати ученици који су са успјехом завршили редовно основно образовање и одгој и ако положе пријемни испит." | "У средњу умјетничку и средњу вјерску школу могу се уписати ученици који су са успјехом завршили редовно основно образовање и одгој и ако положе пријемни испит." -/
def c78_1 : FRule Features Outcome :=
  ⟨"čl. 78 st. 1", [⟨fun f => decide (f.school = .umj), .always⟩, ⟨fun f => decide (f.school = .vje), .always⟩], Outcome.needed⟩
def g78_1 : FRule Features Outcome := c78_1

def rules : List (FRule Features Outcome) :=
  [g77_8, g77_9, g77_10, g78_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every applicant for the first grade of the five kinds of school. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 77 st. 8, its own conditions: "Ученици који конкуришу у гимназије, техничке и сродне школе и умјетничке школе у првом конкурсном року полажу пријемни испит" | "Ученици који конкуришу у гимназије, техничке и сродне школе и умјетничке школе у првом конкурсном року полажу пријемни испит" | "Ученици који конкуришу у гимназије, техничке и сродне школе и умјетничке школе у првом конкурсном року полажу пријемни испит" -/
def c77_8 : FRule Features Outcome :=
  ⟨"čl. 77 st. 8", [⟨fun f => decide (f.school = .gim), .always⟩, ⟨fun f => decide (f.school = .teh), .always⟩, ⟨fun f => decide (f.school = .umj), .always⟩], Outcome.needed⟩
def g77_8 : FRule Features Outcome := c77_8
/-- čl. 77 st. 9, its own conditions: "Од полагања пријемног испита ослобађају се ученици који су имали одличан успјех из свих предмета" -/
def c77_9 : FRule Features Outcome :=
  ⟨"čl. 77 st. 9", [⟨fun f => decide (f.exempt = true), .always⟩], Outcome.none⟩
def g77_9 : FRule Features Outcome := c77_9
/-- čl. 77 st. 10, its own conditions: "Ученици који конкуришу у средње стручне школе не полажу пријемни испит." -/
def c77_10 : FRule Features Outcome :=
  ⟨"čl. 77 st. 10", [⟨fun f => decide (f.school = .str), .always⟩], Outcome.none⟩
def g77_10 : FRule Features Outcome := c77_10
/-- čl. 78 st. 1, its own conditions: "У средњу умјетничку и средњу вјерску школу могу се уписати ученици који су са успјехом завршили редовно основно образовање и одгој и ако положе пријемни испит." | "У средњу умјетничку и средњу вјерску школу могу се уписати ученици који су са успјехом завршили редовно основно образовање и одгој и ако положе пријемни испит." -/
def c78_1 : FRule Features Outcome :=
  ⟨"čl. 78 st. 1", [⟨fun f => decide (f.school = .umj), .always⟩, ⟨fun f => decide (f.school = .vje), .always⟩], Outcome.needed⟩
def g78_1 : FRule Features Outcome := c78_1

def rules : List (FRule Features Outcome) :=
  [g77_8, g77_9, g77_10, g78_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every applicant for the first grade of the five kinds of school. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 77 st. 9", "čl. 78 st. 1"),
      ([], "čl. 78 st. 1", "čl. 77 st. 9")] := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 77 st. 9", "čl. 78 st. 1"),
      ([], "čl. 78 st. 1", "čl. 77 st. 9")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c77_8 : Text.g77_8.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g77_8.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c77_9 : Text.g77_9.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g77_9.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c77_10 : Text.g77_10.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g77_10.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c78_1 : Text.g78_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g78_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 77 st. 8", "čl. 77 st. 9"),
      ([], "čl. 77 st. 9", "čl. 77 st. 8")] := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 77 st. 8", "čl. 77 st. 9"),
      ([], "čl. 77 st. 9", "čl. 77 st. 8")] := by decide

/-- Noexc, a4: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) = .none := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 77 st. 8", "čl. 77 st. 9"),
      ([], "čl. 77 st. 9", "čl. 77 st. 8"),
      ([], "čl. 77 st. 9", "čl. 78 st. 1"),
      ([], "čl. 78 st. 1", "čl. 77 st. 9")] := by decide

/-- Noexc, a6: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) = .none := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 77 st. 9", "čl. 78 st. 1"),
      ([], "čl. 78 st. 1", "čl. 77 st. 9")] := by decide

/-- Noexc, a8: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) = .none := by decide

/-- Noexc, a9: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) = .none := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc, a4: every value of the domain has an outcome. -/
theorem noexc_gaps_4 : checkGaps (Noexc.schedule.at a4) Noexc.domain = .none := by decide

/-- Noexc, a5: every value of the domain has an outcome. -/
theorem noexc_gaps_5 : checkGaps (Noexc.schedule.at a5) Noexc.domain = .none := by decide

/-- Noexc, a6: every value of the domain has an outcome. -/
theorem noexc_gaps_6 : checkGaps (Noexc.schedule.at a6) Noexc.domain = .none := by decide

/-- Noexc, a7: every value of the domain has an outcome. -/
theorem noexc_gaps_7 : checkGaps (Noexc.schedule.at a7) Noexc.domain = .none := by decide

/-- Noexc, a8: every value of the domain has an outcome. -/
theorem noexc_gaps_8 : checkGaps (Noexc.schedule.at a8) Noexc.domain = .none := by decide

/-- Noexc, a9: every value of the domain has an outcome. -/
theorem noexc_gaps_9 : checkGaps (Noexc.schedule.at a9) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c77_8 : Noexc.g77_8.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g77_8.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c77_9 : Noexc.g77_9.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g77_9.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c77_10 : Noexc.g77_10.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g77_10.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c78_1 : Noexc.g78_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g78_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An applicant for the first grade of a secondary school in the first round, by the kind of school and whether čl. 77 st. 9 exempts the applicant. -/
structure Applicant where
  /-- vrsta srednje škole -/
  school : School
  /-- an applicant of čl. 77 st. 9 (excellent in every subject and exemplary behaviour, or with developmental difficulties under an adapted curriculum) -/
  exempt : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Applicant`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Applicant where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.gim, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Applicant`. -/
def feat (s : Applicant) : Features := ⟨s.school, s.exempt⟩

/-- čl. 77 st. 9, a duty with no exception written elsewhere. -/
abbrev n_c77_9 : Norm Applicant Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 77 st. 9") Text.c77_9 []

/-- čl. 78 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c78_1 : Norm Applicant Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 78 st. 1") Text.c78_1 []

/-- čl. 77 st. 8, a duty with its exceptions čl. 77 st. 9. -/
abbrev n_c77_8 : Norm Applicant Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 77 st. 8") Text.c77_8 [(src "čl. 77 st. 9", fun f => decide (f.exempt = true))]

theorem collide_c77_9_c78_1 : Collide n_c77_9 n_c78_1 ⟨.umj, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 77 st. 9 only, one under čl. 78 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c77_9_c78_1 : GenuineConflictAt n_c77_9 n_c78_1 ⟨.umj, true⟩ :=
  ⟨collide_c77_9_c78_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.gim, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.umj, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 77 st. 8 and čl. 77 st. 9 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c77_8_c77_9 : ∀ s, ¬ Collide n_c77_8 n_c77_9 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BpkZso77
