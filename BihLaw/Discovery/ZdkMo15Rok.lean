import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZdkMo15Rok

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zdk-mo-15-rok.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zeničko-dobojski law on gatherings čl. 15: the period for the ban, by the period of the notice.

* act: Zakon o mirnom okupljanju, Službene novine Zeničko-dobojskog kantona 18/23; jurisdiction `canton-zenicko-dobojski`, rank `law`;
  version: Službene novine Zeničko-dobojskog kantona 18/23, as read in corpus/.
* situation: A peaceful assembly whose ban is in question, by whether it was notified in the shorter period for specially justified reasons.
* measures: .
* feature `kasna` (yes/no): obavijest u kraćem roku iz opravdanih razloga (čl. 15 st. 4: "ukoliko je obavještenje dostavljeno u roku iz člana 11. stav (3)").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every such decision (čl. 15 st. 3: "48 sati").
* reading: The number is the outcome, not a threshold: the grid asks which period holds in which case. St. 3 gives 48 hours for every ban and st. 4 gives 24 hours after the shorter notice; st. 4 is the narrower rule. Its first clause repeats the 48 hours for the ordinary notice.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZdkMo15Rok

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o mirnom okupljanju (Službene novine Zeničko-dobojskog kantona 18/23). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o mirnom okupljanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 18/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- obavijest u kraćem roku iz opravdanih razloga (čl. 15 st. 4: "ukoliko je obavještenje dostavljeno u roku iz člana 11. stav (3)") -/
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

/-- čl. 15 st. 3, its own conditions: "(3) Rješenje iz stava (1) ovog člana donosi se i dostavlja najkasnije 48 sati prije održavanja mirnog okupljanja." -/
def c15_3 : FRule Features Outcome :=
  ⟨"čl. 15 st. 3", [⟨fun _ => true, .always⟩], Outcome.redovni⟩
def g15_3 : FRule Features Outcome := c15_3
/-- čl. 15 st. 4, its own conditions: "ukoliko je obavještenje dostavljeno u roku iz člana 11. stav (3) ovog zakona, rješenje iz stava (1) ovog člana dostavlja se najkasnije 24 sata prije prijavljenog termina održavanja mirnog okupljanja." -/
def c15_4 : FRule Features Outcome :=
  ⟨"čl. 15 st. 4", [⟨fun f => decide (f.kasna = true), .always⟩], Outcome.kraci⟩
def g15_4 : FRule Features Outcome := c15_4

def rules : List (FRule Features Outcome) :=
  [g15_3, g15_4]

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
    .found [([], "čl. 15 st. 3", "čl. 15 st. 4"),
      ([], "čl. 15 st. 4", "čl. 15 st. 3")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c15_3 : Text.g15_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g15_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c15_4 : Text.g15_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g15_4.cond a1) = .found [[]] by decide)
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

/-- čl. 15 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c15_3 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 15 st. 3") Text.c15_3 []

/-- čl. 15 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c15_4 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 15 st. 4") Text.c15_4 []

theorem collide_c15_3_c15_4 : Collide n_c15_3 n_c15_4 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 15 st. 4 is strictly narrower than čl. 15 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c15_3_c15_4 : Settled n_c15_4 n_c15_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c15_3_c15_4 : ¬ GenuineConflict n_c15_3 n_c15_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c15_3_c15_4)

end BihLaw.Discovery.ZdkMo15Rok
