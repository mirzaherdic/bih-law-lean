import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpZds46

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-zds-46.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Županija Posavska Zakon o državnim službenicima i namještenicima čl. 46: on which grounds a civil servant's unpaid leave may be granted, by its length.

* act: Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj, Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17; jurisdiction `canton-posavski`, rank `law`;
  version: the corpus text of 9/13 with 11/13, 2/14 and 6/17 applied (čl. 46 as 9/13 published it).
* situation: An unpaid leave of a civil servant of Županija Posavska, by its length in working days.
* measures: trajanje neplaćenog dopusta (radnih dana) (radni dan; čl. 46 st. 1: "neplaćeni dopust do 30 radnih dana u kalendarskoj godini").
* gap domain: every unpaid leave: čl. 46 is titled 'Neplaćeni dopust' and speaks of leave up to 30 working days and of leave longer than 30 working days (čl. 46 st. 3: "državnom službeniku u tijelu državne službe može se odobriti neplaćeni dopust u trajanju duljem od 30 radnih dana").
* reading: The length in working days ('30 radnih dana'). 'do 30 radnih dana' is up to and including 30 (le); 'u trajanju duljem od 30 radnih dana' is above 30 (gt). St. 1 counts the days of a calendar year; both are read as the length of the leave.
* reading: The outcome is the set of grounds the leave must rest on (st. 1: the cases of the Government's regulation; st. 3: tač. a–c); two different sets are two different values (Outcomes.exact).
* not modelled (unsupported): čl. 46 st. 4, "ne može trajati duže od četiri godine": the ceilings of four, two and one year by ground: another measure (years), one ceiling for each ground.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpZds46

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj (Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the list of grounds on which the leave may be granted. -/
inductive Outcome where
  /-- može se odobriti neplaćeni dopust do 30 radnih dana -/
  | stav1
  /-- može se odobriti neplaćeni dopust u trajanju duljem od 30 radnih dana -/
  | stav3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje neplaćenog dopusta (radnih dana)", unit := "radni dan" }]

/-- čl. 46 st. 1, its own conditions: "Državnom službeniku može se odobriti neplaćeni dopust do 30 radnih dana u kalendarskoj godini" -/
def c46_1 : FRule Features Outcome :=
  ⟨"čl. 46 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 30 "radni dan"))⟩], Outcome.stav1⟩
def g46_1 : FRule Features Outcome := c46_1
/-- čl. 46 st. 3, its own conditions: "Iznimno, državnom službeniku u tijelu državne službe može se odobriti neplaćeni dopust u trajanju duljem od 30 radnih dana u slijedećim slučajevima:" -/
def c46_3 : FRule Features Outcome :=
  ⟨"čl. 46 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "radni dan"))⟩], Outcome.stav3⟩
def g46_3 : FRule Features Outcome := c46_3

def rules : List (FRule Features Outcome) :=
  [g46_1, g46_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every unpaid leave: čl. 46 is titled 'Neplaćeni dopust' and speaks of leave up to 30 working days and of leave longer than 30 working days. -/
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

theorem text_reach_c46_1 : Text.g46_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g46_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c46_3 : Text.g46_3.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g46_3.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZpZds46
