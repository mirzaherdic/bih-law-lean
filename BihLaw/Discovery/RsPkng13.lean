import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPkng13

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-pkng-13.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Pravilnik o koncesionim naknadama i garancijama čl. 13 st. 1: the performance guarantee, by the value of the investment.

* act: Правилник о концесионим накнадама и гаранцијама у области електроенергетике, енергената, рударства и геологије, Službeni glasnik Republike Srpske 79/18; jurisdiction `rs`, rank `bylaw`;
  version: as published in 79/18 (no amendment in the corpus).
* situation: A concession contract, by the value of the investment in KM.
* measures: вриједност инвестиције (KM; čl. 13 st. 1: "одређује се према вриједности инвестиције").
* gap domain: every concession contract: st. 1 fixes the performance guarantee by the value of the investment (čl. 13 st. 1: "Банкарска гаранција за добро извршење посла доставља се у року од 60 дана од дана закључења уговора о концесији и одређује се према вриједности инвестиције:").
* reading: 'до X' is at most X and 'веће од X' above X, as the words say.
* not modelled (not a case): čl. 13 st. 2, "Банкарска гаранција за одржавање и пренос": another guarantee (maintenance and transfer), one rate without a threshold.
* not modelled (unsupported): čl. 13 st. 3, "одређује се у износу од 3% троструког износа просјечног годишњег укупног прихода": another guarantee (land reclamation): a share of a computed average income; the ten years only choose the years averaged.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPkng13

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Правилник о концесионим накнадама и гаранцијама у области електроенергетике, енергената, рударства и геологије (Službeni glasnik Republike Srpske 79/18). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о концесионим накнадама и гаранцијама у области електроенергетике, енергената, рударства и геологије",
    gazette := "Službeni glasnik Republike Srpske 79/18", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the performance guarantee as a percentage of the investment. -/
inductive Outcome where
  /-- 5% -/
  | p5
  /-- 4% -/
  | p4
  /-- 3% -/
  | p3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "вриједност инвестиције", unit := "KM" }]

/-- čl. 13 st. 1 tač. 1, its own conditions: "за инвестиције до 10.000.000 КМ је 5%" -/
def c13_1_1 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 10000000 "KM"))⟩], Outcome.p5⟩
def g13_1_1 : FRule Features Outcome := c13_1_1
/-- čl. 13 st. 1 tač. 2, its own conditions: "за инвестиције вриједности веће од 10.000.000 КМ до 100.000.000 КМ је 4%" -/
def c13_1_2 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 10000000 "KM")) (.atom (.cmp 0 .le 100000000 "KM")))⟩], Outcome.p4⟩
def g13_1_2 : FRule Features Outcome := c13_1_2
/-- čl. 13 st. 1 tač. 3, its own conditions: "за инвестиције веће од 100.000.000 КМ је 3%" -/
def c13_1_3 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 100000000 "KM"))⟩], Outcome.p3⟩
def g13_1_3 : FRule Features Outcome := c13_1_3

def rules : List (FRule Features Outcome) :=
  [g13_1_1, g13_1_2, g13_1_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every concession contract: st. 1 fixes the performance guarantee by the value of the investment. -/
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

theorem text_reach_c13_1_1 : Text.g13_1_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_2 : Text.g13_1_2.Holds a0 (Logic.vecFun [10000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_2.cond a0) = .found [[10000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_3 : Text.g13_1_3.Holds a0 (Logic.vecFun [100000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_3.cond a0) = .found [[100000001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsPkng13
