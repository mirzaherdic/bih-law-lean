import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZiks143

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-ziks-143.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH law on the execution of sanctions čl. 143 st. 3: what a guard sent to another prison is paid, by the length of the assignment.

* act: Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24; jurisdiction `fbih`, rank `law`;
  version: 44/98 with 42/99, 12/09, 42/11 and 39/24 applied here (no official consolidated text).
* situation: A prison guard sent temporarily to another prison, by the length of the assignment in days.
* measures: length of the assignment (dan; čl. 143 st. 3: "ako je na rad upućen do 30 dana").
* gap domain: every temporary assignment to another prison (čl. 143 st. 3: "Stražaru koji je, u smislu st. 1. i 2. ovog člana, privremeno upućen na rad u drugu ustanovu").
* reading: The length is that of the whole assignment, as ruled; a later extension makes it longer and moves it to the second clause.
* not modelled (unsupported): čl. 143 st. 2, "ovaj rad može trajati i duže od šest mjeseci": names no upper limit; with the guard's consent it widens st. 1 in its own words.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZiks143

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the allowance due. -/
inductive Outcome where
  /-- dnevnice -/
  | daily
  /-- naknada za odvojeni život -/
  | apart
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "length of the assignment", unit := "dan" }]

/-- čl. 143 st. 3 clause 1, its own conditions: "Stražaru koji je, u smislu st. 1. i 2. ovog člana, privremeno upućen na rad u drugu ustanovu pripadaju dnevnice u visini određenoj općim aktom ustanove u kojoj je pripadnik straže zaposlen, ako je na rad upućen do 30 dana" -/
def c143_3_k1 : FRule Features Outcome :=
  ⟨"čl. 143 st. 3 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .le 30 "dan"))⟩], Outcome.daily⟩
def g143_3_k1 : FRule Features Outcome := c143_3_k1
/-- čl. 143 st. 3 clause 2, its own conditions: "ako je upućen na rad preko 30 dana pripada mu naknada za odvojeni život." -/
def c143_3_k2 : FRule Features Outcome :=
  ⟨"čl. 143 st. 3 clause 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "dan"))⟩], Outcome.apart⟩
def g143_3_k2 : FRule Features Outcome := c143_3_k2

def rules : List (FRule Features Outcome) :=
  [g143_3_k1, g143_3_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every temporary assignment to another prison. -/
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

theorem text_reach_c143_3_k1 : Text.g143_3_k1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g143_3_k1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c143_3_k2 : Text.g143_3_k2.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g143_3_k2.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZiks143
