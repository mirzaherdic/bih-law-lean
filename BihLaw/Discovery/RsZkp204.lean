import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZkp204

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zkp-204.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS ZKP čl. 204 st. 1 and 2: the longest time before the police bring an arrested person to the prosecutor, by the kind of offence.

* act: Закон о кривичном поступку Републике Српске, Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21; jurisdiction `rs`, rank `law`;
  version: 53/12 with the amendments to 15/21 applied (not an official consolidated text).
* situation: A person deprived of liberty by the police, by the kind of offence of which the person is suspected.
* measures: .
* feature `terror` (yes/no): an offence of terrorism (čl. 204 st. 2: "кривичним дјелима тероризма").
* feature `life` (yes/no): an offence that may carry imprisonment for life (čl. 204 st. 2: "кривичним дјелима за која се може изрећи казна доживотног затвора").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every person deprived of liberty by the police (čl. 204 st. 1: "полицијски орган дужан је да такво лице без одгађања, а најкасније у року од 24 часа").
* exception read: čl. 204 st. 1 does not apply where terror = true (čl. 204 st. 2: "Изузетно од става 1. овог члана"): st. 2 names itself the exception to st. 1 for offences of terrorism
* exception read: čl. 204 st. 1 does not apply where life = true (čl. 204 st. 2: "Изузетно од става 1. овог члана"): st. 2 names itself the exception to st. 1 for offences that may carry imprisonment for life
* reading: Each limit is a latest time ('najkasnije'), so different limits can be met together by keeping the shorter one. A raw collision is therefore reread against that reading before it is called a conflict.
* not modelled (unsupported): čl. 204 st. 5, "у року од 24 часа": the prosecutor's own time limit after the person is brought in, a later step for another addressee.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZkp204

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о кривичном поступку Републике Српске (Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- an offence of terrorism (čl. 204 st. 2: "кривичним дјелима тероризма") -/
  terror : Bool
  /-- an offence that may carry imprisonment for life (čl. 204 st. 2: "кривичним дјелима за која се може изрећи казна доживотног затвора") -/
  life : Bool
  deriving DecidableEq, Repr

/-- terror = false, life = false -/
def a0 : Features := ⟨false, false⟩
/-- terror = false, life = true -/
def a1 : Features := ⟨false, true⟩
/-- terror = true, life = false -/
def a2 : Features := ⟨true, false⟩
/-- terror = true, life = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the latest time for bringing the person to the prosecutor. -/
inductive Outcome where
  /-- у року од 24 часа -/
  | h24
  /-- у року од 48 часова -/
  | h48
  /-- у року од 72 часа -/
  | h72
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 204 st. 1, its own conditions: "полицијски орган дужан је да такво лице без одгађања, а најкасније у року од 24 часа" -/
def c204_1 : FRule Features Outcome :=
  ⟨"čl. 204 st. 1", [⟨fun _ => true, .always⟩], Outcome.h24⟩
/-- čl. 204 st. 1 as the grid takes it, minus its exceptions (čl. 204 st. 2: "Изузетно од става 1. овог члана"; čl. 204 st. 2: "Изузетно од става 1. овог члана"). -/
def g204_1 : FRule Features Outcome := c204_1.minus [(fun f => decide (f.terror = true)), (fun f => decide (f.life = true))]
/-- čl. 204 st. 2 clause 1, its own conditions: "Изузетно од става 1. овог члана, када је ријеч о кривичним дјелима за која се може изрећи казна доживотног затвора, лице се мора спровести тужиоцу најкасније у року од 48 часова" -/
def c204_2_k1 : FRule Features Outcome :=
  ⟨"čl. 204 st. 2 clause 1", [⟨fun f => decide (f.life = true), .always⟩], Outcome.h48⟩
def g204_2_k1 : FRule Features Outcome := c204_2_k1
/-- čl. 204 st. 2 clause 2, its own conditions: "када је ријеч о кривичним дјелима тероризма, у року од 72 часа." -/
def c204_2_k2 : FRule Features Outcome :=
  ⟨"čl. 204 st. 2 clause 2", [⟨fun f => decide (f.terror = true), .always⟩], Outcome.h72⟩
def g204_2_k2 : FRule Features Outcome := c204_2_k2

def rules : List (FRule Features Outcome) :=
  [g204_1, g204_2_k1, g204_2_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every person deprived of liberty by the police. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 204 st. 1, its own conditions: "полицијски орган дужан је да такво лице без одгађања, а најкасније у року од 24 часа" -/
def c204_1 : FRule Features Outcome :=
  ⟨"čl. 204 st. 1", [⟨fun _ => true, .always⟩], Outcome.h24⟩
def g204_1 : FRule Features Outcome := c204_1
/-- čl. 204 st. 2 clause 1, its own conditions: "Изузетно од става 1. овог члана, када је ријеч о кривичним дјелима за која се може изрећи казна доживотног затвора, лице се мора спровести тужиоцу најкасније у року од 48 часова" -/
def c204_2_k1 : FRule Features Outcome :=
  ⟨"čl. 204 st. 2 clause 1", [⟨fun f => decide (f.life = true), .always⟩], Outcome.h48⟩
def g204_2_k1 : FRule Features Outcome := c204_2_k1
/-- čl. 204 st. 2 clause 2, its own conditions: "када је ријеч о кривичним дјелима тероризма, у року од 72 часа." -/
def c204_2_k2 : FRule Features Outcome :=
  ⟨"čl. 204 st. 2 clause 2", [⟨fun f => decide (f.terror = true), .always⟩], Outcome.h72⟩
def g204_2_k2 : FRule Features Outcome := c204_2_k2

def rules : List (FRule Features Outcome) :=
  [g204_1, g204_2_k1, g204_2_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every person deprived of liberty by the police. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 204 st. 2 clause 1", "čl. 204 st. 2 clause 2"),
      ([], "čl. 204 st. 2 clause 2", "čl. 204 st. 2 clause 1")] := by decide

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

theorem text_reach_c204_1 : Text.g204_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g204_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c204_2_k1 : Text.g204_2_k1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g204_2_k1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c204_2_k2 : Text.g204_2_k2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g204_2_k2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 204 st. 1", "čl. 204 st. 2 clause 1"),
      ([], "čl. 204 st. 2 clause 1", "čl. 204 st. 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 204 st. 1", "čl. 204 st. 2 clause 2"),
      ([], "čl. 204 st. 2 clause 2", "čl. 204 st. 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 204 st. 1", "čl. 204 st. 2 clause 1"),
      ([], "čl. 204 st. 1", "čl. 204 st. 2 clause 2"),
      ([], "čl. 204 st. 2 clause 1", "čl. 204 st. 1"),
      ([], "čl. 204 st. 2 clause 1", "čl. 204 st. 2 clause 2"),
      ([], "čl. 204 st. 2 clause 2", "čl. 204 st. 1"),
      ([], "čl. 204 st. 2 clause 2", "čl. 204 st. 2 clause 1")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c204_1 : Noexc.g204_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g204_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c204_2_k1 : Noexc.g204_2_k1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g204_2_k1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c204_2_k2 : Noexc.g204_2_k2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g204_2_k2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A person deprived of liberty by the police, by the kind of offence of which the person is suspected. -/
structure Arrest204 where
  /-- an offence of terrorism -/
  terror : Bool
  /-- an offence that may carry imprisonment for life -/
  life : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Arrest204`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Arrest204 where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Arrest204`. -/
def feat (s : Arrest204) : Features := ⟨s.terror, s.life⟩

/-- čl. 204 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c204_2_k1 : Norm Arrest204 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 204 st. 2 clause 1") Text.c204_2_k1 []

/-- čl. 204 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c204_2_k2 : Norm Arrest204 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 204 st. 2 clause 2") Text.c204_2_k2 []

/-- čl. 204 st. 1, a duty with its exceptions čl. 204 st. 2, čl. 204 st. 2. -/
abbrev n_c204_1 : Norm Arrest204 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 204 st. 1") Text.c204_1 [(src "čl. 204 st. 2", fun f => decide (f.terror = true)), (src "čl. 204 st. 2", fun f => decide (f.life = true))]

theorem collide_c204_2_k1_c204_2_k2 : Collide n_c204_2_k1 n_c204_2_k2 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 204 st. 2 clause 1 only, one under čl. 204 st. 2 clause 2 only): no
priority rule settles the collision. -/
theorem genuine_c204_2_k1_c204_2_k2 : GenuineConflictAt n_c204_2_k1 n_c204_2_k2 ⟨true, true⟩ :=
  ⟨collide_c204_2_k1_c204_2_k2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 204 st. 1 and čl. 204 st. 2 clause 1 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c204_1_c204_2_k1 : ∀ s, ¬ Collide n_c204_1 n_c204_2_k1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 204 st. 1 and čl. 204 st. 2 clause 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c204_1_c204_2_k2 : ∀ s, ¬ Collide n_c204_1 n_c204_2_k2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.RsZkp204
