import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoSzzr45

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-szzr-45.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o sigurnosti i zaštiti zdravlja radnika na radu čl. 45 st. 1: least number of workers' representatives for safety, by the number of workers.

* act: Zakon o sigurnosti i zaštiti zdravlja radnika na radu, Službeni glasnik Brčko distrikta BiH 20/13, 7/21; jurisdiction `brcko`, rank `law`;
  version: 20/13 with 7/21 applied.
* situation: One employer in the Brčko District, by the number of workers it employs.
* measures: broj zaposlenih kod poslodavca (radnik; čl. 45 st. 1 tač. a: "jedan predstavnik radnika kod poslodavca koji zapošljava od 21 do 100 radnika").
* gap domain: every employer with at least 21 workers, where the first band begins; for fewer workers the article sets no number and čl. 44 still lets the workers elect a representative, which is not a gap (čl. 45 st. 1: "Broj predstavnika radnika zavisi od broja zaposlenih kod poslodavca i to najmanje").
* reading: 'od 21 do 100' takes both ends in, 'više od 500' is above 500.
* reading: The numbers are the least number of each band ('najmanje'); they are compared as different values, although three representatives also satisfy a lower minimum.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoSzzr45

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o sigurnosti i zaštiti zdravlja radnika na radu (Službeni glasnik Brčko distrikta BiH 20/13, 7/21). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sigurnosti i zaštiti zdravlja radnika na radu",
    gazette := "Službeni glasnik Brčko distrikta BiH 20/13, 7/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the least number of workers' representatives. -/
inductive Outcome where
  /-- jedan predstavnik -/
  | one
  /-- dva predstavnika -/
  | two
  /-- tri predstavnika -/
  | three
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj zaposlenih kod poslodavca", unit := "radnik" }]

/-- čl. 45 st. 1 tač. a, its own conditions: "jedan predstavnik radnika kod poslodavca koji zapošljava od 21 do 100 radnika" -/
def c45_1_a : FRule Features Outcome :=
  ⟨"čl. 45 st. 1 tač. a", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 21 "radnik")) (.atom (.cmp 0 .le 100 "radnik")))⟩], Outcome.one⟩
def g45_1_a : FRule Features Outcome := c45_1_a
/-- čl. 45 st. 1 tač. b, its own conditions: "dva predstavnika radnika kod poslodavca koji zapošljava od 101 do 500 radnika" -/
def c45_1_b : FRule Features Outcome :=
  ⟨"čl. 45 st. 1 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 101 "radnik")) (.atom (.cmp 0 .le 500 "radnik")))⟩], Outcome.two⟩
def g45_1_b : FRule Features Outcome := c45_1_b
/-- čl. 45 st. 1 tač. c, its own conditions: "tri predstavnika kod poslodavca koji zapošljava više od 500 radnika" -/
def c45_1_c : FRule Features Outcome :=
  ⟨"čl. 45 st. 1 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 500 "radnik"))⟩], Outcome.three⟩
def g45_1_c : FRule Features Outcome := c45_1_c

def rules : List (FRule Features Outcome) :=
  [g45_1_a, g45_1_b, g45_1_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every employer with at least 21 workers, where the first band begins; for fewer workers the article sets no number and čl. 44 still lets the workers elect a representative, which is not a gap. -/
def domain : Condition := (.atom (.cmp 0 .ge 21 "radnik"))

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

theorem text_reach_c45_1_a : Text.g45_1_a.Holds a0 (Logic.vecFun [21]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g45_1_a.cond a0) = .found [[21]] by decide)
    (List.Mem.head _)

theorem text_reach_c45_1_b : Text.g45_1_b.Holds a0 (Logic.vecFun [101]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g45_1_b.cond a0) = .found [[101]] by decide)
    (List.Mem.head _)

theorem text_reach_c45_1_c : Text.g45_1_c.Holds a0 (Logic.vecFun [501]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g45_1_c.cond a0) = .found [[501]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BrckoSzzr45
