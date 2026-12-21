import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsZup22

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-zup-22.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton Sarajevo Zakon o unutrašnjim poslovima čl. 22: who performs the function of the minister when the minister is prevented, by the length of the absence.

* act: Zakon o unutrašnjim poslovima Kantona Sarajevo, Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26; jurisdiction `canton-sarajevo`, rank `law`;
  version: the corpus text of 1/16 with 26/19, 31/19, 39/20 and 18/26 applied (čl. 22 unchanged since 1/16).
* situation: The minister of internal affairs of Kanton Sarajevo cannot perform the function, by the length of the absence in calendar days.
* measures: trajanje spriječenosti ministra (dana) (dan; čl. 22 st. 1: "U slučaju privremene spriječenosti ministra do 30 dana").
* gap domain: every absence of the minister: čl. 22 is titled 'Zamjena ministra' and its two paragraphs together speak of the minister prevented for up to 30 days and for longer than 30 days (čl. 22 st. 2: "Ukoliko ministar, zbog odsustva ili drugih stvarnih ili pravnih razloga, ne može vršiti svoju funkciju duže od 30 dana").
* reading: The absence in calendar days ('30 dana'). 'do 30 dana' is up to and including 30 (le); 'duže od 30 dana' is above 30 (gt). St. 1 speaks of a temporary prevention, st. 2 of absence or other factual or legal reasons; both are read as the minister's inability to perform the function, so the measure is the same.
* reading: The outcome is the person who performs the function; two different persons clash (Outcomes.exact).
* not modelled (unsupported): čl. 22 st. 1, "a kada se razmatraju materijali iz nadležnosti Ministarstva sjednicama Vlade Kantona prisustvuje sekretar bez prava glasa": the secretary's attendance at Government sessions without a vote: another conduct, with no threshold of its own.
* not modelled (unsupported): čl. 22 st. 2, "dok on ne bude u stanju da ponovo preuzme funkciju ili dok se ne imenuje novi ministar": the end of the substitution, an event, not a threshold.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsZup22

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o unutrašnjim poslovima Kantona Sarajevo (Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o unutrašnjim poslovima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- who performs the function of the minister. -/
inductive Outcome where
  /-- funkciju ministra vrši sekretar ministarstva -/
  | sekretar
  /-- funkciju ministra vrši član Vlade Kantona kojeg odredi premijer -/
  | clanVlade
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje spriječenosti ministra (dana)", unit := "dan" }]

/-- čl. 22 st. 1, its own conditions: "U slučaju privremene spriječenosti ministra do 30 dana, funkciju ministra vrši sekretar ministarstva" -/
def c22_1 : FRule Features Outcome :=
  ⟨"čl. 22 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 30 "dan"))⟩], Outcome.sekretar⟩
def g22_1 : FRule Features Outcome := c22_1
/-- čl. 22 st. 2, its own conditions: "Ukoliko ministar, zbog odsustva ili drugih stvarnih ili pravnih razloga, ne može vršiti svoju funkciju duže od 30 dana, funkciju ministra vrši član Vlade Kantona kojeg odredi premijer" -/
def c22_2 : FRule Features Outcome :=
  ⟨"čl. 22 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "dan"))⟩], Outcome.clanVlade⟩
def g22_2 : FRule Features Outcome := c22_2

def rules : List (FRule Features Outcome) :=
  [g22_1, g22_2]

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

theorem text_reach_c22_2 : Text.g22_2.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_2.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsZup22
