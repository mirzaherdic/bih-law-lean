import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZds53

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zds-53.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Tuzlanski kanton Zakon o državnoj službi čl. 53 st. 1, 4: on which list of grounds a civil servant's unpaid leave may be granted, by its length.

* act: Закон о државној служби у Тузланском кантону, Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst; jurisdiction `canton-tuzlanski`, rank `law`;
  version: the official consolidated text 11/24 (Cyrillic).
* situation: An unpaid leave of a civil servant, by its length in days.
* measures: trajanje neplaćenog odsustva (dana) (dan; čl. 53 st. 1: "неплаћено одсуство до 30 дана у календарској години").
* gap domain: every unpaid leave on a ground of st. 1 or 4: the article is titled 'Неплаћено одсуство' and speaks of leave up to 30 days and of leave longer than 30 days (čl. 53 st. 4: "може се одобрити неплаћено одсуство у трајању дужем од 30 дана").
* reading: The length in calendar days ('30 дана'). 'до 30 дана' is up to and including 30 (le); 'у трајању дужем од 30 дана' is above 30 (gt). St. 1 counts the days of a calendar year; both are read as the length of the leave.
* reading: The outcome is the list of grounds the leave must rest on; two different lists are two different values (Outcomes.exact).
* not modelled (unsupported): čl. 53 st. 5, "не може трајати дуже од четири године": the ceilings of four and two years by ground: another measure (years), one ceiling for each ground.
* not modelled (unsupported): čl. 53 st. 1, "за синдикалне активности у трајању дужем од три дана у мјесецу": the monthly length of trade-union activity that opens this ground: another measure (days in a month), one lower bound inside the 30 days.
* not modelled (unsupported): čl. 53 st. 6, "у трајању од два радна дана у једној календарској години": a right to two working days for religious needs, another unit; it names its own ground and adds to st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZds53

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о државној служби у Тузланском кантону (Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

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
  | stav4
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje neplaćenog odsustva (dana)", unit := "dan" }]

/-- čl. 53 st. 1, its own conditions: "Државном службенику може се одобрити неплаћено одсуство до 30 дана у календарској години у случајевима" -/
def c53_1 : FRule Features Outcome :=
  ⟨"čl. 53 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 30 "dan"))⟩], Outcome.stav1⟩
def g53_1 : FRule Features Outcome := c53_1
/-- čl. 53 st. 4, its own conditions: "Изузетно, државном службенику у органу државне службе може се одобрити неплаћено одсуство у трајању дужем од 30 дана у сљедећим случајевима" -/
def c53_4 : FRule Features Outcome :=
  ⟨"čl. 53 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "dan"))⟩], Outcome.stav4⟩
def g53_4 : FRule Features Outcome := c53_4

def rules : List (FRule Features Outcome) :=
  [g53_1, g53_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every unpaid leave on a ground of st. 1 or 4: the article is titled 'Неплаћено одсуство' and speaks of leave up to 30 days and of leave longer than 30 days. -/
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

theorem text_reach_c53_1 : Text.g53_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g53_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c53_4 : Text.g53_4.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g53_4.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.TkZds53
