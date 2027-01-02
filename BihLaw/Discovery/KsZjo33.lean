import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsZjo33

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-zjo-33.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Sarajevo law čl. 32 and 33: whether another form of gathering is reported.

* act: Zakon o javnom okupljanju, Službene novine Kantona Sarajevo 32/09, 11/11; jurisdiction `canton-sarajevo`, rank `law`;
  version: Službene novine Kantona Sarajevo 32/09, 11/11, as read in corpus/.
* situation: Another form of gathering (for an interest, without income), by whether its character or the number of participants calls for security measures.
* measures: .
* feature `mjere` (yes/no): potrebne su mjere osiguranja (čl. 33 st. 1: "nalaže preduzimanje osiguranja").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every other form of gathering (čl. 32 st. 2: "ne prijavljuju se").
* exception read: čl. 32 st. 2 does not apply where mjere = true (čl. 33 st. 1: "Izuzetno od odredbi"): The paragraph names the rule it is an exception to.
* reading: Whether a gathering is a peaceful assembly or another form is decided before this schedule: 'drugi' leaves out the kinds named before (the reading by which BIH-3323 was rejected).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsZjo33

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom okupljanju (Službene novine Kantona Sarajevo 32/09, 11/11). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Kantona Sarajevo 32/09, 11/11", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- potrebne su mjere osiguranja (čl. 33 st. 1: "nalaže preduzimanje osiguranja") -/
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
  /-- ne prijavljuju se -/
  | ne
  /-- dužan da prijavi -/
  | da
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 32 st. 2, its own conditions: "(2) Drugi oblici okupljanja iz stava (1) ovog člana ne prijavljuju se." -/
def c32_2 : FRule Features Outcome :=
  ⟨"čl. 32 st. 2", [⟨fun _ => true, .always⟩], Outcome.ne⟩
/-- čl. 32 st. 2 as the grid takes it, minus its exceptions (čl. 33 st. 1: "Izuzetno od odredbi"). -/
def g32_2 : FRule Features Outcome := c32_2.minus [(fun f => decide (f.mjere = true))]
/-- čl. 33 st. 1, its own conditions: "(1) Izuzetno od odredbi člana 32. stav (2) ovog Zakona, organizator je dužan da prijavi i druge oblike okupljanja, ako karakter ili očekivani broj učesnika drugog oblika okupljanja nalaže preduzimanje osiguranja." -/
def c33_1 : FRule Features Outcome :=
  ⟨"čl. 33 st. 1", [⟨fun f => decide (f.mjere = true), .always⟩], Outcome.da⟩
def g33_1 : FRule Features Outcome := c33_1

def rules : List (FRule Features Outcome) :=
  [g32_2, g33_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every other form of gathering. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 32 st. 2, its own conditions: "(2) Drugi oblici okupljanja iz stava (1) ovog člana ne prijavljuju se." -/
def c32_2 : FRule Features Outcome :=
  ⟨"čl. 32 st. 2", [⟨fun _ => true, .always⟩], Outcome.ne⟩
def g32_2 : FRule Features Outcome := c32_2
/-- čl. 33 st. 1, its own conditions: "(1) Izuzetno od odredbi člana 32. stav (2) ovog Zakona, organizator je dužan da prijavi i druge oblike okupljanja, ako karakter ili očekivani broj učesnika drugog oblika okupljanja nalaže preduzimanje osiguranja." -/
def c33_1 : FRule Features Outcome :=
  ⟨"čl. 33 st. 1", [⟨fun f => decide (f.mjere = true), .always⟩], Outcome.da⟩
def g33_1 : FRule Features Outcome := c33_1

def rules : List (FRule Features Outcome) :=
  [g32_2, g33_1]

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

theorem text_reach_c32_2 : Text.g32_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c33_1 : Text.g33_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 32 st. 2", "čl. 33 st. 1"),
      ([], "čl. 33 st. 1", "čl. 32 st. 2")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c32_2 : Noexc.g32_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g32_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c33_1 : Noexc.g33_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g33_1.cond a1) = .found [[]] by decide)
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

/-- čl. 32 st. 2, a duty with its exceptions čl. 33 st. 1. -/
abbrev n_c32_2 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 32 st. 2") Text.c32_2 [(src "čl. 33 st. 1", fun f => decide (f.mjere = true))]

/-- čl. 33 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c33_1 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 33 st. 1") Text.c33_1 []

/-- Without the exceptions čl. 32 st. 2 and čl. 33 st. 1 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c32_2_c33_1 : ∀ s, ¬ Collide n_c32_2 n_c33_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.KsZjo33
