import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZds50

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zds-50.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o državnoj službi čl. 50 st. 1, 5: on which list of grounds a civil servant's unpaid leave may be granted, by its length.

* act: Закон о државној служби у Босанско-подрињском кантону Горажде, Službene novine Bosansko-podrinjskog kantona Goražde 3/18, 6/20, 5/24; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 3/18 with 6/20 and 5/24 applied (Cyrillic text).
* situation: An unpaid leave of a civil servant, by its length in days.
* measures: trajanje neplaćenog odsustva (dana) (dan; čl. 50 st. 1: "неплаћено одсуство до 30 дана у календарској години").
* gap domain: every unpaid leave on a ground of st. 1 or 5: the article is titled 'Неплаћено одсуство' and speaks of leave up to 30 days and of leave longer than 30 days (čl. 50 st. 5: "може се одобрити неплаћено одсуство у трајању дужем од 30 дана").
* reading: The length in calendar days ('30 дана'). 'до 30 дана' is up to and including 30 (le); 'у трајању дужем од 30 дана' is above 30 (gt). St. 1 counts the days of a calendar year; both are read as the length of the leave.
* reading: The outcome is the list of grounds the leave must rest on; two different lists are two different values (Outcomes.exact).
* not modelled (unsupported): čl. 50 st. 6, "не може трајати дуже од четири године": the ceilings of four and two years by ground: another measure (years), one ceiling for each ground.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZds50

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о државној служби у Босанско-подрињском кантону Горажде (Službene novine Bosansko-podrinjskog kantona Goražde 3/18, 6/20, 5/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о државној служби у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/18, 6/20, 5/24", article }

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
  /-- може се одобрити неплаћено одсуство до 30 дана -/
  | stav1
  /-- може се одобрити неплаћено одсуство у трајању дужем од 30 дана -/
  | stav5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje neplaćenog odsustva (dana)", unit := "dan" }]

/-- čl. 50 st. 1, its own conditions: "Државном службенику може се одобрити неплаћено одсуство до 30 дана у календарској години у случајевима" -/
def c50_1 : FRule Features Outcome :=
  ⟨"čl. 50 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 30 "dan"))⟩], Outcome.stav1⟩
def g50_1 : FRule Features Outcome := c50_1
/-- čl. 50 st. 5, its own conditions: "Изузетно, државном службенику у органу државне службе може се одобрити неплаћено одсуство у трајању дужем од 30 дана у сљедећим случајевима" -/
def c50_5 : FRule Features Outcome :=
  ⟨"čl. 50 st. 5", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "dan"))⟩], Outcome.stav5⟩
def g50_5 : FRule Features Outcome := c50_5

def rules : List (FRule Features Outcome) :=
  [g50_1, g50_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every unpaid leave on a ground of st. 1 or 5: the article is titled 'Неплаћено одсуство' and speaks of leave up to 30 days and of leave longer than 30 days. -/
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

theorem text_reach_c50_5 : Text.g50_5.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_5.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BpkZds50
