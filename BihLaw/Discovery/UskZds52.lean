import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskZds52

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-zds-52.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Unsko-sanski kanton Zakon o državnoj službi čl. 52 tač. j, čl. 64: what happens to the employment of a civil servant who serves a prison sentence, by its length.

* act: Zakon o državnoj službi u Unsko-sanskom kantonu, Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: the corpus text of 14/17 with 15/20 and 27/25 applied (čl. 52 and 64 as 14/17 published them).
* situation: A prison sentence a civil servant of Unsko-sanski kanton begins to serve, by its length in months.
* measures: trajanje kazne zatvora (mjeseci) (mjesec; čl. 64 st. 1: "Državnom službeniku koji izdržava kaznu zatvora do tri mjeseca").
* gap domain: every prison sentence a civil servant serves: čl. 64 is titled 'Mirovanje prava iz radnog odnosa za vrijeme izdržavanja kazne zatvora', čl. 52 tač. j names the longer sentences (čl. 64 st. 1: "za vrijeme trajanja izdržavanja kazne zatvora, prava iz radnog odnosa miruju").
* reading: The length of the sentence in months. 'do tri mjeseca' is up to and including three (le); 'u trajanju dužem od tri mjeseca' is above three (gt). A sentence of three months and some days is above three; the grid counts whole months, and the two endpoints meet at three.
* reading: The outcome of čl. 52 stands in its lead-in: 'Državnom službeniku prestaje radni odnos u organu državne službe u sljedećim slučajevima'.
* not modelled (unsupported): čl. 56 st. 3 tač. h, "neopravdan izostanak sa posla dva dana uzastopno ili tri dana tokom jednog mjeseca": two measures (consecutive days, days within a month), one rule: nothing to compare it with on this grid.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskZds52

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o državnoj službi u Unsko-sanskom kantonu (Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- what happens to the employment. -/
inductive Outcome where
  /-- prestaje radni odnos -/
  | prestaje
  /-- prava iz radnog odnosa miruju -/
  | miruje
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne zatvora (mjeseci)", unit := "mjesec" }]

/-- čl. 52 tač. j, its own conditions: "danom stupanja na izdržavanje kazne zatvora u trajanju dužem od tri mjeseca" -/
def c52_j : FRule Features Outcome :=
  ⟨"čl. 52 tač. j", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "mjesec"))⟩], Outcome.prestaje⟩
def g52_j : FRule Features Outcome := c52_j
/-- čl. 64 st. 1, its own conditions: "Državnom službeniku koji izdržava kaznu zatvora do tri mjeseca, za vrijeme trajanja izdržavanja kazne zatvora, prava iz radnog odnosa miruju." -/
def c64_1 : FRule Features Outcome :=
  ⟨"čl. 64 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "mjesec"))⟩], Outcome.miruje⟩
def g64_1 : FRule Features Outcome := c64_1

def rules : List (FRule Features Outcome) :=
  [g52_j, g64_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every prison sentence a civil servant serves: čl. 64 is titled 'Mirovanje prava iz radnog odnosa za vrijeme izdržavanja kazne zatvora', čl. 52 tač. j names the longer sentences. -/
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

theorem text_reach_c52_j : Text.g52_j.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g52_j.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c64_1 : Text.g64_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g64_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskZds52
