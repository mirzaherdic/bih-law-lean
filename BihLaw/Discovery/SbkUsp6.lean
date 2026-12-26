import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkUsp6

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-usp-6.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK decree on the costs of official travel čl. 6 st. 1: the per diem of a civil servant by the length of the official travel.

* act: Uredba o naknadama troškova za službena putovanja, Službene novine Srednjobosanskog kantona 2/26; jurisdiction `canton-srednjobosanski`, rank `bylaw`;
  version: 2/26 as published (corpus/, MH-2091).
* situation: An official travel of a civil servant of Srednjobosanski kanton, by its length in hours, within one day of 24 hours.
* measures: trajanje službenog putovanja (sati) (sat; čl. 6 st. 1: "Za službeno putovanje koje traje duže od 12 sati, obračunava se jedna dnevnica").
* gap domain: official travel of 8 hours or more: st. 1 names travel longer than 12 hours and of 8 to 12 hours; for shorter travel the decree gives no per diem, which is an outcome (no right), not a gap (čl. 6 st. 1: "za službeno putovanje koje traje 8 do 12 sati, pola dnevnice").
* reading: The length of the travel in whole hours. 'duže od 12 sati' is above 12 (gt); '8 do 12 sati' takes both ends in (ge 8, le 12).
* reading: The two sentences are read for one travel or one remainder within a day of 24 hours; travel over several days is counted by the first sentence of st. 1 (one per diem for every 24 hours).
* not modelled (unsupported): čl. 6 st. 1, "Jedna dnevnica za službeno putovanje obračunava se za svaka 24 sata provedena na službenom putovanju.": a computed number of per diems (one for each 24 hours); read by hand (documentation/leads/mh-2091-sbk-pay-bylaws.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkUsp6

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Uredba o naknadama troškova za službena putovanja (Službene novine Srednjobosanskog kantona 2/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Uredba o naknadama troškova za službena putovanja",
    gazette := "Službene novine Srednjobosanskog kantona 2/26", article }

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

/-- čl. 6 st. 1 clause 1, its own conditions: "Za službeno putovanje koje traje duže od 12 sati, obračunava se jedna dnevnica" -/
def c6_1_k1 : FRule Features Outcome :=
  ⟨"čl. 6 st. 1 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 12 "sat"))⟩], Outcome.jedna⟩
def g6_1_k1 : FRule Features Outcome := c6_1_k1
/-- čl. 6 st. 1 clause 2, its own conditions: "za službeno putovanje koje traje 8 do 12 sati, pola dnevnice" -/
def c6_1_k2 : FRule Features Outcome :=
  ⟨"čl. 6 st. 1 clause 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 8 "sat")) (.atom (.cmp 0 .le 12 "sat")))⟩], Outcome.pola⟩
def g6_1_k2 : FRule Features Outcome := c6_1_k2

def rules : List (FRule Features Outcome) :=
  [g6_1_k1, g6_1_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: official travel of 8 hours or more: st. 1 names travel longer than 12 hours and of 8 to 12 hours; for shorter travel the decree gives no per diem, which is an outcome (no right), not a gap. -/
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

theorem text_reach_c6_1_k1 : Text.g6_1_k1.Holds a0 (Logic.vecFun [13]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_1_k1.cond a0) = .found [[13]] by decide)
    (List.Mem.head _)

theorem text_reach_c6_1_k2 : Text.g6_1_k2.Holds a0 (Logic.vecFun [8]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_1_k2.cond a0) = .found [[8]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.SbkUsp6
