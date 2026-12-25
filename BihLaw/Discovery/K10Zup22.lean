import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Zup22

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-zup-22.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 Zakon o unutarnjim poslovima čl. 22: who performs the duty of the minister when the minister is prevented, by the length of the absence.

* act: Zakon o unutarnjim poslovima Kantona 10, Narodne novine Hercegbosanske županije 11/23, 10/26; jurisdiction `canton-10`, rank `law`;
  version: the corpus text of 11/23 with 10/26 applied (MH-1686).
* situation: The minister of internal affairs of Kanton 10 cannot perform the duty, by the length of the absence in calendar days.
* measures: trajanje spriječenosti ministra (dana) (dan; čl. 22 st. 1: "U slučaju privremene spriječenosti ministra do 30 dana").
* gap domain: every absence of the minister: čl. 22 is titled 'Zamjena ministra' and its two paragraphs together speak of the minister prevented for up to 30 days and for longer than 30 days (čl. 22: "Ukoliko ministar, zbog odsustva ili drugih stvarnih ili pravnih razloga, ne može vršili svoju dužnost duže od 30 dana").
* reading: The absence in calendar days ('30 dana'). 'do 30 dana' is up to and including 30 (le); 'duže od 30 dana' is above 30 (gt). St. 1 speaks of a temporary prevention, the second paragraph of absence or other factual or legal reasons; both are read as the minister's inability to perform the duty, so the measure is the same.
* reading: The second paragraph is printed '(.2)' (a misprinted '(2)'; meta.json) and is an entry of its own that coverage reads as 'čl. 22 ¶2'; run.py finds no paragraph '(2)', so the rule cites the article 'čl. 22', whose text holds the quote once. The text prints 'vršili' for 'vršiti'.
* reading: The outcome is the person who performs the duty; two different persons clash (Outcomes.exact).
* not modelled (unsupported): čl. 22 st. 1, "a kada se razmatraju materijali iz nadležnosti Ministarstva, na sjednicama Vlade prisustvuje pomoćnik ministra bez prava glasa": the assistant minister's attendance at Government sessions without a vote: another conduct, with no threshold of its own.
* not modelled (unsupported): čl. 22, "dok ministar ne bude u stanju da ponovo preuzme dužnost ih dok se ne imenuje novi ministar": the end of the substitution, an event, not a threshold.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Zup22

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o unutarnjim poslovima Kantona 10 (Narodne novine Hercegbosanske županije 11/23, 10/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o unutarnjim poslovima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- who performs the duty of the minister. -/
inductive Outcome where
  /-- dužnost ministra vrši pomoćnik ministra -/
  | pomocnik
  /-- dužnost ministra vrši osoba koju imenuje Vlada -/
  | osobaVlade
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje spriječenosti ministra (dana)", unit := "dan" }]

/-- čl. 22 st. 1, its own conditions: "U slučaju privremene spriječenosti ministra do 30 dana, dužnost ministra vrši pomoćnik ministra" -/
def c22_1 : FRule Features Outcome :=
  ⟨"čl. 22 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 30 "dan"))⟩], Outcome.pomocnik⟩
def g22_1 : FRule Features Outcome := c22_1
/-- čl. 22, its own conditions: "Ukoliko ministar, zbog odsustva ili drugih stvarnih ili pravnih razloga, ne može vršili svoju dužnost duže od 30 dana, dužnost ministra vrši osoba koju imenuje Vlada" -/
def c22 : FRule Features Outcome :=
  ⟨"čl. 22", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "dan"))⟩], Outcome.osobaVlade⟩
def g22 : FRule Features Outcome := c22

def rules : List (FRule Features Outcome) :=
  [g22_1, g22]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every absence of the minister: čl. 22 is titled 'Zamjena ministra' and its two paragraphs together speak of the minister prevented for up to 30 days and for longer than 30 days. -/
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

theorem text_reach_c22_1 : Text.g22_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c22 : Text.g22.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.K10Zup22
