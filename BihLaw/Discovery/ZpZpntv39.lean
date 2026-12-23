import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpZpntv39

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-zpntv-39.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽP Zakon o plaćama i naknadama u tijelima vlasti čl. 39: allowance of a civil servant or employee whose employment ends because of surplus, by years of service.

* act: Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske, Narodne novine Županije Posavske 9/23, 2/25; jurisdiction `canton-posavski`, rank `law`;
  version: 9/23 with 2/25 applied (corpus/, MH-986).
* situation: The allowance of one civil servant or employee whose employment ends because of surplus (čl. 39), by completed years of service.
* measures: radni staž (godina; čl. 39 tač. a: "za radni staž do 10 godina naknada iznosi tri posljednje neto plaće državnog službenika odnosno namještenika").
* gap domain: every civil servant or employee whose employment ends because of surplus: the lead-in gives each of them the allowance (čl. 39: "U slučaju prestanka radnog odnosa državnog službenika odnosno namještenika zbog prekobrojnosti, taj državni službenik odnosno namještenik ima pravo na naknadu").
* reading: 'do 10 godina' is at most 10 (le), 'od 11 do 30' is 11 to 30 inclusive, 'preko 30' is above 30 (gt).
* reading: The measure is service in completed years, so no value lies between 10 and 11. On a finer count (10 years and some months) the words leave a stretch open; the reading in completed years closes it, so it is not recorded as a gap (documentation/leads/mh-1031-bpk-zp-pay.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpZpntv39

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske (Narodne novine Županije Posavske 9/23, 2/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske",
    gazette := "Narodne novine Županije Posavske 9/23, 2/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of last net salaries čl. 39 gives. -/
inductive Outcome where
  /-- tri -/
  | m3
  /-- šest -/
  | m6
  /-- 10 posljednjih -/
  | m10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radni staž", unit := "godina" }]

/-- čl. 39 tač. a, its own conditions: "za radni staž do 10 godina naknada iznosi tri posljednje neto plaće državnog službenika odnosno namještenika" -/
def c39_a : FRule Features Outcome :=
  ⟨"čl. 39 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 10 "godina"))⟩], Outcome.m3⟩
def g39_a : FRule Features Outcome := c39_a
/-- čl. 39 tač. b, its own conditions: "za radni staž od 11 do 30 godina naknada iznosi šest posljednjih neto plaća državnog službenika odnosno namještenika" -/
def c39_b : FRule Features Outcome :=
  ⟨"čl. 39 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 11 "godina")) (.atom (.cmp 0 .le 30 "godina")))⟩], Outcome.m6⟩
def g39_b : FRule Features Outcome := c39_b
/-- čl. 39 tač. c, its own conditions: "za radni staž preko 30 godina naknada iznosi 10 posljednjih neto plaća državnog službenika odnosno namještenika" -/
def c39_c : FRule Features Outcome :=
  ⟨"čl. 39 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "godina"))⟩], Outcome.m10⟩
def g39_c : FRule Features Outcome := c39_c

def rules : List (FRule Features Outcome) :=
  [g39_a, g39_b, g39_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every civil servant or employee whose employment ends because of surplus: the lead-in gives each of them the allowance. -/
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

theorem text_reach_c39_a : Text.g39_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g39_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c39_b : Text.g39_b.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g39_b.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c39_c : Text.g39_c.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g39_c.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZpZpntv39
