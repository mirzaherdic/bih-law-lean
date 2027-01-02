import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpMo17Rok

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-mo-17-rok.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Posavski law on gatherings čl. 17: the period for the decision on the appeal, by the period of the notice.

* act: Zakon o mirnom okupljanju, Narodne novine Županije Posavske 13/24; jurisdiction `canton-posavski`, rank `law`;
  version: Narodne novine Županije Posavske 13/24, as read in corpus/.
* situation: A peaceful assembly whose decision on the appeal is in question, by whether it was notified in the shorter period for specially justified reasons.
* measures: .
* feature `kasna` (yes/no): obavijest u kraćem roku iz opravdanih razloga (čl. 17 st. 5: "ukoliko je mirno okupljanje prijavljeno sukladno članku 12. stavak (3)").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every such decision (čl. 17 st. 4: "24 sata").
* reading: The number is the outcome, not a threshold: the grid asks which period holds in which case. Each paragraph names its own kind of notice. A notice given in neither period is a case of its own: the law does not name it, and it is not one of the two values.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpMo17Rok

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o mirnom okupljanju (Narodne novine Županije Posavske 13/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o mirnom okupljanju",
    gazette := "Narodne novine Županije Posavske 13/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- obavijest u kraćem roku iz opravdanih razloga (čl. 17 st. 5: "ukoliko je mirno okupljanje prijavljeno sukladno članku 12. stavak (3)") -/
  kasna : Bool
  deriving DecidableEq, Repr

/-- kasna = false -/
def a0 : Features := ⟨false⟩
/-- kasna = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the period for the decision on the appeal. -/
inductive Outcome where
  /-- 24 sata -/
  | redovni
  /-- 12 sati -/
  | kraci
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 17 st. 4, its own conditions: "(4) Rješenje po žalbi donosi se i dostavlja organizatoru mirnog okupljanja najkasnije u roku od 24 sata od prijama žalbe, ukoliko je mirno okupljanje prijavljeno sukladno članku 12. stavak (1)." -/
def c17_4 : FRule Features Outcome :=
  ⟨"čl. 17 st. 4", [⟨fun f => decide (f.kasna = false), .always⟩], Outcome.redovni⟩
def g17_4 : FRule Features Outcome := c17_4
/-- čl. 17 st. 5, its own conditions: "(5) Rješenje po žalbi donosi se po načelu žurnosti i dostavlja organizatoru mirnog okupljanja u roku od 12 sati od prijama žalbe, ukoliko je mirno okupljanje prijavljeno sukladno članku 12. stavak (3)." -/
def c17_5 : FRule Features Outcome :=
  ⟨"čl. 17 st. 5", [⟨fun f => decide (f.kasna = true), .always⟩], Outcome.kraci⟩
def g17_5 : FRule Features Outcome := c17_5

def rules : List (FRule Features Outcome) :=
  [g17_4, g17_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every such decision. -/
def domain : Condition := .always

end Text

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

theorem text_reach_c17_4 : Text.g17_4.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_4.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_5 : Text.g17_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_5.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZpMo17Rok
