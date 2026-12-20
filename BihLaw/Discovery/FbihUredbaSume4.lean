import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUredbaSume4

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uredba-sume-4.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Uredba o šumama čl. 4 st. 2 and čl. 58 st. 2: the body that consents to a state forest user's annual management plan, by whether the user has a valid forest management plan.

* act: Uredba o šumama, Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11; jurisdiction `fbih`, rank `bylaw`;
  version: 83/09 with 26/10, 38/10 and 60/11 applied by amend.py (corpus/; 60/11 čl. 1 replaced čl. 4 st. 2).
* situation: The annual forest management plan a user of state forests (korisnik šuma) submits for the next year.
* measures: .
* feature `validPlan` (yes/no): the forest user has a valid forest management plan (važeća šumskoprivredna osnova) (čl. 4 st. 2: "za šumskoprivredna društva koja imaju važeću šumskoprivrednu osnovu").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every annual management plan a state forest user must submit: čl. 4 st. 2 makes the user submit it by 30.11. for the next year and names the consenting body for users with and without a valid forest management plan (čl. 4 st. 2: "Saglasnost, na godišnji plan gospodarenja šumama, koji je korisnik šuma dužan dostaviti nakasnije do 30.11. tekuće za narednu godinu").
* reading: One plan has one consenting body: two different bodies for one plan clash (Outcomes.exact).
* reading: čl. 58 st. 2 governs state forests in areas for which no forest management plan exists until the cantonal ministry adopts one (st. 1); such a user has no valid plan, so the rule is read with validPlan = false. It sends the plan to the Federal Ministry 'u svrhu izdavanja saglasnosti', read as the Ministry's consent.
* reading: Sentence 2 of čl. 4 st. 2 (60/11) speaks of 'preduzeća', sentence 1 of 'šumskoprivredna društva'; both are read as the forest users of the paragraph's first words ('korisnik šuma').
* not modelled (unsupported): čl. 4 st. 2, "uz prethodno pribavljenu saglasnost Federalne uprave za šumarstvo": the Federal Administration's prior consent to the Ministry's consent: a step before the outcome, not a second consenting body for the plan.
* not modelled (unsupported): čl. 58 st. 4, "kantonalna uprava izrađuje godišnje planove sječa i dostavlja ih do 30. novembra tekuće godine za narednu godinu kantonalnom ministarstvu u svrhu izdavanja saglasnosti": annual felling plans for private forests made by the cantonal administration: another plan and another author, outside the situation (a state forest user's annual management plan).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUredbaSume4

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Uredba o šumama (Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o šumama",
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the forest user has a valid forest management plan (važeća šumskoprivredna osnova) (čl. 4 st. 2: "za šumskoprivredna društva koja imaju važeću šumskoprivrednu osnovu") -/
  validPlan : Bool
  deriving DecidableEq, Repr

/-- validPlan = false -/
def a0 : Features := ⟨false⟩
/-- validPlan = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the body that gives consent to the annual management plan. -/
inductive Outcome where
  /-- Federalna uprava za šumarstvo -/
  | fedUprava
  /-- Federalno ministarstvo -/
  | fedMinistarstvo
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4 st. 2 sentence 1, its own conditions: "daje Federalna uprava za šumarstvo u roku od 30 dana od dana prijema plana za šumskoprivredna društva koja imaju važeću šumskoprivrednu osnovu" -/
def c4_2_s1 : FRule Features Outcome :=
  ⟨"čl. 4 st. 2 sentence 1", [⟨fun f => decide (f.validPlan = true), .always⟩], Outcome.fedUprava⟩
def g4_2_s1 : FRule Features Outcome := c4_2_s1
/-- čl. 4 st. 2 sentence 2, its own conditions: "Za preduzeća koja nemaju važeću šumskoprivrednu osnovu saglasnost daje Federalno ministarstvo poljoprivrede, vodoprivrede i šumarstva" -/
def c4_2_s2 : FRule Features Outcome :=
  ⟨"čl. 4 st. 2 sentence 2", [⟨fun f => decide (f.validPlan = false), .always⟩], Outcome.fedMinistarstvo⟩
def g4_2_s2 : FRule Features Outcome := c4_2_s2
/-- čl. 58 st. 2, its own conditions: "Do donošenja šumsko privrednih osnova iz stava 1. ovog člana državnim šumama u granicama ovih šumsko privrednih područja gospodarit će se na osnovu godišnjeg plana gospodarenja šumama. Korisnik šuma je dužan godišnji plan gospodarenja šumama za narednu godinu dostaviti Federalnom ministarstvu najkasnije do 30. novembra tekuće godine u svrhu izdavanja saglasnosti." -/
def c58_2 : FRule Features Outcome :=
  ⟨"čl. 58 st. 2", [⟨fun f => decide (f.validPlan = false), .always⟩], Outcome.fedMinistarstvo⟩
def g58_2 : FRule Features Outcome := c58_2

def rules : List (FRule Features Outcome) :=
  [g4_2_s1, g4_2_s2, g58_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every annual management plan a state forest user must submit: čl. 4 st. 2 makes the user submit it by 30.11. for the next year and names the consenting body for users with and without a valid forest management plan. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c4_2_s1 : Text.g4_2_s1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_2_s1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4_2_s2 : Text.g4_2_s2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_2_s2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c58_2 : Text.g58_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g58_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUredbaSume4
