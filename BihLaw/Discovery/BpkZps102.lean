import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZps102

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zps-102.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Zakon o policijskim službenicima čl. 102: which rules give a police officer's pay during sick leave, by its length.

* act: Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 13/19 with the correction 7/20 and the amending law 11/21 applied.
* situation: A sick leave of a police officer, by its length in days.
* measures: trajanje bolovanja (dana) (dan; čl. 102 st. 1: "bolovanja do 42 dana").
* gap domain: every sick leave: the two paragraphs share it out by its length (čl. 102 st. 2: "Naknadu plaće za bolovanje preko 42 dana").
* reading: Calendar days: 'do 42 dana' is up to and including 42, 'preko 42 dana' above 42.
* reading: St. 1 also covers annual and paid leave; only sick leave is compared, because st. 2 speaks of nothing else.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZps102

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the rule that sets the compensation. -/
inductive Outcome where
  /-- u visini neto plaće ostvarene u prethodnom mjesecu -/
  | lastPay
  /-- prema propisima Kantona -/
  | cantonRules
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje bolovanja (dana)", unit := "dan" }]

/-- čl. 102 st. 1, its own conditions: "Policijski službenik ima pravo na naknadu plaće, zajedno sa posebnim dodatkom iz člana 99. ovog Zakona i za vrijeme godišnjeg odmora, plaćenog odsustva i bolovanja do 42 dana u visini neto plaće ostvarene u prethodnom mjesecu." -/
def c102_1 : FRule Features Outcome :=
  ⟨"čl. 102 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 42 "dan"))⟩], Outcome.lastPay⟩
def g102_1 : FRule Features Outcome := c102_1
/-- čl. 102 st. 2, its own conditions: "Naknadu plaće za bolovanje preko 42 dana policijski službenik ostvaruje prema propisima Kantona kojim se uređuje naknada za ovo bolovanje i drugim propisima kojima se reguliše naknada plaća policijskog službenika." -/
def c102_2 : FRule Features Outcome :=
  ⟨"čl. 102 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 42 "dan"))⟩], Outcome.cantonRules⟩
def g102_2 : FRule Features Outcome := c102_2

def rules : List (FRule Features Outcome) :=
  [g102_1, g102_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sick leave: the two paragraphs share it out by its length. -/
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

theorem text_reach_c102_1 : Text.g102_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g102_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c102_2 : Text.g102_2.Holds a0 (Logic.vecFun [43]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g102_2.cond a0) = .found [[43]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BpkZps102
