import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Iz59

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/iz-5-9.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Izborni zakon BiH čl. 5.9 st. 3: who decides on prolonging the voting after an interruption, by its length.

* act: Izborni zakon Bosne i Hercegovine, Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24; jurisdiction `state`, rank `law`;
  version: technical consolidated text of May 2024 (parlament.ba; corpus/, MH-2330).
* situation: An interruption of the voting at a polling station (disorder or a technical fault), by its length in hours.
* measures: trajanje prekida glasanja (sati) (sat; čl. 5.9 st. 3: "Ako je prekid trajao duže od tri (3) sata").
* gap domain: an interruption of an hour or more; st. 3 speaks of every interruption for disorder or a technical fault (čl. 5.9 st. 3: "Ako је glasanje prekinuto zbog narušavanja javnog reda ili zbog tehničke neispravnosti izborne tehnologije").
* reading: Length in whole hours. 'kraće od tri sata' is lt, 'duže od tri (3) sata' is gt; an interruption of exactly three hours is under neither. That hole is one point of the scale and is not a candidate (compare the fening holes of ZJN čl. 108 st. 1); st. 4 gives the same length of a late opening to the shorter case ('do tri (3) sata ili kraće').
* not modelled (unsupported): čl. 5.9 st. 4, "Ako biračko mjesto nije otvoreno na vrijeme, a kašnjenje je trajalo do tri (3) sata ili kraće, glasanje na tom biračkom mjestu može se produžiti za vremenski period u dužini trajanja kašnjenja.": another case (a polling station opened late), with the same two outcomes; its two sentences divide the scale without a hole.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Iz59

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Izborni zakon Bosne i Hercegovine (Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- who decides on prolonging the voting. -/
inductive Outcome where
  /-- odlučuje predsjednik biračkog odbora -/
  | predsjednik
  /-- odlučuje općinska izborna komisija -/
  | komisija
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje prekida glasanja (sati)", unit := "sat" }]

/-- čl. 5.9 st. 3 sentence 1, its own conditions: "Ako је glasanje prekinuto zbog narušavanja javnog reda ili zbog tehničke neispravnosti izborne tehnologije kraće od tri sata, glasanje će se produžiti za period u dužini trajanja tog prekida, o čemu odlučuje predsjednik biračkog odbora." -/
def c5d9_3_s1 : FRule Features Outcome :=
  ⟨"čl. 5.9 st. 3 sentence 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 3 "sat"))⟩], Outcome.predsjednik⟩
def g5d9_3_s1 : FRule Features Outcome := c5d9_3_s1
/-- čl. 5.9 st. 3 sentence 2, its own conditions: "Ako je prekid trajao duže od tri (3) sata, o dužini perioda za koji se glasanje produžava odlučuje općinska izborna komisija." -/
def c5d9_3_s2 : FRule Features Outcome :=
  ⟨"čl. 5.9 st. 3 sentence 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "sat"))⟩], Outcome.komisija⟩
def g5d9_3_s2 : FRule Features Outcome := c5d9_3_s2

def rules : List (FRule Features Outcome) :=
  [g5d9_3_s1, g5d9_3_s2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: an interruption of an hour or more; st. 3 speaks of every interruption for disorder or a technical fault. -/
def domain : Condition := (.atom (.cmp 0 .ge 1 "sat"))

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[3]] := by decide

theorem text_reach_c5d9_3_s1 : Text.g5d9_3_s1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d9_3_s1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d9_3_s2 : Text.g5d9_3_s2.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d9_3_s2.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.Iz59
