import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihPuio19e

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-puio-19e.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Rulebook on disciplinary and material liability in the Indirect Taxation Authority (6/20) čl. 19 tač. e, čl. 22: class of the breach of unjustified absence, by its length.

* act: Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje, Službeni glasnik BiH 6/20; jurisdiction `state`, rank `bylaw`;
  version: the text of 6/20; no amending act found.
* situation: An unjustified absence from work of a staff member of the Indirect Taxation Authority, by its length in working days in a month.
* measures: trajanje neopravdanog izostanka u mjesecu (radnih dana) (radni dan; čl. 19 tač. e: "neopravdan izostanak s posla do dva radna dana u mjesecu").
* gap domain: every unjustified absence in one month, whatever its length (čl. 22: "Teža povreda službene dužnosti je neopravdan izostanak s posla duže od dva radna dana u mjesecu").
* reading: 'do dva radna dana' is up to and including two (le); 'duže od dva radna dana' is above two (gt).
* reading: The outcome is the class of the breach, with its own measures (čl. 36 st. 1 and 2).
* not modelled (unsupported): čl. 31 tač. c, "učestalo neopravdano napuštanje radnog mjesta u toku radnog vremena": leaving the workplace during the day, frequent against once (čl. 19 tač. g): no number; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihPuio19e

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje (Službeni glasnik BiH 6/20). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 6/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the class of the breach of official duty. -/
inductive Outcome where
  /-- Lakšom povredom službene dužnosti smatra se -/
  | minor
  /-- Teža povreda službene dužnosti je -/
  | serious
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje neopravdanog izostanka u mjesecu (radnih dana)", unit := "radni dan" }]

/-- čl. 19 tač. e, its own conditions: "neopravdan izostanak s posla do dva radna dana u mjesecu" -/
def c19_e : FRule Features Outcome :=
  ⟨"čl. 19 tač. e", [⟨fun _ => true, (.atom (.cmp 0 .le 2 "radni dan"))⟩], Outcome.minor⟩
def g19_e : FRule Features Outcome := c19_e
/-- čl. 22, its own conditions: "Teža povreda službene dužnosti je neopravdan izostanak s posla duže od dva radna dana u mjesecu" -/
def c22 : FRule Features Outcome :=
  ⟨"čl. 22", [⟨fun _ => true, (.atom (.cmp 0 .gt 2 "radni dan"))⟩], Outcome.serious⟩
def g22 : FRule Features Outcome := c22

def rules : List (FRule Features Outcome) :=
  [g19_e, g22]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every unjustified absence in one month, whatever its length. -/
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

theorem text_reach_c19_e : Text.g19_e.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_e.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c22 : Text.g22.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihPuio19e
