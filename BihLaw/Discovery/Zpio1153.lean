import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zpio1153

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zpio-115-3.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zakon o postupku indirektnog oporezivanja čl. 115 st. 3 tač. a and b: class of the misdemeanour (unpaid tax) by the base for the sanction.

* act: Zakon o postupku indirektnog oporezivanja, Službeni glasnik BiH 89/05, 100/13; jurisdiction `state`, rank `law`;
  version: 89/05 with 100/13 applied (project consolidation; 100/13 does not touch this article).
* situation: A misdemeanour of čl. 115 st. 1 without the aggravating circumstances of tač. c, by the base for the sanction.
* measures: osnovica za sankciju (KM; čl. 115 st. 3 tač. a: "za neplaćene iznose do 1.000 KM").
* gap domain: every misdemeanour of st. 1 without the circumstances of tač. c: st. 3 sorts each of them into a class (čl. 115 st. 3: "Prekršaj iz stava (1) ovog člana može biti lakši, teži ili teški").
* reading: 'manja od' is strictly below and 'veća od' strictly above; 'do' includes the amount (MH-508).
* reading: The class 'teški' (tač. c) applies whatever the base, on circumstances that are not a measure; the grid covers offences without them.
* not modelled (unsupported): čl. 115 st. 3 tač. c, "teški prekršaj bez obzira na visinu neplaćenog iznosa": the gravest class depends on concealment, false documents or irregular books, not on the base: open facts, no threshold of this measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zpio1153

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o postupku indirektnog oporezivanja (Službeni glasnik BiH 89/05, 100/13). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the class of the misdemeanour, on which st. 4 makes the fine depend. -/
inductive Outcome where
  /-- lakši prekršaj -/
  | light
  /-- teži prekršaj -/
  | serious
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "osnovica za sankciju", unit := "KM" }]

/-- čl. 115 st. 3 tač. a, its own conditions: "lakši prekršaj - za neplaćene iznose do 1.000 KM" -/
def c115_3_a : FRule Features Outcome :=
  ⟨"čl. 115 st. 3 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 1000 "KM"))⟩], Outcome.light⟩
def g115_3_a : FRule Features Outcome := c115_3_a
/-- čl. 115 st. 3 tač. b, its own conditions: "teži prekršaj - za neplaćene iznose veće od 1.000 KM" -/
def c115_3_b : FRule Features Outcome :=
  ⟨"čl. 115 st. 3 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .gt 1000 "KM"))⟩], Outcome.serious⟩
def g115_3_b : FRule Features Outcome := c115_3_b

def rules : List (FRule Features Outcome) :=
  [g115_3_a, g115_3_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every misdemeanour of st. 1 without the circumstances of tač. c: st. 3 sorts each of them into a class. -/
def domain : Condition := .always

end Text

namespace Fening

/-! Reading: the same bands with the base counted in fening. -/

def measures : List Measure := [{ name := "osnovica za sankciju", unit := "fening" }]

/-- čl. 115 st. 3 tač. a, its own conditions: "lakši prekršaj - za neplaćene iznose do 1.000 KM" -/
def c115_3_a : FRule Features Outcome :=
  ⟨"čl. 115 st. 3 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 100000 "fening"))⟩], Outcome.light⟩
def g115_3_a : FRule Features Outcome := c115_3_a
/-- čl. 115 st. 3 tač. b, its own conditions: "teži prekršaj - za neplaćene iznose veće od 1.000 KM" -/
def c115_3_b : FRule Features Outcome :=
  ⟨"čl. 115 st. 3 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .gt 100000 "fening"))⟩], Outcome.serious⟩
def g115_3_b : FRule Features Outcome := c115_3_b

def rules : List (FRule Features Outcome) :=
  [g115_3_a, g115_3_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every misdemeanour of st. 1 without the circumstances of tač. c: st. 3 sorts each of them into a class. -/
def domain : Condition := .always

end Fening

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

theorem text_reach_c115_3_a : Text.g115_3_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g115_3_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c115_3_b : Text.g115_3_b.Holds a0 (Logic.vecFun [1001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g115_3_b.cond a0) = .found [[1001]] by decide)
    (List.Mem.head _)

/-- Fening, a0: no two rules give different outcomes for any value. -/
theorem fening_overlaps_0 : checkOverlaps (Fening.schedule.at a0) = .none := by decide

/-- Fening: no overlap for any feature assignment and any value. -/
theorem fening_consistent : Fening.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Fening, a0: every value of the domain has an outcome. -/
theorem fening_gaps_0 : checkGaps (Fening.schedule.at a0) Fening.domain = .none := by decide

/-- Fening: no gap on the domain for any feature assignment. -/
theorem fening_complete : Fening.schedule.Complete Fening.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem fening_reach_c115_3_a : Fening.g115_3_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g115_3_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem fening_reach_c115_3_b : Fening.g115_3_b.Holds a0 (Logic.vecFun [100001]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g115_3_b.cond a0) = .found [[100001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.Zpio1153
