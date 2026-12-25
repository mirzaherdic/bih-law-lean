import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StatePrekrsaji22

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-prekrsaji-22.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o prekršajima čl. 22 st. 1: limitation period for prosecuting a misdemeanour.

* act: Zakon o prekršajima, Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20; jurisdiction `state`, rank `law`;
  version: unofficial consolidated text (Parliamentary Assembly, March 2021); čl. 22 is as in 41/07.
* situation: A misdemeanour laid down by a law or other regulation of BiH, by the fine prescribed for it, where no law has set a longer period under st. 2.
* measures: propisana novčana kazna (KM; čl. 22 st. 1 tač. a: "za prekršaje za koje je propisana novčana kazna u iznosu do 3.000,00 KM").
* gap domain: every misdemeanour laid down by a law or other regulation of BiH, whatever the fine (čl. 22 st. 1: "Za prekršaj propisan zakonom ili drugim propisom Bosne i Hercegovine prekršajno gonjenje ne može se preduzeti kada od izvršenja prekršaja protekne:").
* reading: Amounts in whole KM; 'do 3.000,00 KM' inclusive, 'većem od 3.000,00 KM' strict.
* reading: For a fine prescribed as a range the measure is read as its upper end; the article does not say which end counts. Every amount has a period either way.
* reading: The time runs from the day of the misdemeanour; interruption and the double period (čl. 25 st. 3) are not modelled.
* not modelled (unsupported): čl. 22 st. 2, "Zakonom se mogu za određene prekršaje u oblasti poreza, carina, finansija, rada i zaštite na radu odrediti duži rokovi od rokova iz stava (1) ovog člana, ali ne duži od tri godine.": a limit on the period another law may set, not a period for a misdemeanour; compared with the other state laws by reading.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StatePrekrsaji22

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima (Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the time after which prosecution can no longer be undertaken. -/
inductive Outcome where
  /-- jedna godina -/
  | jedna
  /-- dvije godine -/
  | dvije
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "propisana novčana kazna", unit := "KM" }]

/-- čl. 22 st. 1 tač. a, its own conditions: "za prekršaje za koje je propisana novčana kazna u iznosu do 3.000,00 KM kad protekne jedna godina od dana kada je prekršaj izvršen" -/
def c22_1_a : FRule Features Outcome :=
  ⟨"čl. 22 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 3000 "KM"))⟩], Outcome.jedna⟩
def g22_1_a : FRule Features Outcome := c22_1_a
/-- čl. 22 st. 1 tač. b, its own conditions: "za prekršaje za koje je propisana novčana kazna u iznosu većem od 3.000,00 KM kad proteknu dvije godine od dana kada je prekršaj izvršen" -/
def c22_1_b : FRule Features Outcome :=
  ⟨"čl. 22 st. 1 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .gt 3000 "KM"))⟩], Outcome.dvije⟩
def g22_1_b : FRule Features Outcome := c22_1_b

def rules : List (FRule Features Outcome) :=
  [g22_1_a, g22_1_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every misdemeanour laid down by a law or other regulation of BiH, whatever the fine. -/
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

theorem text_reach_c22_1_a : Text.g22_1_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_1_b : Text.g22_1_b.Holds a0 (Logic.vecFun [3001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1_b.cond a0) = .found [[3001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.StatePrekrsaji22
