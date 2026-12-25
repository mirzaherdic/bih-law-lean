import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkKup52

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-kup-52.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK police collective agreement 2/26 čl. 52 st. 1: severance of a police officer declared surplus, by years of insurance service.

* act: Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona Goražde 2/26; jurisdiction `canton-bosansko-podrinjski`, rank `bylaw`;
  version: 2/26, not amended to 15/26; transcribed from page images.
* situation: The severance of one BPK police officer whose employment ends because of surplus (čl. 52 st. 1), by years of pension insurance service.
* measures: penzijski staž osiguranja (godina; čl. 52 st. 1 tač. a: "Za penzijski staž osiguranja do 15 godina").
* gap domain: every police officer whose employment ends because of surplus (čl. 52 st. 1: "Policijski službenik kojem prestaje radni odnos zbog prekobrojnosti ima pravo na otpremninu").
* reading: 'do 15 godina' is at most 15 (le). 'preko 15 godina i više' is above 15 (gt): 'i više' only repeats 'preko'. Read as 'at least 15' the two items would share exactly 15 years.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkKup52

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 2/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw, act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of net salaries of severance čl. 52 st. 1 gives. -/
inductive Outcome where
  /-- 6 -/
  | m6
  /-- 12 -/
  | m12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "penzijski staž osiguranja", unit := "godina" }]

/-- čl. 52 st. 1 tač. a, its own conditions: "Za penzijski staž osiguranja do 15 godina, naknada iznosi 6 neto plaća policijskog službenika" -/
def c52_1_a : FRule Features Outcome :=
  ⟨"čl. 52 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 15 "godina"))⟩], Outcome.m6⟩
def g52_1_a : FRule Features Outcome := c52_1_a
/-- čl. 52 st. 1 tač. b, its own conditions: "Za penzijski staž osiguranja preko 15 godina i više naknada iznosi 12 neto plaća policijskog službenika" -/
def c52_1_b : FRule Features Outcome :=
  ⟨"čl. 52 st. 1 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .gt 15 "godina"))⟩], Outcome.m12⟩
def g52_1_b : FRule Features Outcome := c52_1_b

def rules : List (FRule Features Outcome) :=
  [g52_1_a, g52_1_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every police officer whose employment ends because of surplus. -/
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

theorem text_reach_c52_1_a : Text.g52_1_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g52_1_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c52_1_b : Text.g52_1_b.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g52_1_b.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BpkKup52
