import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpJrm8Prosjacenje

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-jrm-8-prosjacenje.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽP public order law čl. 8 st. 4 tač. b and čl. 8 st. 5 tač. b: inducing someone to beg, by the person induced.

* act: Zakon o prekršajima protiv javnog reda i mira, Narodne novine Županije Posavske 2/16, 18/21; jurisdiction `canton-posavski`, rank `law`;
  version: Narodne novine Županije Posavske 2/16, 18/21, as read in corpus/.
* situation: Someone induces another to beg, by whether the person induced is a minor or mentally ill or impaired.
* measures: .
* feature `weak` (yes/no): maloljetna ili duševno bolesna osoba (čl. 8 st. 5 tač. b: "dijete, maloljetnu osobu ili duševno bolesnu osobu ili osobu zaostalog duševnog razvoja").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: everyone who induces another to beg (čl. 8 st. 4 tač. b: "tko drugog navodi na prosjačenje").
* reading: The outcome is the fine range as printed. Two different ranges may overlap: a raw collision means that some fine is allowed by one and forbidden by the other, not that no fine meets both.
* reading: Organising begging, the other act of the second item, is left out: the situations are those of one person inducing another.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpJrm8Prosjacenje

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima protiv javnog reda i mira (Narodne novine Županije Posavske 2/16, 18/21). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira",
    gazette := "Narodne novine Županije Posavske 2/16, 18/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- maloljetna ili duševno bolesna osoba (čl. 8 st. 5 tač. b: "dijete, maloljetnu osobu ili duševno bolesnu osobu ili osobu zaostalog duševnog razvoja") -/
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
  /-- od 250,00 do 750,00 KM -/
  | f250
  /-- od 300,00 do 900,00 -/
  | f300
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 8 st. 4 tač. b, its own conditions: "tko drugog navodi na prosjačenje" -/
def c8_4_b : FRule Features Outcome :=
  ⟨"čl. 8 st. 4 tač. b", [⟨fun _ => true, .always⟩], Outcome.f250⟩
def g8_4_b : FRule Features Outcome := c8_4_b
/-- čl. 8 st. 5 tač. b, its own conditions: "tko organizira prosjačenje ili tko navodi na prosjačenje dijete, maloljetnu osobu ili duševno bolesnu osobu ili osobu zaostalog duševnog razvoja" -/
def c8_5_b : FRule Features Outcome :=
  ⟨"čl. 8 st. 5 tač. b", [⟨fun f => decide (f.weak = true), .always⟩], Outcome.f300⟩
def g8_5_b : FRule Features Outcome := c8_5_b

def rules : List (FRule Features Outcome) :=
  [g8_4_b, g8_5_b]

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
    .found [([], "čl. 8 st. 4 tač. b", "čl. 8 st. 5 tač. b"),
      ([], "čl. 8 st. 5 tač. b", "čl. 8 st. 4 tač. b")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c8_4_b : Text.g8_4_b.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_4_b.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_5_b : Text.g8_5_b.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_5_b.cond a1) = .found [[]] by decide)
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

/-- čl. 8 st. 4 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c8_4_b : Norm Inducing Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 4 tač. b") Text.c8_4_b []

/-- čl. 8 st. 5 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c8_5_b : Norm Inducing Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 5 tač. b") Text.c8_5_b []

theorem collide_c8_4_b_c8_5_b : Collide n_c8_4_b n_c8_5_b ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 8 st. 5 tač. b is strictly narrower than čl. 8 st. 4 tač. b for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c8_4_b_c8_5_b : Settled n_c8_5_b n_c8_4_b :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c8_4_b_c8_5_b : ¬ GenuineConflict n_c8_4_b n_c8_5_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c8_4_b_c8_5_b)

end BihLaw.Discovery.ZpJrm8Prosjacenje
