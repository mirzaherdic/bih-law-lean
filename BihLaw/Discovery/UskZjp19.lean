import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskZjp19

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-zjp-19.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Unsko-sanski law čl. 19 and 19: whether another form of gathering is reported.

* act: Zakon o javnim priredbama Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 4/24; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: Službeni glasnik Unsko-sanskog kantona 4/24, as read in corpus/.
* situation: Another form of gathering (for an interest, without income), by whether its character or the number of participants calls for security measures.
* measures: .
* feature `mjere` (yes/no): potrebne su mjere osiguranja (čl. 19 st. 2: "zahtjeva poduzimanje mjera sigurnosti iz nadležnosti policije").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every other form of gathering (čl. 19 st. 1: "se ne prijavljuje").
* exception read: čl. 19 st. 1 does not apply where mjere = true (čl. 19 st. 2: "Izuzetno od odredbe"): The paragraph names the rule it is an exception to.
* reading: Whether a gathering is a peaceful assembly or another form is decided before this schedule: 'drugi' leaves out the kinds named before (the reading by which BIH-3323 was rejected).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskZjp19

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnim priredbama Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 4/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o javnim priredbama Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 4/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- potrebne su mjere osiguranja (čl. 19 st. 2: "zahtjeva poduzimanje mjera sigurnosti iz nadležnosti policije") -/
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
  /-- se ne prijavljuje -/
  | ne
  /-- dužan prijaviti -/
  | da
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 19 st. 1, its own conditions: "(1) Drugi oblik okupljanja se ne prijavljuje." -/
def c19_1 : FRule Features Outcome :=
  ⟨"čl. 19 st. 1", [⟨fun _ => true, .always⟩], Outcome.ne⟩
/-- čl. 19 st. 1 as the grid takes it, minus its exceptions (čl. 19 st. 2: "Izuzetno od odredbe"). -/
def g19_1 : FRule Features Outcome := c19_1.minus [(fun f => decide (f.mjere = true))]
/-- čl. 19 st. 2, its own conditions: "(2) Izuzetno od odredbe stava (1) ovog člana, organizator je dužan prijaviti i drugi oblik okupljanja ako karakter ili očekivani broj učesnika drugog oblika okupljanja zahtjeva poduzimanje mjera sigurnosti iz nadležnosti policije." -/
def c19_2 : FRule Features Outcome :=
  ⟨"čl. 19 st. 2", [⟨fun f => decide (f.mjere = true), .always⟩], Outcome.da⟩
def g19_2 : FRule Features Outcome := c19_2

def rules : List (FRule Features Outcome) :=
  [g19_1, g19_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every other form of gathering. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 19 st. 1, its own conditions: "(1) Drugi oblik okupljanja se ne prijavljuje." -/
def c19_1 : FRule Features Outcome :=
  ⟨"čl. 19 st. 1", [⟨fun _ => true, .always⟩], Outcome.ne⟩
def g19_1 : FRule Features Outcome := c19_1
/-- čl. 19 st. 2, its own conditions: "(2) Izuzetno od odredbe stava (1) ovog člana, organizator je dužan prijaviti i drugi oblik okupljanja ako karakter ili očekivani broj učesnika drugog oblika okupljanja zahtjeva poduzimanje mjera sigurnosti iz nadležnosti policije." -/
def c19_2 : FRule Features Outcome :=
  ⟨"čl. 19 st. 2", [⟨fun f => decide (f.mjere = true), .always⟩], Outcome.da⟩
def g19_2 : FRule Features Outcome := c19_2

def rules : List (FRule Features Outcome) :=
  [g19_1, g19_2]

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

theorem text_reach_c19_1 : Text.g19_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_2 : Text.g19_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 19 st. 1", "čl. 19 st. 2"),
      ([], "čl. 19 st. 2", "čl. 19 st. 1")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c19_1 : Noexc.g19_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g19_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c19_2 : Noexc.g19_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g19_2.cond a1) = .found [[]] by decide)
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

/-- čl. 19 st. 1, a duty with its exceptions čl. 19 st. 2. -/
abbrev n_c19_1 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 1") Text.c19_1 [(src "čl. 19 st. 2", fun f => decide (f.mjere = true))]

/-- čl. 19 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c19_2 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 2") Text.c19_2 []

/-- Without the exceptions čl. 19 st. 1 and čl. 19 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c19_1_c19_2 : ∀ s, ¬ Collide n_c19_1 n_c19_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.UskZjp19
