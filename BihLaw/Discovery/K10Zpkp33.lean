import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Zpkp33

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-zpkp-33.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije čl. 33 st. 3: the per diem of a civil servant, employee or worker by the length of the official travel.

* act: Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije, Narodne novine Hercegbosanske županije 8/22, 9/22, 1/24; jurisdiction `canton-10`, rank `law`;
  version: the corpus text of 8/22 with 9/22 and 1/24 applied (no later amending act found to 10/25); čl. 33 is as 8/22 published it.
* situation: An official travel of a Kanton 10 civil servant, employee or worker, by its length in hours, within one day of 24 hours.
* measures: trajanje službenog putovanja (sati) (sat; čl. 33 st. 3: "Za službeno putovanje koje traje dulje od 12 sati, obračunava se jedna dnevnica").
* gap domain: official travel of 8 hours or more: st. 3 names travel longer than 12 hours and from 8 to 12 hours; for shorter travel the act gives no per diem, which is an outcome (no right), not a gap (čl. 33 st. 3: "za službeno putovanje koje traje od 8 do 12 sati, obračunava se pola dnevnice").
* reading: The length of the travel in whole hours. 'dulje od 12 sati' is above 12 (gt); 'od 8 do 12 sati' takes both ends in (ge 8, le 12).
* reading: St. 3 is read for one travel or one remainder within a day of 24 hours; travel over several days is counted by st. 2 (one per diem for every 24 hours). The two outcomes are different amounts (Outcomes.exact).
* not modelled (unsupported): čl. 33 st. 2, "Jedna dnevnica obračunava se za svaka 24 sata provedena na službenom putovanju ako isto putovanje traje duže od 12 sati.": a computed number of per diems (one for each 24 hours); read by hand beside st. 3 (documentation/leads/mh-900-k10-internal-affairs-part-3.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Zpkp33

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije (Narodne novine Hercegbosanske županije 8/22, 9/22, 1/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 8/22, 9/22, 1/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the per diem calculated for the travel. -/
inductive Outcome where
  /-- jedna dnevnica -/
  | jedna
  /-- pola dnevnice -/
  | pola
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje službenog putovanja (sati)", unit := "sat" }]

/-- čl. 33 st. 3 clause 1, its own conditions: "Za službeno putovanje koje traje dulje od 12 sati, obračunava se jedna dnevnica" -/
def c33_3_k1 : FRule Features Outcome :=
  ⟨"čl. 33 st. 3 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 12 "sat"))⟩], Outcome.jedna⟩
def g33_3_k1 : FRule Features Outcome := c33_3_k1
/-- čl. 33 st. 3 clause 2, its own conditions: "za službeno putovanje koje traje od 8 do 12 sati, obračunava se pola dnevnice" -/
def c33_3_k2 : FRule Features Outcome :=
  ⟨"čl. 33 st. 3 clause 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 8 "sat")) (.atom (.cmp 0 .le 12 "sat")))⟩], Outcome.pola⟩
def g33_3_k2 : FRule Features Outcome := c33_3_k2

def rules : List (FRule Features Outcome) :=
  [g33_3_k1, g33_3_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: official travel of 8 hours or more: st. 3 names travel longer than 12 hours and from 8 to 12 hours; for shorter travel the act gives no per diem, which is an outcome (no right), not a gap. -/
def domain : Condition := (.atom (.cmp 0 .ge 8 "sat"))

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

theorem text_reach_c33_3_k1 : Text.g33_3_k1.Holds a0 (Logic.vecFun [13]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_3_k1.cond a0) = .found [[13]] by decide)
    (List.Mem.head _)

theorem text_reach_c33_3_k2 : Text.g33_3_k2.Holds a0 (Logic.vecFun [8]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_3_k2.cond a0) = .found [[8]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.K10Zpkp33
