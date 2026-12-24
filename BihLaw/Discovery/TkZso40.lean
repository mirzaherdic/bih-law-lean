import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZso40

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zso-40.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o srednjem obrazovanju i odgoju čl. 40 st. 1, 4: the largest share of specific contents in the curriculum, by whether the school is religious.

* act: Закон о средњем образовању и одгоју, Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 10/20 (consolidated text) with the amendments to 18/25 applied (not an official consolidated text as a whole).
* situation: The curriculum of a secondary school, by whether the school is a religious one.
* measures: .
* feature `religious` (yes/no): a religious school (čl. 40 st. 4: "у вјерским школама").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every kind of school: st. 1 speaks of the curriculum for each (čl. 40 st. 1: "за сваку врсту школе").
* reading: The outcome is the limit each paragraph sets for one school. The percentages themselves are shares of the curriculum, not whole counts, and no unit of the grid takes them.
* not modelled (unsupported): čl. 40 st. 4, "у односу на утврђени наставни план и програм": the base of the percentage: st. 1 measures against the common core, st. 4 against the adopted curriculum; two different bases, read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZso40

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о средњем образовању и одгоју (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- a religious school (čl. 40 st. 4: "у вјерским школама") -/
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
  /-- не може бити већи од 30% -/
  | c30
  /-- не већи од 35% -/
  | c35
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 40 st. 1, its own conditions: "специфични садржаји чији обим не може бити већи од 30% у односу на заједничко језгро наставних планова и програма" -/
def c40_1 : FRule Features Outcome :=
  ⟨"čl. 40 st. 1", [⟨fun _ => true, .always⟩], Outcome.c30⟩
def g40_1 : FRule Features Outcome := c40_1
/-- čl. 40 st. 4, its own conditions: "Изузетно, у вјерским школама, специфични садржаји из става (1) овог члана могу бити и већи од 30% у односу на утврђени наставни план и програм, али не већи од 35%" -/
def c40_4 : FRule Features Outcome :=
  ⟨"čl. 40 st. 4", [⟨fun f => decide (f.religious = true), .always⟩], Outcome.c35⟩
def g40_4 : FRule Features Outcome := c40_4

def rules : List (FRule Features Outcome) :=
  [g40_1, g40_4]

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
    .found [([], "čl. 40 st. 1", "čl. 40 st. 4"),
      ([], "čl. 40 st. 4", "čl. 40 st. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c40_1 : Text.g40_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g40_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c40_4 : Text.g40_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g40_4.cond a1) = .found [[]] by decide)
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

/-- čl. 40 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c40_1 : Norm Curriculum Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 40 st. 1") Text.c40_1 []

/-- čl. 40 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c40_4 : Norm Curriculum Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 40 st. 4") Text.c40_4 []

theorem collide_c40_1_c40_4 : Collide n_c40_1 n_c40_4 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 40 st. 4 is strictly narrower than čl. 40 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c40_1_c40_4 : Settled n_c40_4 n_c40_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c40_1_c40_4 : ¬ GenuineConflict n_c40_1 n_c40_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c40_1_c40_4)

end BihLaw.Discovery.TkZso40
