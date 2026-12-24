import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKz148

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-148.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 148 st. 1 and 2: fixed amounts of the fine for a legal person, by the prison laid down for the offence.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: An offence of a legal person, by the highest prison laid down for it (0: a fine only).
* measures: propisana kazna zatvora (godina; čl. 148 st. 1: "kaznom zatvora do tri godine").
* gap domain: every offence of a legal person (čl. 148 st. 1: "pravna će se osoba kazniti novčanom kaznom").
* reading: Whole years, by the highest punishment laid down (čl. 15 st. 2 uses the same rule for limitation).
* reading: Only the fixed amounts are entered. The alternatives by the damage or gain and the bounds of čl. 136 were compared by hand.
* not modelled (unsupported): čl. 148 st. 1, "do deseterostrukog iznosa štete": a multiple of a measure (the damage or gain); read by hand against čl. 136 st. 2.
* not modelled (unsupported): čl. 148 st. 2, "do dvadeseterostrukog iznosa štete": a multiple of a measure; read by hand against čl. 136 st. 2.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKz148

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the fixed-amount alternative of the fine. -/
inductive Outcome where
  /-- novčanom kaznom do 850.000 KM -/
  | to850
  /-- novčanom kaznom najmanje 2.500.000 KM -/
  | from2500
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "propisana kazna zatvora", unit := "godina" }]

/-- čl. 148 st. 1, its own conditions: "kaznom zatvora do tri godine, pravna će se osoba kazniti novčanom kaznom do 850.000 KM" -/
def c148_1 : FRule Features Outcome :=
  ⟨"čl. 148 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "godina"))⟩], Outcome.to850⟩
def g148_1 : FRule Features Outcome := c148_1
/-- čl. 148 st. 2, its own conditions: "kaznom zatvora preko tri godine, pravna će se osoba kazniti novčanom kaznom najmanje 2.500.000 KM" -/
def c148_2 : FRule Features Outcome :=
  ⟨"čl. 148 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "godina"))⟩], Outcome.from2500⟩
def g148_2 : FRule Features Outcome := c148_2

def rules : List (FRule Features Outcome) :=
  [g148_1, g148_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every offence of a legal person. -/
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

theorem text_reach_c148_1 : Text.g148_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g148_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c148_2 : Text.g148_2.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g148_2.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihKz148
