import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoPrekrsaji30

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-prekrsaji-30.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o prekršajima čl. 30 st. 1: limitation period for starting and conducting misdemeanour proceedings.

* act: Zakon o prekršajima Brčko distrikta BiH, Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22; jurisdiction `brcko`, rank `law`;
  version: 24/07; čl. 30 never amended; not an official consolidated text.
* situation: A misdemeanour, by the fine prescribed for it (the only penalty of the law, čl. 11 st. 1).
* measures: propisana novčana kazna (KM; čl. 30 st. 1 tač. a: "novčana kazna do tri hiljade konvertibilnih maraka (3.000,00 KM)").
* gap domain: every misdemeanour, whatever the fine prescribed for it (čl. 30 st. 1: "Prekršajni postupak ne može se pokrenuti ni voditi:").
* reading: Amounts in whole KM; 'do' inclusive, 'veća od' strict.
* reading: For a fine prescribed as a range the measure is read as its upper end.
* reading: The longer periods another law may set (st. 2) are not modelled.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoPrekrsaji30

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima Brčko distrikta BiH (Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o prekršajima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the time after which proceedings can no longer be started or conducted. -/
inductive Outcome where
  /-- godinu dana -/
  | jedna
  /-- dvije godine -/
  | dvije
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "propisana novčana kazna", unit := "KM" }]

/-- čl. 30 st. 1 tač. a, its own conditions: "za prekršaje za koje je propisana novčana kazna do tri hiljade konvertibilnih maraka (3.000,00 KM) kad protekne godinu dana od dana kada je prekršaj izvršen" -/
def c30_1_a : FRule Features Outcome :=
  ⟨"čl. 30 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 3000 "KM"))⟩], Outcome.jedna⟩
def g30_1_a : FRule Features Outcome := c30_1_a
/-- čl. 30 st. 1 tač. b, its own conditions: "za prekršaje za koje je propisana novčana kazna veća od tri hiljade konvertibilnih maraka (3.000,00 KM) kad proteknu dvije godine od dana kada je prekršaj izvršen" -/
def c30_1_b : FRule Features Outcome :=
  ⟨"čl. 30 st. 1 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .gt 3000 "KM"))⟩], Outcome.dvije⟩
def g30_1_b : FRule Features Outcome := c30_1_b

def rules : List (FRule Features Outcome) :=
  [g30_1_a, g30_1_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every misdemeanour, whatever the fine prescribed for it. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c30_1_a : Text.g30_1_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g30_1_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c30_1_b : Text.g30_1_b.Holds a0 (Logic.vecFun [3001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g30_1_b.cond a0) = .found [[3001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BrckoPrekrsaji30
