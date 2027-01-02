import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZjo18Rok

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zjo-18-rok.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Tuzlanski law on gatherings čl. 18: the period for the ban, by the period of the notice.

* act: Zakon o javnom okupljanju, Službene novine Tuzlanskog kantona 1/12, 11/15; jurisdiction `canton-tuzlanski`, rank `law`;
  version: Službene novine Tuzlanskog kantona 1/12, 11/15, as read in corpus/.
* situation: A peaceful assembly whose ban is in question, by whether it was notified in the shorter period for specially justified reasons.
* measures: .
* feature `kasna` (yes/no): obavijest u kraćem roku iz opravdanih razloga (čl. 18 st. 2: "ako se radi o izuzetku iz članka 10. stavak (5)").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every such decision (čl. 18 st. 2: "48 sati").
* reading: The number is the outcome, not a threshold: the grid asks which period holds in which case. The second clause is the narrower case. That the hour can have passed when a late report arrives is a question of impossible duty, searched by hand in MH-2845.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZjo18Rok

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom okupljanju (Službene novine Tuzlanskog kantona 1/12, 11/15). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- obavijest u kraćem roku iz opravdanih razloga (čl. 18 st. 2: "ako se radi o izuzetku iz članka 10. stavak (5)") -/
  kasna : Bool
  deriving DecidableEq, Repr

/-- kasna = false -/
def a0 : Features := ⟨false⟩
/-- kasna = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the period for the ban. -/
inductive Outcome where
  /-- 48 sati -/
  | redovni
  /-- 24 sata -/
  | kraci
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 18 st. 2 clause 1, its own conditions: "(2) Rješenje iz stavka (1) ovog članka mora se donijeti najkasnije 48 sati prije prijavljenog početka održavanja mirnog okupljanja" -/
def c18_2_k1 : FRule Features Outcome :=
  ⟨"čl. 18 st. 2 clause 1", [⟨fun _ => true, .always⟩], Outcome.redovni⟩
def g18_2_k1 : FRule Features Outcome := c18_2_k1
/-- čl. 18 st. 2 clause 2, its own conditions: "24 sata ako se radi o izuzetku iz članka 10. stavak (5)." -/
def c18_2_k2 : FRule Features Outcome :=
  ⟨"čl. 18 st. 2 clause 2", [⟨fun f => decide (f.kasna = true), .always⟩], Outcome.kraci⟩
def g18_2_k2 : FRule Features Outcome := c18_2_k2

def rules : List (FRule Features Outcome) :=
  [g18_2_k1, g18_2_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every such decision. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 18 st. 2 clause 1", "čl. 18 st. 2 clause 2"),
      ([], "čl. 18 st. 2 clause 2", "čl. 18 st. 2 clause 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c18_2_k1 : Text.g18_2_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2_k2 : Text.g18_2_k2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2_k2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A peaceful assembly whose ban is in question, by whether it was notified in the shorter period for specially justified reasons. -/
structure Case where
  /-- obavijest u kraćem roku iz opravdanih razloga -/
  kasna : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Case`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Case where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Case`. -/
def feat (s : Case) : Features := ⟨s.kasna⟩

/-- čl. 18 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c18_2_k1 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 18 st. 2 clause 1") Text.c18_2_k1 []

/-- čl. 18 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c18_2_k2 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 18 st. 2 clause 2") Text.c18_2_k2 []

theorem collide_c18_2_k1_c18_2_k2 : Collide n_c18_2_k1 n_c18_2_k2 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 18 st. 2 clause 2 is strictly narrower than čl. 18 st. 2 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c18_2_k1_c18_2_k2 : Settled n_c18_2_k2 n_c18_2_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c18_2_k1_c18_2_k2 : ¬ GenuineConflict n_c18_2_k1 n_c18_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c18_2_k1_c18_2_k2)

end BihLaw.Discovery.TkZjo18Rok
