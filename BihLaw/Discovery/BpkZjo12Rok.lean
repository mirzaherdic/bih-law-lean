import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZjo12Rok

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zjo-12-rok.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Bosansko-podrinjski law on gatherings čl. 12: how long before a peaceful assembly it is notified.

* act: Закон о јавном окупљању, Službene novine Bosansko-podrinjskog kantona Goražde 11/15; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: Službene novine Bosansko-podrinjskog kantona Goražde 11/15, as read in corpus/.
* situation: A peaceful assembly that is notified, by whether specially justified reasons kept the organiser from the ordinary period.
* measures: .
* feature `razlozi` (yes/no): naročito opravdani razlozi (čl. 12 st. 3: "из нарочито оправданих разлога").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every assembly that is notified (čl. 12 st. 2: "пет дана").
* reading: The number is the outcome, not a threshold: the grid asks which period holds in which case. The shorter period is written as the exception to the ordinary one. What a specially justified reason is, is an open term in the laws that do not define it.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZjo12Rok

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о јавном окупљању (Službene novine Bosansko-podrinjskog kantona Goražde 11/15). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о јавном окупљању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/15", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- naročito opravdani razlozi (čl. 12 st. 3: "из нарочито оправданих разлога") -/
  razlozi : Bool
  deriving DecidableEq, Repr

/-- razlozi = false -/
def a0 : Features := ⟨false⟩
/-- razlozi = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the last moment of the notice. -/
inductive Outcome where
  /-- пет дана -/
  | redovni
  /-- 72 сата -/
  | kraci
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 12 st. 2, its own conditions: "(2) Пријава из става (1) овог члана подноси се Полицијској управи Горажде (у даљем тексту: Полицијска управа), најкасније пет дана прије почетка одржавања мирног окупљања." -/
def c12_2 : FRule Features Outcome :=
  ⟨"čl. 12 st. 2", [⟨fun _ => true, .always⟩], Outcome.redovni⟩
def g12_2 : FRule Features Outcome := c12_2
/-- čl. 12 st. 3, its own conditions: "(3) Изузетно од става (2) овог члана, а из нарочито оправданих разлога, пријава се може поднијети најкасније 72 сата прије почетка одржавања мирног окупљања, уз образложење непријављивања у року из става (2) овог члана." -/
def c12_3 : FRule Features Outcome :=
  ⟨"čl. 12 st. 3", [⟨fun f => decide (f.razlozi = true), .always⟩], Outcome.kraci⟩
def g12_3 : FRule Features Outcome := c12_3

def rules : List (FRule Features Outcome) :=
  [g12_2, g12_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every assembly that is notified. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 12 st. 2", "čl. 12 st. 3"),
      ([], "čl. 12 st. 3", "čl. 12 st. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c12_2 : Text.g12_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_3 : Text.g12_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A peaceful assembly that is notified, by whether specially justified reasons kept the organiser from the ordinary period. -/
structure Notice where
  /-- naročito opravdani razlozi -/
  razlozi : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Notice`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Notice where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Notice`. -/
def feat (s : Notice) : Features := ⟨s.razlozi⟩

/-- čl. 12 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c12_2 : Norm Notice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 2") Text.c12_2 []

/-- čl. 12 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c12_3 : Norm Notice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 3") Text.c12_3 []

theorem collide_c12_2_c12_3 : Collide n_c12_2 n_c12_3 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 12 st. 3 is strictly narrower than čl. 12 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c12_2_c12_3 : Settled n_c12_3 n_c12_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c12_2_c12_3 : ¬ GenuineConflict n_c12_2 n_c12_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c12_2_c12_3)

end BihLaw.Discovery.BpkZjo12Rok
