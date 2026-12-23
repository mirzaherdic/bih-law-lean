import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZpnov36

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zpnov-36.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o plaćama i naknadama u organima vlasti čl. 36: allowance of a civil servant or employee whose employment ends because of surplus, by years of service.

* act: Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona, Službene novine Tuzlanskog kantona 2/25; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 2/25 as published (corpus/, MH-980).
* situation: The allowance of one civil servant or employee whose employment ends because of surplus (čl. 36), by completed years of service.
* measures: radni staž (godina; čl. 36 tač. a: "za radni staž do 10 godina naknada iznosi tri neto plaće državnog službenika odnosno namještenika").
* gap domain: every civil servant or employee whose employment ends because of surplus: the lead-in gives each of them the allowance (čl. 36: "U slučaju prestanka radnog odnosa državnog službenika i namještenika zbog prekobrojnosti, taj državni službenik i namještenik ima pravo na naknadu u iznosu").
* reading: 'do 10 godina' is at most 10 (le), 'od 11 do 30' is 11 to 30 inclusive, 'preko 30' is above 30 (gt).
* reading: The measure is service in completed years, so no value lies between 10 and 11. On a finer count (10 years and some months) the words leave a stretch open; there FBiH Zakon o radu čl. 111 applies through čl. 51 of the TK Zakon o državnoj službi, so it is not recorded as a gap (documentation/leads/mh-1022-tk-pay.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZpnov36

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona (Službene novine Tuzlanskog kantona 2/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 2/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of net salaries čl. 36 gives. -/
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

/-- čl. 36 tač. a, its own conditions: "za radni staž do 10 godina naknada iznosi tri neto plaće državnog službenika odnosno namještenika" -/
def c36_a : FRule Features Outcome :=
  ⟨"čl. 36 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 10 "godina"))⟩], Outcome.m3⟩
def g36_a : FRule Features Outcome := c36_a
/-- čl. 36 tač. b, its own conditions: "za radni staž od 11 do 30 godina naknada iznosi šest neto plaća državnog službenika odnosno namještenika" -/
def c36_b : FRule Features Outcome :=
  ⟨"čl. 36 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 11 "godina")) (.atom (.cmp 0 .le 30 "godina")))⟩], Outcome.m6⟩
def g36_b : FRule Features Outcome := c36_b
/-- čl. 36 tač. c, its own conditions: "za radni staž preko 30 godina naknada iznosi deset neto plaća državnog službenika odnosno namještenika" -/
def c36_c : FRule Features Outcome :=
  ⟨"čl. 36 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "godina"))⟩], Outcome.m10⟩
def g36_c : FRule Features Outcome := c36_c

def rules : List (FRule Features Outcome) :=
  [g36_a, g36_b, g36_c]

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

theorem text_reach_c36_a : Text.g36_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c36_b : Text.g36_b.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_b.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c36_c : Text.g36_c.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_c.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.TkZpnov36
