import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZjo10Rok

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zjo-10-rok.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Tuzlanski law on gatherings čl. 10: how long before a peaceful assembly it is notified.

* act: Zakon o javnom okupljanju, Službene novine Tuzlanskog kantona 1/12, 11/15; jurisdiction `canton-tuzlanski`, rank `law`;
  version: Službene novine Tuzlanskog kantona 1/12, 11/15, as read in corpus/.
* situation: A peaceful assembly that is notified, by whether specially justified reasons kept the organiser from the ordinary period.
* measures: .
* feature `razlozi` (yes/no): naročito opravdani razlozi (čl. 10 st. 5: "iz naročito opravdanih razloga").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every assembly that is notified (čl. 10 st. 4: "sedam dana").
* reading: The number is the outcome, not a threshold: the grid asks which period holds in which case. The shorter period is written as the exception to the ordinary one. What a specially justified reason is, is an open term in the laws that do not define it.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZjo10Rok

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom okupljanju (Službene novine Tuzlanskog kantona 1/12, 11/15). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- naročito opravdani razlozi (čl. 10 st. 5: "iz naročito opravdanih razloga") -/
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
  /-- sedam dana -/
  | redovni
  /-- 48 sati -/
  | kraci
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 10 st. 4, its own conditions: "(4) Prijava iz stavka (1) i stavka (2) ovog članka, podnosi se najkasnije sedam dana prije početka održavanja mirnog okupljanja." -/
def c10_4 : FRule Features Outcome :=
  ⟨"čl. 10 st. 4", [⟨fun _ => true, .always⟩], Outcome.redovni⟩
def g10_4 : FRule Features Outcome := c10_4
/-- čl. 10 st. 5, its own conditions: "(5) Izuzetno od stavka (4) ovog članka, iz naročito opravdanih razloga, prijava se može podnijeti najkasnije 48 sati prije početka održavanja mirnog okupljanja, uz obrazloženje neprijavljivanja u propisanom roku." -/
def c10_5 : FRule Features Outcome :=
  ⟨"čl. 10 st. 5", [⟨fun f => decide (f.razlozi = true), .always⟩], Outcome.kraci⟩
def g10_5 : FRule Features Outcome := c10_5

def rules : List (FRule Features Outcome) :=
  [g10_4, g10_5]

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
    .found [([], "čl. 10 st. 4", "čl. 10 st. 5"),
      ([], "čl. 10 st. 5", "čl. 10 st. 4")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c10_4 : Text.g10_4.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_4.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_5 : Text.g10_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_5.cond a1) = .found [[]] by decide)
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

/-- čl. 10 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c10_4 : Norm Notice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 4") Text.c10_4 []

/-- čl. 10 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c10_5 : Norm Notice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 5") Text.c10_5 []

theorem collide_c10_4_c10_5 : Collide n_c10_4 n_c10_5 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 10 st. 5 is strictly narrower than čl. 10 st. 4 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_4_c10_5 : Settled n_c10_5 n_c10_4 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_4_c10_5 : ¬ GenuineConflict n_c10_4 n_c10_5 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c10_4_c10_5)

end BihLaw.Discovery.TkZjo10Rok
