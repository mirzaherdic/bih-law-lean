import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZikps37

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zikps-37.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS law on the execution of sanctions čl. 37 st. 1: longest temporary assignment to another prison, with and without consent.

* act: Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske, Službeni glasnik Republike Srpske 63/18, 55/23, 29/26; jurisdiction `rs`, rank `law`;
  version: 63/18 with 55/23 and 29/26 applied in this project (no official consolidated text).
* situation: An authorised official sent temporarily to another prison, by whether he or she consents.
* measures: .
* feature `consent` (yes/no): the official consents (čl. 37 st. 1: "uz njegovu saglasnost").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every temporary assignment to another prison (čl. 37 st. 1: "Ovlašćeno službeno lice iz člana 31. stav 1. ovog zakona, zbog potreba posla ili povećanog obima posla, može biti privremeno upućeno").
* reading: Consent is taken as given or not for the whole assignment.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZikps37

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske (Službeni glasnik Republike Srpske 63/18, 55/23, 29/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the official consents (čl. 37 st. 1: "uz njegovu saglasnost") -/
  consent : Bool
  deriving DecidableEq, Repr

/-- consent = false -/
def a0 : Features := ⟨false⟩
/-- consent = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the longest assignment. -/
inductive Outcome where
  /-- najduže šest mjeseci -/
  | m6
  /-- najduže 12 mjeseci -/
  | m12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 37 st. 1 clause 1, its own conditions: "Ovlašćeno službeno lice iz člana 31. stav 1. ovog zakona, zbog potreba posla ili povećanog obima posla, može biti privremeno upućeno bez njegove saglasnosti u drugu Ustanovu, najduže šest mjeseci u toku jedne godine" -/
def c37_1_k1 : FRule Features Outcome :=
  ⟨"čl. 37 st. 1 clause 1", [⟨fun f => decide (f.consent = false), .always⟩], Outcome.m6⟩
def g37_1_k1 : FRule Features Outcome := c37_1_k1
/-- čl. 37 st. 1 clause 2, its own conditions: "uz njegovu saglasnost, najduže 12 mjeseci." -/
def c37_1_k2 : FRule Features Outcome :=
  ⟨"čl. 37 st. 1 clause 2", [⟨fun f => decide (f.consent = true), .always⟩], Outcome.m12⟩
def g37_1_k2 : FRule Features Outcome := c37_1_k2

def rules : List (FRule Features Outcome) :=
  [g37_1_k1, g37_1_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every temporary assignment to another prison. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c37_1_k1 : Text.g37_1_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_1_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_1_k2 : Text.g37_1_k2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_1_k2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsZikps37
