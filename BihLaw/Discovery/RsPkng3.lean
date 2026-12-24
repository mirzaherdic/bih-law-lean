import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPkng3

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-pkng-3.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Pravilnik o koncesionim naknadama i garancijama čl. 3 st. 2: the fee for the right granted in electricity, energy products and mining, by the value of the planned investment.

* act: Правилник о концесионим накнадама и гаранцијама у области електроенергетике, енергената, рударства и геологије, Službeni glasnik Republike Srpske 79/18; jurisdiction `rs`, rank `bylaw`;
  version: as published in 79/18 (no amendment in the corpus).
* situation: A concession in electricity, energy products or mining, by the value of the planned investment in KM.
* measures: вриједност планиране инвестиције (KM; čl. 3 st. 2: "утврђује се процентуално од вриједности планиране инвестиције").
* gap domain: every concession in electricity, energy products and mining: st. 2 fixes the fee for each by the value of the planned investment (čl. 3 st. 2: "Концесиона накнада за уступљено право у области електроенергетике, енергената и рударства утврђује се процентуално од вриједности планиране инвестиције у распону од 0,5% до 5%, како слиједи:").
* reading: 'до X' is at most X and 'веће од X' above X, as the words say; the bands meet at each limit in any unit.
* reading: The rate is what each band fixes; the fee in KM is a product and is not searched. That a larger investment just above a limit pays less in KM than one just below it follows from rates on the whole amount and is no conflict of norms.
* not modelled (not a case): čl. 3 st. 3, "Концесиона накнада за уступљено право у области геологије утврђује се у износу 2% од вриједности планиране инвестиције.": another field (geology), which st. 2 does not name; one rate without a threshold.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPkng3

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

/-- the percentage of the planned investment paid for the right granted. -/
inductive Outcome where
  /-- 5% -/
  | p5
  /-- 3% -/
  | p3
  /-- 1% -/
  | p1
  /-- 0,5% -/
  | p05
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "вриједност планиране инвестиције", unit := "KM" }]

/-- čl. 3 st. 2 tač. 1, its own conditions: "за инвестиције до 10.000.000 КМ је 5%" -/
def c3_2_1 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 10000000 "KM"))⟩], Outcome.p5⟩
def g3_2_1 : FRule Features Outcome := c3_2_1
/-- čl. 3 st. 2 tač. 2, its own conditions: "за инвестиције вриједности веће од 10.000.000 КМ до 50.000.000 КМ је 3%" -/
def c3_2_2 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 10000000 "KM")) (.atom (.cmp 0 .le 50000000 "KM")))⟩], Outcome.p3⟩
def g3_2_2 : FRule Features Outcome := c3_2_2
/-- čl. 3 st. 2 tač. 3, its own conditions: "за инвестиције вриједности веће од 50.000.000 КМ до 100.000.000 КМ је 1%" -/
def c3_2_3 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 50000000 "KM")) (.atom (.cmp 0 .le 100000000 "KM")))⟩], Outcome.p1⟩
def g3_2_3 : FRule Features Outcome := c3_2_3
/-- čl. 3 st. 2 tač. 4, its own conditions: "за инвестиције веће од 100.000.000 КМ је 0,5%" -/
def c3_2_4 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 100000000 "KM"))⟩], Outcome.p05⟩
def g3_2_4 : FRule Features Outcome := c3_2_4

def rules : List (FRule Features Outcome) :=
  [g3_2_1, g3_2_2, g3_2_3, g3_2_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every concession in electricity, energy products and mining: st. 2 fixes the fee for each by the value of the planned investment. -/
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

theorem text_reach_c3_2_1 : Text.g3_2_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c3_2_2 : Text.g3_2_2.Holds a0 (Logic.vecFun [10000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_2.cond a0) = .found [[10000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c3_2_3 : Text.g3_2_3.Holds a0 (Logic.vecFun [50000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_3.cond a0) = .found [[50000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c3_2_4 : Text.g3_2_4.Holds a0 (Logic.vecFun [100000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_4.cond a0) = .found [[100000001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsPkng3
