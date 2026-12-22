import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhZpnps19

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-zpnps-19.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZZH Zakon o plaćama i naknadama policijskih službenika čl. 19: severance of a police officer dismissed as surplus, by pensionable service and by pensionable service as a police officer.

* act: Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke, Narodne novine Županije Zapadnohercegovačke 14/26; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: the Government's bill of May 2026 as held in corpus/ (three amendments the Assembly adopted were not read; čl. 19 not read in the gazette).
* situation: The severance of one police officer dismissed as surplus (čl. 19 st. 1), by the officer's whole pensionable service and the part of it completed as a police officer, in completed years.
* measures: mirovinski staž (godina; čl. 19 st. 1: "U slučaju otpusta zbog viška policijskih službenika sukladno zakonu, otpušteni policijski službenik koji ima do 15 godina mirovinskog staža ima pravo na otpremninu koja odgovara iznosu plaće što je primio u vrijeme kada je proglašen viškom, obračunate za razdoblje od pet mjeseci."); mirovinski staž u svojstvu policijskog službenika (godina; čl. 19 st. 2: "Otpremnina iz stavka (1) ovoga članka iznosi 10 mjesečnih plaća za policijske službenike koji imaju preko 15 godina mirovinskog staža u svojstvu policijskih službenika.").
* gap domain: every police officer dismissed as surplus: st. 1 opens with that case and čl. 13 gives the right to the allowances of čl. 14 to 29 (čl. 19 st. 1: "U slučaju otpusta zbog viška policijskih službenika sukladno zakonu, otpušteni policijski službenik koji ima do 15 godina mirovinskog staža ima pravo na otpremninu koja odgovara iznosu plaće što je primio u vrijeme kada je proglašen viškom, obračunate za razdoblje od pet mjeseci.").
* reading: 'do 15 godina' is at most 15 (le); 'preko 15 godina' is above 15 (gt): at exactly 15 years only st. 1 applies.
* reading: st. 1 counts 'mirovinski staž' without qualification, st. 2 'mirovinski staž u svojstvu policijskih službenika': two measures. Service completed as a police officer is part of the whole pensionable service, so an officer with more than 15 years of the second has more than 15 of the first; the grid takes no constraint between measures, so the rule of st. 2 states both. For every possible officer this is the condition of st. 2 itself; it only leaves out points no officer can be at (more service as a police officer than in all).
* reading: The gap points (more than 15 years of pensionable service, at most 15 of them as a police officer) are outcomes čl. 19 does not give. The act is not alone: ZPS čl. 97 applies the labour laws where the ZPS does not provide otherwise, and FBiH Zakon o radu čl. 111 gives severance after two years of service; so the raw gap is a lead, not a finding (documentation/leads/mh-804-zzh-police-pay.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhZpnps19

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 14/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }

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

def measures : List Measure := [{ name := "mirovinski staž", unit := "godina" }, { name := "mirovinski staž u svojstvu policijskog službenika", unit := "godina" }]

/-- čl. 19 st. 1, its own conditions: "U slučaju otpusta zbog viška policijskih službenika sukladno zakonu, otpušteni policijski službenik koji ima do 15 godina mirovinskog staža ima pravo na otpremninu koja odgovara iznosu plaće što je primio u vrijeme kada je proglašen viškom, obračunate za razdoblje od pet mjeseci." -/
def c19_1 : FRule Features Outcome :=
  ⟨"čl. 19 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 15 "godina"))⟩], Outcome.m5⟩
def g19_1 : FRule Features Outcome := c19_1
/-- čl. 19 st. 2, its own conditions: "Otpremnina iz stavka (1) ovoga članka iznosi 10 mjesečnih plaća za policijske službenike koji imaju preko 15 godina mirovinskog staža u svojstvu policijskih službenika." -/
def c19_2 : FRule Features Outcome :=
  ⟨"čl. 19 st. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 15 "godina")) (.atom (.cmp 1 .gt 15 "godina")))⟩], Outcome.m10⟩
def g19_2 : FRule Features Outcome := c19_2

def rules : List (FRule Features Outcome) :=
  [g19_1, g19_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every police officer dismissed as surplus: st. 1 opens with that case and čl. 13 gives the right to the allowances of čl. 14 to 29. -/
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

theorem text_reach_c19_1 : Text.g19_1.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_1.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_2 : Text.g19_2.Holds a0 (Logic.vecFun [16, 16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_2.cond a0) = .found [[16, 16]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZzhZpnps19
