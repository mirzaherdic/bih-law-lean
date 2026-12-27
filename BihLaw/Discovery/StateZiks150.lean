import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateZiks150

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-ziks-150.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State law on the execution of sanctions čl. 150 st. 3: longest stay in the reception department, by the length of the sentence.

* act: Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera, Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13); jurisdiction `state`, rank `law`;
  version: official consolidated text 22/16.
* situation: A person received into a prison, by the length of the sentence in years.
* measures: trajanje kazne zatvora (godina; čl. 150 st. 3: "Lice osuđeno na kaznu zatvora do jedne godine zadržat će se u prijemnom odjeljenju do 15 dana").
* gap domain: every prison sentence (čl. 150 st. 1: "(1) Osuđeno lice prima se u zavod na osnovu uputnog akta Suda.").
* reading: Lengths are counted in whole years; a sentence of some years and months behaves like the next whole year above the threshold.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateZiks150

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera (Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- longest stay in the reception department. -/
inductive Outcome where
  /-- do 15 dana -/
  | d15
  /-- najduže 30 dana -/
  | d30
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne zatvora", unit := "godina" }]

/-- čl. 150 st. 3 clause 1, its own conditions: "Lice osuđeno na kaznu zatvora do jedne godine zadržat će se u prijemnom odjeljenju do 15 dana" -/
def c150_3_k1 : FRule Features Outcome :=
  ⟨"čl. 150 st. 3 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "godina"))⟩], Outcome.d15⟩
def g150_3_k1 : FRule Features Outcome := c150_3_k1
/-- čl. 150 st. 3 clause 2, its own conditions: "lica osuđena preko jedne godine zatvora najduže 30 dana." -/
def c150_3_k2 : FRule Features Outcome :=
  ⟨"čl. 150 st. 3 clause 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 1 "godina"))⟩], Outcome.d30⟩
def g150_3_k2 : FRule Features Outcome := c150_3_k2

def rules : List (FRule Features Outcome) :=
  [g150_3_k1, g150_3_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every prison sentence. -/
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

theorem text_reach_c150_3_k1 : Text.g150_3_k1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g150_3_k1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c150_3_k2 : Text.g150_3_k2.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g150_3_k2.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.StateZiks150
