import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsZds50

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-zds-50.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton Sarajevo Zakon o državnoj službi čl. 50: on which list of grounds a civil servant's unpaid leave may be granted, by its length.

* act: Zakon o državnoj službi u Kantonu Sarajevo, Službene novine Kantona Sarajevo 31/16, 45/19, 6/25; jurisdiction `canton-sarajevo`, rank `law`;
  version: the corpus text of 31/16 with 45/19 and 6/25 applied (čl. 50 as replaced by 6/25 čl. 16).
* situation: An unpaid leave of a civil servant of Kanton Sarajevo, by its length in days.
* measures: trajanje neplaćenog odsustva (dana) (dan; čl. 50 st. 1: "neplaćeno odsustvo do 30 dana u kalendarskoj godini").
* gap domain: every unpaid leave: čl. 50 is titled 'Neplaćeno odsustvo' and speaks of leave up to 30 days and of leave longer than 30 days (čl. 50 st. 4: "državnom službeniku u organu državne službe može se odobriti neplaćeno odsustvo u trajanju dužem od 30 dana").
* reading: The length in calendar days ('30 dana'). 'do 30 dana' is up to and including 30 (le); 'u trajanju dužem od 30 dana' is above 30 (gt). St. 1 counts the days of a calendar year; both are read as the length of the leave.
* reading: The outcome is the list of grounds the leave must rest on (st. 1 tač. a–e or st. 4 tač. a–b); two different lists are two different values (Outcomes.exact).
* not modelled (unsupported): čl. 50 st. 5, "ne može trajati duže od četiri godine": the ceilings of four and two years by ground: another measure (years), one ceiling for each ground.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsZds50

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o državnoj službi u Kantonu Sarajevo (Službene novine Kantona Sarajevo 31/16, 45/19, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o državnoj službi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 31/16, 45/19, 6/25", article }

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
  /-- može se odobriti neplaćeno odsustvo do 30 dana -/
  | stav1
  /-- može se odobriti neplaćeno odsustvo u trajanju dužem od 30 dana -/
  | stav4
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje neplaćenog odsustva (dana)", unit := "dan" }]

/-- čl. 50 st. 1, its own conditions: "Državnom službeniku može se odobriti neplaćeno odsustvo do 30 dana u kalendarskoj godini u slučajevima:" -/
def c50_1 : FRule Features Outcome :=
  ⟨"čl. 50 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 30 "dan"))⟩], Outcome.stav1⟩
def g50_1 : FRule Features Outcome := c50_1
/-- čl. 50 st. 4, its own conditions: "Izuzetno, državnom službeniku u organu državne službe može se odobriti neplaćeno odsustvo u trajanju dužem od 30 dana u slijedećim slučajevima:" -/
def c50_4 : FRule Features Outcome :=
  ⟨"čl. 50 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "dan"))⟩], Outcome.stav4⟩
def g50_4 : FRule Features Outcome := c50_4

def rules : List (FRule Features Outcome) :=
  [g50_1, g50_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every unpaid leave: čl. 50 is titled 'Neplaćeno odsustvo' and speaks of leave up to 30 days and of leave longer than 30 days. -/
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

theorem text_reach_c50_1 : Text.g50_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c50_4 : Text.g50_4.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_4.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsZds50
