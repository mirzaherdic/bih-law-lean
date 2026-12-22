import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZpnps20

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zpnps-20.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o plaćama i naknadama policijskih službenika čl. 20: severance of a police officer dismissed as surplus, by insurance service and by insurance service as a police officer.

* act: Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona, Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 16/22 with 8/26 applied (corpus/, MH-737).
* situation: The severance of one police officer whose employment ends because of surplus (čl. 20 st. 1), by the officer's whole insurance service and the part of it completed as a police officer, in completed years.
* measures: staž osiguranja (godina; čl. 20 st. 1: "U slučaju da do prestanka radnog odnosa policijskog službenika dolazi zbog prekobrojnosti, takav policijski službenik koji ima do 15 godina staža osiguranja ima pravo na otpremninu koja odgovara iznosu plaće koju je primio u vrijeme kada je proglašen prekobrojnim, uvećane devet puta."); staž osiguranja kao policijski službenik (godina; čl. 20 st. 2: "Otpremnina iz stava (1) ovog člana iznosi 12 mjesečnih plaća za policijske službenike koji imaju preko 15 godina staža osiguranja kao policijski službenici.").
* gap domain: every police officer whose employment ends because of surplus: st. 1 opens with that case (čl. 20 st. 1: "U slučaju da do prestanka radnog odnosa policijskog službenika dolazi zbog prekobrojnosti, takav policijski službenik koji ima do 15 godina staža osiguranja ima pravo na otpremninu koja odgovara iznosu plaće koju je primio u vrijeme kada je proglašen prekobrojnim, uvećane devet puta.").
* reading: 'do 15 godina' is at most 15 (le); 'preko 15 godina' is above 15 (gt): at exactly 15 years only st. 1 applies.
* reading: st. 1 counts 'staž osiguranja' without qualification, st. 2 'staž osiguranja kao policijski službenici': two measures. Service as a police officer is part of the whole service, so an officer with more than 15 years of the second has more than 15 of the first; the grid takes no constraint between measures, so the rule of st. 2 states both, which only leaves out points no officer can be at.
* reading: The gap points (more than 15 years of insurance service, at most 15 of them as a police officer) are outcomes čl. 20 does not give. They are not outcomes the legal order leaves open: ZPS čl. 98 st. 3 gives 12 salaries above 15 years of 'radni staž' and is ended by čl. 36 tač. a only where the pay law regulates the matter differently, and otherwise ZPS čl. 103 applies FBiH Zakon o radu čl. 111. The raw gap is a lead, not a finding (documentation/leads/mh-839-tk-police-pay.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZpnps20

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona (Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of monthly salaries of severance čl. 20 gives. -/
inductive Outcome where
  /-- devet -/
  | m9
  /-- 12 -/
  | m12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "staž osiguranja", unit := "godina" }, { name := "staž osiguranja kao policijski službenik", unit := "godina" }]

/-- čl. 20 st. 1, its own conditions: "U slučaju da do prestanka radnog odnosa policijskog službenika dolazi zbog prekobrojnosti, takav policijski službenik koji ima do 15 godina staža osiguranja ima pravo na otpremninu koja odgovara iznosu plaće koju je primio u vrijeme kada je proglašen prekobrojnim, uvećane devet puta." -/
def c20_1 : FRule Features Outcome :=
  ⟨"čl. 20 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 15 "godina"))⟩], Outcome.m9⟩
def g20_1 : FRule Features Outcome := c20_1
/-- čl. 20 st. 2, its own conditions: "Otpremnina iz stava (1) ovog člana iznosi 12 mjesečnih plaća za policijske službenike koji imaju preko 15 godina staža osiguranja kao policijski službenici." -/
def c20_2 : FRule Features Outcome :=
  ⟨"čl. 20 st. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 15 "godina")) (.atom (.cmp 1 .gt 15 "godina")))⟩], Outcome.m12⟩
def g20_2 : FRule Features Outcome := c20_2

def rules : List (FRule Features Outcome) :=
  [g20_1, g20_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every police officer whose employment ends because of surplus: st. 1 opens with that case. -/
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

theorem text_reach_c20_1 : Text.g20_1.Holds a0 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_1.cond a0) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_2 : Text.g20_2.Holds a0 (Logic.vecFun [16, 16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_2.cond a0) = .found [[16, 16]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.TkZpnps20
