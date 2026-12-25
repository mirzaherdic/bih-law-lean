import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkZpnov37

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-zpnov-37.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK Zakon o platama i naknadama u organima vlasti čl. 37: allowance of a civil servant or employee whose employment ends because of surplus, by years of service.

* act: Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona, Službene novine Srednjobosanskog kantona 12/25; jurisdiction `canton-srednjobosanski`, rank `law`;
  version: 12/25 as published (corpus/, MH-2078).
* situation: The allowance of one civil servant or employee whose employment ends because of surplus (čl. 37), by completed years of service.
* measures: radni staž (godina; čl. 37 tač. a: "za radni staž do 10 godina, naknada iznosi tri neto plate državnog službenika, odnosno namještenika").
* gap domain: every civil servant or employee whose employment ends because of surplus: the lead-in gives each of them the allowance (čl. 37: "U slučaju prestanka radnog odnosa državnog službenika, odnosno namještenika zbog prekobrojnosti, taj državni službenik, odnosno namještenik ima pravo na naknadu").
* reading: 'do 10 godina' is at most 10 (le), 'od 11 do 30' is 11 to 30 inclusive, 'preko 30' is above 30 (gt).
* reading: The measure is service in completed years, so no value lies between 10 and 11. On a finer count (10 years and some months) the words leave a stretch open; there FBiH Zakon o radu čl. 111 applies, so it is not recorded as a gap (documentation/leads/mh-2078-sbk-pay-law.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkZpnov37

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 12/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 12/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of net salaries čl. 37 gives. -/
inductive Outcome where
  /-- tri -/
  | m3
  /-- šest -/
  | m6
  /-- deset -/
  | m10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radni staž", unit := "godina" }]

/-- čl. 37 tač. a, its own conditions: "za radni staž do 10 godina, naknada iznosi tri neto plate državnog službenika, odnosno namještenika" -/
def c37_a : FRule Features Outcome :=
  ⟨"čl. 37 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 10 "godina"))⟩], Outcome.m3⟩
def g37_a : FRule Features Outcome := c37_a
/-- čl. 37 tač. b, its own conditions: "za radni staž od 11 do 30 godina, naknada iznosi šest neto plata državnog službenika, odnosno namještenika" -/
def c37_b : FRule Features Outcome :=
  ⟨"čl. 37 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 11 "godina")) (.atom (.cmp 0 .le 30 "godina")))⟩], Outcome.m6⟩
def g37_b : FRule Features Outcome := c37_b
/-- čl. 37 tač. c, its own conditions: "za radni staž preko 30 godina, naknada iznosi deset neto plata državnog službenika, odnosno namještenika" -/
def c37_c : FRule Features Outcome :=
  ⟨"čl. 37 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "godina"))⟩], Outcome.m10⟩
def g37_c : FRule Features Outcome := c37_c

def rules : List (FRule Features Outcome) :=
  [g37_a, g37_b, g37_c]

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

theorem text_reach_c37_a : Text.g37_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_b : Text.g37_b.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_b.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_c : Text.g37_c.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_c.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.SbkZpnov37
