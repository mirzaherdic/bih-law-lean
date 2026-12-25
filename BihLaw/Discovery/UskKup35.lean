import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskKup35

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-kup-35.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK collective agreement for the police čl. 35: severance of a police officer dismissed as surplus, by years of insurance.

* act: Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 13/24; jurisdiction `canton-unsko-sanski`, rank `bylaw`;
  version: 13/24 as published.
* situation: The severance of one police officer dismissed as surplus (čl. 35), by years of insurance.
* measures: staž osiguranja (godina; čl. 35 tač. a: "ukoliko ima do 15 godina staža osiguranja").
* gap domain: every police officer dismissed as surplus: the lead-in of čl. 35 (čl. 35: "U slučaju prekobrojnosti, otpušteni policijski službenik ima pravo na naknadu:").
* reading: 'do 15 godina' is at most 15 (le); 'preko 15 godina' is above 15 (gt): at exactly 15 years only tač. a applies.
* reading: The law's bands (27/24 čl. 92: 6, 9, 12 salaries by 'radni staž') are another act and another measure; the comparison is in documentation/leads/mh-1817-usk-police-pay-acts.md.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskKup35

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 13/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of monthly salaries of severance čl. 35 gives. -/
inductive Outcome where
  /-- pet -/
  | m5
  /-- deset -/
  | m10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "staž osiguranja", unit := "godina" }]

/-- čl. 35 tač. a, its own conditions: "ukoliko ima do 15 godina staža osiguranja, ima pravo na otpremninu koja odgovara iznosu plaće koju je primao kada je proglašen viškom obračunate za period od pet mjeseci" -/
def c35_a : FRule Features Outcome :=
  ⟨"čl. 35 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 15 "godina"))⟩], Outcome.m5⟩
def g35_a : FRule Features Outcome := c35_a
/-- čl. 35 tač. b, its own conditions: "ukoliko ima preko 15 godina staža osiguranja, ima pravo na otpremninu koja odgovara iznosu njegovih deset mjesečnih plaća" -/
def c35_b : FRule Features Outcome :=
  ⟨"čl. 35 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .gt 15 "godina"))⟩], Outcome.m10⟩
def g35_b : FRule Features Outcome := c35_b

def rules : List (FRule Features Outcome) :=
  [g35_a, g35_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every police officer dismissed as surplus: the lead-in of čl. 35. -/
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

theorem text_reach_c35_a : Text.g35_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c35_b : Text.g35_b.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_b.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskKup35
