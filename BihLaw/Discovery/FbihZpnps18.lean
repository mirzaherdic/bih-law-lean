import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZpnps18

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zpnps-18.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o plaćama i naknadama policijskih službenika čl. 18: severance of a police officer dismissed as surplus, by pensionable service and by pensionable service as a police officer.

* act: Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine, Službene novine Federacije BiH 45/10; jurisdiction `fbih`, rank `law`;
  version: 45/10, never amended.
* situation: The severance of one police officer dismissed as surplus (čl. 18 st. 1), by the officer's whole pensionable service and the part of it completed as a police officer, in completed years.
* measures: penzijski staž (godina; čl. 18 st. 1: "U slučaju otpusta zbog viška policijskih službenika u skladu sa zakonom, otpušteni policijski službenik koji ima do 15 godina penzijskog staža ima pravo na otpremninu koja odgovara iznosu plaće koju je primio u vrijeme kada je proglašen viškom, obračunate za period od pet mjeseci."); penzijski staž kao policijski službenik (godina; čl. 18 st. 2: "Otpremnina iz stava 1. ovog člana iznosi 10 mjesečnih plaća za policijske službenike koji imaju preko 15 godina penzijskog staža kao policijski službenici.").
* gap domain: every police officer dismissed as surplus: st. 1 opens with that case and čl. 13 gives the right to the allowances of čl. 14 to 28 (čl. 18 st. 1: "U slučaju otpusta zbog viška policijskih službenika u skladu sa zakonom, otpušteni policijski službenik koji ima do 15 godina penzijskog staža ima pravo na otpremninu koja odgovara iznosu plaće koju je primio u vrijeme kada je proglašen viškom, obračunate za period od pet mjeseci.").
* reading: 'do 15 godina' is at most 15 (le); 'preko 15 godina' is above 15 (gt): at exactly 15 years only st. 1 applies.
* reading: st. 1 counts 'penzijski staž' without qualification, st. 2 'penzijski staž kao policijski službenici': two measures. Service completed as a police officer is part of the whole pensionable service, so an officer with more than 15 years of the second has more than 15 of the first; the grid takes no constraint between measures, so the rule of st. 2 states both. For every possible officer this is the condition of st. 2 itself; it only leaves out points no officer can be at.
* reading: The gap points (more than 15 years of pensionable service, at most 15 of them as a police officer) are outcomes čl. 18 does not give. The act is not alone: čl. 97 of the FBiH Zakon o policijskim službenicima applies the Zakon o radu where nothing else is provided, and its čl. 111 gives severance after two years of uninterrupted work; so the raw gap is a lead, not a finding (documentation/leads/mh-975-fbih-police-pay.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZpnps18

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of monthly salaries of severance čl. 18 gives. -/
inductive Outcome where
  /-- pet -/
  | m5
  /-- 10 -/
  | m10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "penzijski staž", unit := "godina" }, { name := "penzijski staž kao policijski službenik", unit := "godina" }]

/-- čl. 18 st. 1, its own conditions: "U slučaju otpusta zbog viška policijskih službenika u skladu sa zakonom, otpušteni policijski službenik koji ima do 15 godina penzijskog staža ima pravo na otpremninu koja odgovara iznosu plaće koju je primio u vrijeme kada je proglašen viškom, obračunate za period od pet mjeseci." -/
def c18_1 : FRule Features Outcome :=
  ⟨"čl. 18 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 15 "godina"))⟩], Outcome.m5⟩
def g18_1 : FRule Features Outcome := c18_1
/-- čl. 18 st. 2, its own conditions: "Otpremnina iz stava 1. ovog člana iznosi 10 mjesečnih plaća za policijske službenike koji imaju preko 15 godina penzijskog staža kao policijski službenici." -/
def c18_2 : FRule Features Outcome :=
  ⟨"čl. 18 st. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 15 "godina")) (.atom (.cmp 1 .gt 15 "godina")))⟩], Outcome.m10⟩
def g18_2 : FRule Features Outcome := c18_2

def rules : List (FRule Features Outcome) :=
  [g18_1, g18_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every police officer dismissed as surplus: st. 1 opens with that case and čl. 13 gives the right to the allowances of čl. 14 to 28. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[16, 0]] := by decide

theorem text_reach_c18_1 : Text.g18_1.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_1.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2 : Text.g18_2.Holds a0 (Logic.vecFun [16, 16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2.cond a0) = .found [[16, 16]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZpnps18
