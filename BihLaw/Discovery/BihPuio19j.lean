import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihPuio19j

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-puio-19j.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Rulebook on disciplinary and material liability in the Indirect Taxation Authority (6/20) čl. 19 tač. j, čl. 28: class of the breach of damage to the Authority, by the amount.

* act: Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje, Službeni glasnik BiH 6/20; jurisdiction `state`, rank `bylaw`;
  version: the text of 6/20; no amending act found.
* situation: Damage caused to the Indirect Taxation Authority by a staff member intentionally or through gross negligence, by its estimated amount.
* measures: procijenjeni iznos štete (KM; čl. 19 tač. j: "čiji procijenjeni iznos ne prelazi 3.000,00 KM").
* gap domain: every damage to the property or assets of the Authority caused intentionally or through gross negligence, whatever its amount (čl. 28: "Teža povreda službene dužnosti je prouzrokovanje Upravi veće materijalne štete na imovini ili aktivi, čiji procijenjeni iznos prelazi 3.000,00 KM").
* reading: 'ne prelazi 3.000,00 KM' is up to and including the amount (le); 'prelazi' is above it (gt).
* reading: The outcome is the class of the breach, with its own measures (čl. 36 st. 1 and 2).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihPuio19j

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

def measures : List Measure := [{ name := "procijenjeni iznos štete", unit := "KM" }]

/-- čl. 19 tač. j, its own conditions: "čiji procijenjeni iznos ne prelazi 3.000,00 KM" -/
def c19_j : FRule Features Outcome :=
  ⟨"čl. 19 tač. j", [⟨fun _ => true, (.atom (.cmp 0 .le 3000 "KM"))⟩], Outcome.minor⟩
def g19_j : FRule Features Outcome := c19_j
/-- čl. 28, its own conditions: "Teža povreda službene dužnosti je prouzrokovanje Upravi veće materijalne štete na imovini ili aktivi, čiji procijenjeni iznos prelazi 3.000,00 KM" -/
def c28 : FRule Features Outcome :=
  ⟨"čl. 28", [⟨fun _ => true, (.atom (.cmp 0 .gt 3000 "KM"))⟩], Outcome.serious⟩
def g28 : FRule Features Outcome := c28

def rules : List (FRule Features Outcome) :=
  [g19_j, g28]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every damage to the property or assets of the Authority caused intentionally or through gross negligence, whatever its amount. -/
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

theorem text_reach_c19_j : Text.g19_j.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_j.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c28 : Text.g28.Holds a0 (Logic.vecFun [3001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28.cond a0) = .found [[3001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihPuio19j
