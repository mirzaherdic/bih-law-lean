import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsZpnov34

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-zpnov-34.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS Zakon o plaćama i naknadama u organima vlasti čl. 34: allowance of a civil servant or employee whose employment ends because of surplus, by years of service.

* act: Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo, Službene novine Kantona Sarajevo 5/19, 40/22, 6/25; jurisdiction `canton-sarajevo`, rank `law`;
  version: 5/19 with 40/22 and 6/25 applied (corpus/, MH-881).
* situation: The allowance of one civil servant or employee whose employment ends because of surplus (čl. 34 st. 1), by completed years of service.
* measures: radni staž (godina; čl. 34 st. 1 tač. a: "za radni staž do 10 godina naknada iznosi tri neto plaće državnog službenika odnosno namještenika").
* gap domain: every civil servant or employee whose employment ends because of surplus: the lead-in gives each of them the allowance (čl. 34 st. 1: "U slučaju prestanka radnog odnosa državnog službenika odnosno namještenika zbog prekobrojnosti, taj državni službenik odnosno namještenik ima pravo na naknadu u iznosu").
* reading: 'do 10 godina' is at most 10 (le), 'od 11 do 30' is 11 to 30 inclusive, 'preko 30' is above 30 (gt).
* reading: The measure is service in completed years, so no value lies between 10 and 11. On a finer count (10 years and some months) the words leave a stretch open; there FBiH Zakon o radu čl. 111 applies (KS Zakon o državnoj službi čl. 48, FBiH Zakon o namještenicima čl. 2), so it is not recorded as a gap (documentation/leads/mh-892-ks-pay-and-documents.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsZpnov34

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo (Službene novine Kantona Sarajevo 5/19, 40/22, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o plaćama i naknadama u organima vlasti Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 5/19, 40/22, 6/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of net salaries čl. 34 gives. -/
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

/-- čl. 34 st. 1 tač. a, its own conditions: "za radni staž do 10 godina naknada iznosi tri neto plaće državnog službenika odnosno namještenika" -/
def c34_1_a : FRule Features Outcome :=
  ⟨"čl. 34 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 10 "godina"))⟩], Outcome.m3⟩
def g34_1_a : FRule Features Outcome := c34_1_a
/-- čl. 34 st. 1 tač. b, its own conditions: "za radni staž od 11 do 30 godina naknada iznosi šest neto plaća državnog službenika odnosno namještenika" -/
def c34_1_b : FRule Features Outcome :=
  ⟨"čl. 34 st. 1 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 11 "godina")) (.atom (.cmp 0 .le 30 "godina")))⟩], Outcome.m6⟩
def g34_1_b : FRule Features Outcome := c34_1_b
/-- čl. 34 st. 1 tač. c, its own conditions: "za radni staž preko 30 godina naknada iznosi deset neto plaća državnog službenika odnosno namještenika" -/
def c34_1_c : FRule Features Outcome :=
  ⟨"čl. 34 st. 1 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "godina"))⟩], Outcome.m10⟩
def g34_1_c : FRule Features Outcome := c34_1_c

def rules : List (FRule Features Outcome) :=
  [g34_1_a, g34_1_b, g34_1_c]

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

theorem text_reach_c34_1_a : Text.g34_1_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g34_1_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c34_1_b : Text.g34_1_b.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g34_1_b.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c34_1_c : Text.g34_1_c.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g34_1_c.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsZpnov34
