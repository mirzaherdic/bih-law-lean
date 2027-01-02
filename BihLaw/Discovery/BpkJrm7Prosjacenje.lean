import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkJrm7Prosjacenje

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-jrm-7-prosjacenje.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK public order law čl. 7 st. 4 tač. c and čl. 7 st. 5 tač. b: inducing someone to beg, by the person induced.

* act: Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде, Službene novine Bosansko-podrinjskog kantona Goražde 11/14; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: Službene novine Bosansko-podrinjskog kantona Goražde 11/14, as read in corpus/.
* situation: Someone induces another to beg, by whether the person induced is a minor or mentally ill or impaired.
* measures: .
* feature `weak` (yes/no): maloljetna ili duševno bolesna osoba (čl. 7 st. 5 tač. b: "малољетно лице или душевно болесно лице или лице заосталог душевног развоја").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: everyone who induces another to beg (čl. 7 st. 4 tač. c: "ко другог наводи на просјачење").
* reading: The outcome is the fine range as printed. Two different ranges may overlap: a raw collision means that some fine is allowed by one and forbidden by the other, not that no fine meets both.
* reading: Organising begging, the other act of the second item, is left out: the situations are those of one person inducing another.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkJrm7Prosjacenje

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде (Službene novine Bosansko-podrinjskog kantona Goražde 11/14). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/14", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- maloljetna ili duševno bolesna osoba (čl. 7 st. 5 tač. b: "малољетно лице или душевно болесно лице или лице заосталог душевног развоја") -/
  weak : Bool
  deriving DecidableEq, Repr

/-- weak = false -/
def a0 : Features := ⟨false⟩
/-- weak = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the fine range. -/
inductive Outcome where
  /-- од 250,00 до 1.000,00 КМ -/
  | f250
  /-- од 300,00 до 1.500,00 КМ -/
  | f300
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 7 st. 4 tač. c, its own conditions: "ко другог наводи на просјачење" -/
def c7_4_c : FRule Features Outcome :=
  ⟨"čl. 7 st. 4 tač. c", [⟨fun _ => true, .always⟩], Outcome.f250⟩
def g7_4_c : FRule Features Outcome := c7_4_c
/-- čl. 7 st. 5 tač. b, its own conditions: "ко наводи на просјачење малољетно лице или душевно болесно лице или лице заосталог душевног развоја" -/
def c7_5_b : FRule Features Outcome :=
  ⟨"čl. 7 st. 5 tač. b", [⟨fun f => decide (f.weak = true), .always⟩], Outcome.f300⟩
def g7_5_b : FRule Features Outcome := c7_5_b

def rules : List (FRule Features Outcome) :=
  [g7_4_c, g7_5_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: everyone who induces another to beg. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 7 st. 4 tač. c", "čl. 7 st. 5 tač. b"),
      ([], "čl. 7 st. 5 tač. b", "čl. 7 st. 4 tač. c")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c7_4_c : Text.g7_4_c.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7_4_c.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c7_5_b : Text.g7_5_b.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7_5_b.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- Someone induces another to beg, by whether the person induced is a minor or mentally ill or impaired. -/
structure Inducing where
  /-- maloljetna ili duševno bolesna osoba -/
  weak : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Inducing`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Inducing where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Inducing`. -/
def feat (s : Inducing) : Features := ⟨s.weak⟩

/-- čl. 7 st. 4 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c7_4_c : Norm Inducing Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 7 st. 4 tač. c") Text.c7_4_c []

/-- čl. 7 st. 5 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c7_5_b : Norm Inducing Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 7 st. 5 tač. b") Text.c7_5_b []

theorem collide_c7_4_c_c7_5_b : Collide n_c7_4_c n_c7_5_b ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 7 st. 5 tač. b is strictly narrower than čl. 7 st. 4 tač. c for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c7_4_c_c7_5_b : Settled n_c7_5_b n_c7_4_c :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c7_4_c_c7_5_b : ¬ GenuineConflict n_c7_4_c n_c7_5_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c7_4_c_c7_5_b)

end BihLaw.Discovery.BpkJrm7Prosjacenje
