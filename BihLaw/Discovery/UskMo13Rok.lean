import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskMo13Rok

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-mo-13-rok.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Unsko-sanski law on gatherings čl. 13: how long before a peaceful assembly it is notified.

* act: Zakon o slobodi mirnog okupljanja, Službeni glasnik Unsko-sanskog kantona 4/24; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: Službeni glasnik Unsko-sanskog kantona 4/24, as read in corpus/.
* situation: A peaceful assembly that is notified, by whether specially justified reasons kept the organiser from the ordinary period.
* measures: .
* feature `razlozi` (yes/no): naročito opravdani razlozi (čl. 13 st. 3: "iz naročito opravdanih razloga").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every assembly that is notified (čl. 13 st. 1: "pet dana").
* reading: The number is the outcome, not a threshold: the grid asks which period holds in which case. The shorter period is written as the exception to the ordinary one. What a specially justified reason is, is an open term in the laws that do not define it.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskMo13Rok

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o slobodi mirnog okupljanja (Službeni glasnik Unsko-sanskog kantona 4/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o slobodi mirnog okupljanja",
    gazette := "Službeni glasnik Unsko-sanskog kantona 4/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- naročito opravdani razlozi (čl. 13 st. 3: "iz naročito opravdanih razloga") -/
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
  /-- pet dana -/
  | redovni
  /-- 48 sati -/
  | kraci
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 13 st. 1, its own conditions: "(1) Organizator mirnog okupljanja dostavlja nadležnom organu obavještenje o održavanju mirnog okupljanja (u daljem tekstu: obavještenje) najkasnije pet dana prije održavanja mirnog okupljanja." -/
def c13_1 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1", [⟨fun _ => true, .always⟩], Outcome.redovni⟩
def g13_1 : FRule Features Outcome := c13_1
/-- čl. 13 st. 3, its own conditions: "(3) Izuzetno od stava (1) ovog člana obavještenje se dostavlja najkasnije 48 sati prije održavanja mirnog okupljanja kada organizator mirnog okupljanja iz naročito opravdanih razloga obavještenje nije mogao dostaviti u roku iz stava (1) ovog člana." -/
def c13_3 : FRule Features Outcome :=
  ⟨"čl. 13 st. 3", [⟨fun f => decide (f.razlozi = true), .always⟩], Outcome.kraci⟩
def g13_3 : FRule Features Outcome := c13_3

def rules : List (FRule Features Outcome) :=
  [g13_1, g13_3]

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
    .found [([], "čl. 13 st. 1", "čl. 13 st. 3"),
      ([], "čl. 13 st. 3", "čl. 13 st. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c13_1 : Text.g13_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_3 : Text.g13_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_3.cond a1) = .found [[]] by decide)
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

/-- čl. 13 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c13_1 : Norm Notice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1") Text.c13_1 []

/-- čl. 13 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c13_3 : Norm Notice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 3") Text.c13_3 []

theorem collide_c13_1_c13_3 : Collide n_c13_1 n_c13_3 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 13 st. 3 is strictly narrower than čl. 13 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c13_1_c13_3 : Settled n_c13_3 n_c13_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c13_1_c13_3 : ¬ GenuineConflict n_c13_1 n_c13_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c13_1_c13_3)

end BihLaw.Discovery.UskMo13Rok
