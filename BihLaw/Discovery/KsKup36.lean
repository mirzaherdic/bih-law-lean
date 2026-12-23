import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsKup36

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-kup-36.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS collective agreement for the police čl. 36: severance of a police officer whose employment ends as surplus, by years of insurance.

* act: Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo, Službene novine Kantona Sarajevo 13/26; jurisdiction `canton-sarajevo`, rank `bylaw`;
  version: 13/26 as published.
* situation: The severance of one police officer whose employment ends as surplus (čl. 36, čl. 20 st. 1 a and b), by completed years of insurance.
* measures: staž osiguranja (godina; čl. 36 tač. a: "ukoliko ima do 15 godina staža osiguranja, ima pravo na otpremninu koja odgovara iznosu plate koju je primao kada je proglašen prekobrojnim, uvećanu pet puta i").
* gap domain: every police officer whose employment ends as surplus under čl. 20 st. 1 a) and b): the lead-in of čl. 36 (čl. 36: "U slučaju prekobrojnosti iz člana 20. stav (1) tačke a) i b) Kolektivnog ugovora, policijski službenik kojem prestaje radni odnos po ovom osnovu ima pravo na naknadu:").
* reading: 'do 15 godina' is at most 15 (le); 'preko 15 godina' is above 15 (gt): at exactly 15 years only tač. a applies.
* reading: The law's bands (25/06 čl. 92: 6, 9, 12 salaries by 'radni staž') are another act and another measure; the comparison is in documentation/leads/mh-1053-ks-police-agreement.md.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsKup36

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw, act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 13/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of monthly salaries of severance čl. 19 gives. -/
inductive Outcome where
  /-- pet -/
  | m5
  /-- 10 -/
  | m10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "staž osiguranja", unit := "godina" }]

/-- čl. 36 tač. a, its own conditions: "ukoliko ima do 15 godina staža osiguranja, ima pravo na otpremninu koja odgovara iznosu plate koju je primao kada je proglašen prekobrojnim, uvećanu pet puta i" -/
def c36_a : FRule Features Outcome :=
  ⟨"čl. 36 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 15 "godina"))⟩], Outcome.m5⟩
def g36_a : FRule Features Outcome := c36_a
/-- čl. 36 tač. b, its own conditions: "ukoliko ima preko 15 godina staža osiguranja, ima pravo na otpremninu koja odgovara iznosu plate koju je primao kada je proglašen prekobrojnim uvećanu 10 puta" -/
def c36_b : FRule Features Outcome :=
  ⟨"čl. 36 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .gt 15 "godina"))⟩], Outcome.m10⟩
def g36_b : FRule Features Outcome := c36_b

def rules : List (FRule Features Outcome) :=
  [g36_a, g36_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every police officer whose employment ends as surplus under čl. 20 st. 1 a) and b): the lead-in of čl. 36. -/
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

theorem text_reach_c36_a : Text.g36_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c36_b : Text.g36_b.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_b.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsKup36
