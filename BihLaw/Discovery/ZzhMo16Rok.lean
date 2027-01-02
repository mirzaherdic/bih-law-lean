import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhMo16Rok

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-mo-16-rok.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zapadnohercegovački law on gatherings čl. 16: the period for the service of the ban, by the period of the notice.

* act: Zakon o mirnom okupljanju, Narodne novine Županije Zapadnohercegovačke 17/24; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: Narodne novine Županije Zapadnohercegovačke 17/24, as read in corpus/.
* situation: A peaceful assembly whose service of the ban is in question, by whether it was notified in the shorter period for specially justified reasons.
* measures: .
* feature `kasna` (yes/no): obavijest u kraćem roku iz opravdanih razloga (čl. 16 st. 3: "ukoliko je obavijest dostavljena u roku iz članka 12. stavak (3)").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every such decision (čl. 16 st. 3: "48 sati").
* reading: The number is the outcome, not a threshold: the grid asks which period holds in which case. Each clause names its own kind of notice. A notice given in neither period is a case of its own: the law does not name it, and it is not one of the two values.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhMo16Rok

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o mirnom okupljanju (Narodne novine Županije Zapadnohercegovačke 17/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o mirnom okupljanju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- obavijest u kraćem roku iz opravdanih razloga (čl. 16 st. 3: "ukoliko je obavijest dostavljena u roku iz članka 12. stavak (3)") -/
  kasna : Bool
  deriving DecidableEq, Repr

/-- kasna = false -/
def a0 : Features := ⟨false⟩
/-- kasna = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the period for the service of the ban. -/
inductive Outcome where
  /-- 48 sati -/
  | redovni
  /-- 36 sata -/
  | kraci
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 16 st. 3 clause 1, its own conditions: "(3) Ukoliko je obavijest dostavljena u roku iz članka 12. stavaka (1) ovoga Zakona, rješenje iz stavka (1) ovoga članka dostavlja se najkasnije 48 sati prije prijavljenog termina održavanja mirnog okupljanja" -/
def c16_3_k1 : FRule Features Outcome :=
  ⟨"čl. 16 st. 3 clause 1", [⟨fun f => decide (f.kasna = false), .always⟩], Outcome.redovni⟩
def g16_3_k1 : FRule Features Outcome := c16_3_k1
/-- čl. 16 st. 3 clause 2, its own conditions: "ukoliko je obavijest dostavljena u roku iz članka 12. stavak (3) ovog Zakona rješenje iz stavka (1) ovog članka dostavlja se najkasnije 36 sata prije prijavljenog termina održavanja mirnog okupljanja." -/
def c16_3_k2 : FRule Features Outcome :=
  ⟨"čl. 16 st. 3 clause 2", [⟨fun f => decide (f.kasna = true), .always⟩], Outcome.kraci⟩
def g16_3_k2 : FRule Features Outcome := c16_3_k2

def rules : List (FRule Features Outcome) :=
  [g16_3_k1, g16_3_k2]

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

theorem text_reach_c16_3_k1 : Text.g16_3_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_3_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_3_k2 : Text.g16_3_k2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_3_k2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZzhMo16Rok
