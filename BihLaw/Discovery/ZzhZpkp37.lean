import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhZpkp37

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-zpkp-37.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽZH Zakon o plaćama i naknadama korisnika Proračuna čl. 37: compensation on redundancy, by completed years of service.

* act: Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke, Narodne novine Županije Zapadnohercegovačke 14/26; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: the gazette text of 14/26.
* situation: The compensation of a civil servant or employee whose employment ends because of redundancy, by service in completed years (čl. 37).
* measures: radni staž (godina; čl. 37 tač. a: "za radni staž do 10 godina").
* gap domain: every civil servant or employee whose employment ends because of redundancy: the lead-in gives each the right to the compensation (čl. 37: "U slučaju prestanka radnog odnosa državnog službenika odnosno namještenika zbog prekobrojnosti, taj državni službenik odnosno namještenik ima pravo na naknadu").
* reading: Service is counted in completed years, as the bands 'do 10' and 'od 11' suggest: a person with ten years and some months has ten completed years and falls under a). Counted in months, the time between ten and eleven years would have no row; that count is not searched here.
* reading: One compensation is paid, so two different numbers of salaries for one person would clash (Outcomes.exact).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhZpkp37

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 14/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of net salaries paid. -/
inductive Outcome where
  /-- tri neto plaće -/
  | tri
  /-- šest neto plaća -/
  | sest
  /-- deset neto plaća -/
  | deset
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radni staž", unit := "godina" }]

/-- čl. 37 tač. a, its own conditions: "za radni staž do 10 godina, naknada iznosi tri neto plaće" -/
def c37_a : FRule Features Outcome :=
  ⟨"čl. 37 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 10 "godina"))⟩], Outcome.tri⟩
def g37_a : FRule Features Outcome := c37_a
/-- čl. 37 tač. b, its own conditions: "za radni staž od 11 do 30 godina, naknada iznosi šest neto plaća" -/
def c37_b : FRule Features Outcome :=
  ⟨"čl. 37 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 11 "godina")) (.atom (.cmp 0 .le 30 "godina")))⟩], Outcome.sest⟩
def g37_b : FRule Features Outcome := c37_b
/-- čl. 37 tač. c, its own conditions: "za radni staž preko 30 godina, naknada iznosi deset neto plaća" -/
def c37_c : FRule Features Outcome :=
  ⟨"čl. 37 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "godina"))⟩], Outcome.deset⟩
def g37_c : FRule Features Outcome := c37_c

def rules : List (FRule Features Outcome) :=
  [g37_a, g37_b, g37_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every civil servant or employee whose employment ends because of redundancy: the lead-in gives each the right to the compensation. -/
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

theorem text_reach_c37_a : Text.g37_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_b : Text.g37_b.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_b.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_c : Text.g37_c.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_c.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZzhZpkp37
