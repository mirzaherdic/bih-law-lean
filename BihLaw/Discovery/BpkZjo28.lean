import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZjo28

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zjo-28.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Bosansko-podrinjski law čl. 27 and 28: whether another form of gathering is reported.

* act: Закон о јавном окупљању, Službene novine Bosansko-podrinjskog kantona Goražde 11/15; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: Službene novine Bosansko-podrinjskog kantona Goražde 11/15, as read in corpus/.
* situation: Another form of gathering (for an interest, without income), by whether its character or the number of participants calls for security measures.
* measures: .
* feature `mjere` (yes/no): potrebne su mjere osiguranja (čl. 28 st. 1: "налаже предузимање посебних мјера осигурања").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every other form of gathering (čl. 27 st. 2: "се не пријављују").
* exception read: čl. 27 st. 2 does not apply where mjere = true (čl. 28 st. 1: "Изузетно од одредби"): The paragraph names the rule it is an exception to.
* reading: Whether a gathering is a peaceful assembly or another form is decided before this schedule: 'drugi' leaves out the kinds named before (the reading by which BIH-3323 was rejected).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZjo28

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о јавном окупљању (Službene novine Bosansko-podrinjskog kantona Goražde 11/15). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о јавном окупљању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/15", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- potrebne su mjere osiguranja (čl. 28 st. 1: "налаже предузимање посебних мјера осигурања") -/
  mjere : Bool
  deriving DecidableEq, Repr

/-- mjere = false -/
def a0 : Features := ⟨false⟩
/-- mjere = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether it is reported. -/
inductive Outcome where
  /-- се не пријављују -/
  | ne
  /-- дужан да пријави -/
  | da
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 27 st. 2, its own conditions: "(2) Други облици окупљања из става (1) овог члана се не пријављују." -/
def c27_2 : FRule Features Outcome :=
  ⟨"čl. 27 st. 2", [⟨fun _ => true, .always⟩], Outcome.ne⟩
/-- čl. 27 st. 2 as the grid takes it, minus its exceptions (čl. 28 st. 1: "Изузетно од одредби"). -/
def g27_2 : FRule Features Outcome := c27_2.minus [(fun f => decide (f.mjere = true))]
/-- čl. 28 st. 1, its own conditions: "(1) Изузетно од одредби члана 27. став (2) овог Закона, организатор је дужан да пријави и друге облике окупљања, ако природа окупљања или очекивани број учесника другог облика окупљања налаже предузимање посебних мјера осигурања." -/
def c28_1 : FRule Features Outcome :=
  ⟨"čl. 28 st. 1", [⟨fun f => decide (f.mjere = true), .always⟩], Outcome.da⟩
def g28_1 : FRule Features Outcome := c28_1

def rules : List (FRule Features Outcome) :=
  [g27_2, g28_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every other form of gathering. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 27 st. 2, its own conditions: "(2) Други облици окупљања из става (1) овог члана се не пријављују." -/
def c27_2 : FRule Features Outcome :=
  ⟨"čl. 27 st. 2", [⟨fun _ => true, .always⟩], Outcome.ne⟩
def g27_2 : FRule Features Outcome := c27_2
/-- čl. 28 st. 1, its own conditions: "(1) Изузетно од одредби члана 27. став (2) овог Закона, организатор је дужан да пријави и друге облике окупљања, ако природа окупљања или очекивани број учесника другог облика окупљања налаже предузимање посебних мјера осигурања." -/
def c28_1 : FRule Features Outcome :=
  ⟨"čl. 28 st. 1", [⟨fun f => decide (f.mjere = true), .always⟩], Outcome.da⟩
def g28_1 : FRule Features Outcome := c28_1

def rules : List (FRule Features Outcome) :=
  [g27_2, g28_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every other form of gathering. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c27_2 : Text.g27_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c28_1 : Text.g28_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 27 st. 2", "čl. 28 st. 1"),
      ([], "čl. 28 st. 1", "čl. 27 st. 2")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c27_2 : Noexc.g27_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g27_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c28_1 : Noexc.g28_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g28_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- Another form of gathering (for an interest, without income), by whether its character or the number of participants calls for security measures. -/
structure Gathering where
  /-- potrebne su mjere osiguranja -/
  mjere : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Gathering`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Gathering where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Gathering`. -/
def feat (s : Gathering) : Features := ⟨s.mjere⟩

/-- čl. 27 st. 2, a duty with its exceptions čl. 28 st. 1. -/
abbrev n_c27_2 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 2") Text.c27_2 [(src "čl. 28 st. 1", fun f => decide (f.mjere = true))]

/-- čl. 28 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c28_1 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 28 st. 1") Text.c28_1 []

/-- Without the exceptions čl. 27 st. 2 and čl. 28 st. 1 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c27_2_c28_1 : ∀ s, ¬ Collide n_c27_2 n_c28_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BpkZjo28
