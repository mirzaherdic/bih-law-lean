import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpZup21

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-zup-21.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Županija Posavska Zakon o unutarnjim poslovima (14/21) čl. 21: who performs the duty of the minister when the minister is prevented, by the length of the absence.

* act: Zakon o unutarnjim poslovima Županije Posavske, Narodne novine Županije Posavske 14/21; jurisdiction `canton-posavski`, rank `law`;
  version: the corpus text of the original 14/21 (no amending act to 15/26).
* situation: The minister of internal affairs of Županija Posavska cannot perform the duty, by the length of the absence in calendar days.
* measures: trajanje spriječenosti ministra (dana) (dan; čl. 21 st. 1: "U slučaju privremene spriječenosti ministra do 30 dana").
* gap domain: every absence of the minister: čl. 21 is titled 'Zamjena ministra' and its two paragraphs together speak of the minister prevented for up to 30 days and for longer than 30 days (čl. 21 st. 2: "Ukoliko ministar, zbog odsustva ili drugih stvarnih ili pravnih razloga, ne može vršiti svoju dužnost duže od 30 dana").
* reading: The absence in calendar days ('30 dana'). 'do 30 dana' is up to and including 30 (le); 'duže od 30 dana' is above 30 (gt). St. 1 speaks of a temporary prevention, st. 2 of absence or other factual or legal reasons; both are read as the minister's inability to perform the duty, so the measure is the same.
* reading: The outcome is the person who performs the duty; two different persons clash (Outcomes.exact).
* not modelled (unsupported): čl. 21 st. 1, "a kada se razmatraju materijali iz nadležnosti Ministarstva sjednicama Vlade prisustvuje tajnik bez prava glasa": the secretary's attendance at Government sessions without a vote: another conduct, with no threshold of its own.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpZup21

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o unutarnjim poslovima Županije Posavske (Narodne novine Županije Posavske 14/21). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o unutarnjim poslovima Županije Posavske",
    gazette := "Narodne novine Županije Posavske 14/21", article }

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
  /-- dužnost ministra vrši tajnik Ministarstva -/
  | tajnik
  /-- dužnost ministra vrši osoba koju imenuje Vlada -/
  | imenovaniVlada
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje spriječenosti ministra (dana)", unit := "dan" }]

/-- čl. 21 st. 1, its own conditions: "U slučaju privremene spriječenosti ministra do 30 dana, dužnost ministra vrši tajnik Ministarstva" -/
def c21_1 : FRule Features Outcome :=
  ⟨"čl. 21 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 30 "dan"))⟩], Outcome.tajnik⟩
def g21_1 : FRule Features Outcome := c21_1
/-- čl. 21 st. 2, its own conditions: "Ukoliko ministar, zbog odsustva ili drugih stvarnih ili pravnih razloga, ne može vršiti svoju dužnost duže od 30 dana, dužnost ministra vrši osoba koju imenuje Vlada" -/
def c21_2 : FRule Features Outcome :=
  ⟨"čl. 21 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "dan"))⟩], Outcome.imenovaniVlada⟩
def g21_2 : FRule Features Outcome := c21_2

def rules : List (FRule Features Outcome) :=
  [g21_1, g21_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every absence of the minister: čl. 21 is titled 'Zamjena ministra' and its two paragraphs together speak of the minister prevented for up to 30 days and for longer than 30 days. -/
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

theorem text_reach_c21_1 : Text.g21_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_2 : Text.g21_2.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_2.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZpZup21
