import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZso41

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zso-41.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o srednjem obrazovanju i odgoju čl. 41 st. 1, 4: the largest share of specific contents in the curriculum, by whether the school is religious.

* act: Закон о средњем образовању и одгоју, Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 10/11 (Serbian edition, Cyrillic) with 5/16, 9/20, 4/24 and 6/25 applied.
* situation: The curriculum of a secondary school, by whether the school is a religious one.
* measures: .
* feature `religious` (yes/no): a religious school (čl. 41 st. 4: "у вјерским школама").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every kind of school: st. 1 speaks of the curriculum for each (čl. 41 st. 1: "за сваку врсту школе").
* reading: The outcome is the limit each paragraph sets for one school. The percentages themselves are shares of the curriculum, not whole counts, and no unit of the grid takes them.
* not modelled (unsupported): čl. 41 st. 4, "већи од 25% у односу на утврђени наставни план и програм": the band above 25 % and up to 35 % against the 20 % of st. 1: a dense share of a measure that is not an amount in KM; read by hand, a share above 20 % and up to 25 % is outside the exception's words and falls under st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZso41

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о средњем образовању и одгоју (Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- a religious school (čl. 41 st. 4: "у вјерским школама") -/
  religious : Bool
  deriving DecidableEq, Repr

/-- religious = false -/
def a0 : Features := ⟨false⟩
/-- religious = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the upper limit of the specific contents. -/
inductive Outcome where
  /-- не може бити већи од 20% -/
  | c20
  /-- не већи од 35% -/
  | c35
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 41 st. 1, its own conditions: "специфични садржаји чији обим не може бити већи од 20% у односу на утврђени наставни план и програм" -/
def c41_1 : FRule Features Outcome :=
  ⟨"čl. 41 st. 1", [⟨fun _ => true, .always⟩], Outcome.c20⟩
def g41_1 : FRule Features Outcome := c41_1
/-- čl. 41 st. 4, its own conditions: "Изузетно, у вјерским школама, специфични садржаји из става (1) овог члана могу бити и већи од 25% у односу на утврђени наставни план и програм, али не већи од 35%." -/
def c41_4 : FRule Features Outcome :=
  ⟨"čl. 41 st. 4", [⟨fun f => decide (f.religious = true), .always⟩], Outcome.c35⟩
def g41_4 : FRule Features Outcome := c41_4

def rules : List (FRule Features Outcome) :=
  [g41_1, g41_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every kind of school: st. 1 speaks of the curriculum for each. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 41 st. 1", "čl. 41 st. 4"),
      ([], "čl. 41 st. 4", "čl. 41 st. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c41_1 : Text.g41_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_4 : Text.g41_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The curriculum of a secondary school, by whether the school is a religious one. -/
structure Curriculum where
  /-- a religious school -/
  religious : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Curriculum`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Curriculum where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Curriculum`. -/
def feat (s : Curriculum) : Features := ⟨s.religious⟩

/-- čl. 41 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c41_1 : Norm Curriculum Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 41 st. 1") Text.c41_1 []

/-- čl. 41 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c41_4 : Norm Curriculum Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 41 st. 4") Text.c41_4 []

theorem collide_c41_1_c41_4 : Collide n_c41_1 n_c41_4 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 41 st. 4 is strictly narrower than čl. 41 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c41_1_c41_4 : Settled n_c41_4 n_c41_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c41_1_c41_4 : ¬ GenuineConflict n_c41_1 n_c41_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c41_1_c41_4)

end BihLaw.Discovery.BpkZso41
