import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Pppnip24

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/pppnip-24.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 24 st. 1: which organisational unit decides a request for deferred payment, by the principal debt.

* act: Pravilnik o provođenju postupka prinudne naplate indirektnih poreza, Službeni glasnik BiH 35/20; jurisdiction `state`, rank `bylaw`;
  version: the text of 35/20 as published (no amendments in the corpus).
* situation: A request for deferred payment (odgoda plaćanja or plaćanje u ratama, čl. 23 st. 1 and st. 2), by the principal debt (glavni dug) it concerns.
* measures: glavni dug (KM; čl. 24 st. 1 tač. a: "kada je glavni dug preko 30.000 KM").
* gap domain: every request for deferred payment, whatever its principal debt: st. 1 gives the organisational units the competence to decide such requests, and čl. 25 st. 1 has every request lodged with 'nadležnoj organizacionoj jedinici za prinudnu naplatu' (čl. 24 st. 1: "Organizacione jedinice za prinudnu naplatu nadležne su za donošenje odluke o zahtjevu za odgođeno plaćanje").
* reading: Measure in whole KM, as the paragraph writes both thresholds ('30.000 KM'); the fening variant counts the debt as a sum of money, so the search also shows whether a hole is a whole amount or only a fening artefact.
* reading: 'preko X' is strictly above X (MH-508) and 'ispod X' strictly below X, as the words say: neither band takes a principal debt of exactly 30.000 KM.
* reading: 'glavni dug' is the principal debt without interest and costs; čl. 2 tač. d defines 'dug' (a due unpaid obligation for which enforced collection has started); the request of čl. 23 st. 1 may also concern an obligation in the regular period, which st. 1 sorts by the same measure.
* reading: The search answers only which unit decides; whether the request may be granted (st. 2, čl. 26 to 28) is another question (`outside`).
* not modelled (unsupported): čl. 24 st. 2, "Odgođeno plaćanje u okviru redovnog perioda može se odobriti samo za iznose preko 10.000 KM.": another question (whether deferral within the regular period may be granted at all, on the amount deferred), not which unit decides; no other rule of the act answers that question on a threshold, so a grid has nothing to set it against.
* not modelled (unsupported): čl. 24 st. 3, "Najduži period odgode plaćanja iznosi jednu godinu, a za plaćanje duga u ratama tri godine.": ceilings on the period of the deferral, counted in years: another measure and another outcome than the competence of st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Pppnip24

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the organisational unit for enforced collection the paragraph makes competent to decide the request (čl. 2 tač. b: 'Odsjek za prinudnu naplatu u Središnjem uredu i grupe za prinudnu naplatu u regionalnim centrima UIO'). -/
inductive Outcome where
  /-- Odsjek za prinudnu naplatu -/
  | odsjek
  /-- Grupe za prinudnu naplatu -/
  | grupe
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "glavni dug", unit := "KM" }]

/-- čl. 24 st. 1 tač. a, its own conditions: "Odsjek za prinudnu naplatu - kada je glavni dug preko 30.000 KM" -/
def c24_1_a : FRule Features Outcome :=
  ⟨"čl. 24 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .gt 30000 "KM"))⟩], Outcome.odsjek⟩
def g24_1_a : FRule Features Outcome := c24_1_a
/-- čl. 24 st. 1 tač. b, its own conditions: "Grupe za prinudnu naplatu - kada je glavni dug ispod 30.000 KM" -/
def c24_1_b : FRule Features Outcome :=
  ⟨"čl. 24 st. 1 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .lt 30000 "KM"))⟩], Outcome.grupe⟩
def g24_1_b : FRule Features Outcome := c24_1_b

def rules : List (FRule Features Outcome) :=
  [g24_1_a, g24_1_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every request for deferred payment, whatever its principal debt: st. 1 gives the organisational units the competence to decide such requests, and čl. 25 st. 1 has every request lodged with 'nadležnoj organizacionoj jedinici za prinudnu naplatu'. -/
def domain : Condition := .always

end Text

namespace Fening

/-! Reading: the same two bands with the principal debt counted in fening (a sum of money). -/

def measures : List Measure := [{ name := "glavni dug", unit := "fening" }]

/-- čl. 24 st. 1 tač. a, its own conditions: "Odsjek za prinudnu naplatu - kada je glavni dug preko 30.000 KM" -/
def c24_1_a : FRule Features Outcome :=
  ⟨"čl. 24 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .gt 3000000 "fening"))⟩], Outcome.odsjek⟩
def g24_1_a : FRule Features Outcome := c24_1_a
/-- čl. 24 st. 1 tač. b, its own conditions: "Grupe za prinudnu naplatu - kada je glavni dug ispod 30.000 KM" -/
def c24_1_b : FRule Features Outcome :=
  ⟨"čl. 24 st. 1 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .lt 3000000 "fening"))⟩], Outcome.grupe⟩
def g24_1_b : FRule Features Outcome := c24_1_b

def rules : List (FRule Features Outcome) :=
  [g24_1_a, g24_1_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every request for deferred payment, whatever its principal debt: st. 1 gives the organisational units the competence to decide such requests, and čl. 25 st. 1 has every request lodged with 'nadležnoj organizacionoj jedinici za prinudnu naplatu'. -/
def domain : Condition := .always

end Fening

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[30000]] := by decide

theorem text_reach_c24_1_a : Text.g24_1_a.Holds a0 (Logic.vecFun [30001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g24_1_a.cond a0) = .found [[30001]] by decide)
    (List.Mem.head _)

theorem text_reach_c24_1_b : Text.g24_1_b.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g24_1_b.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Fening, a0: no two rules give different outcomes for any value. -/
theorem fening_overlaps_0 : checkOverlaps (Fening.schedule.at a0) = .none := by decide

/-- Fening: no overlap for any feature assignment and any value. -/
theorem fening_consistent : Fening.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Fening, a0: values of the domain with no outcome. -/
theorem fening_gaps_0 : checkGaps (Fening.schedule.at a0) Fening.domain = .found [[3000000]] := by decide

theorem fening_reach_c24_1_a : Fening.g24_1_a.Holds a0 (Logic.vecFun [3000001]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g24_1_a.cond a0) = .found [[3000001]] by decide)
    (List.Mem.head _)

theorem fening_reach_c24_1_b : Fening.g24_1_b.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g24_1_b.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.Pppnip24
