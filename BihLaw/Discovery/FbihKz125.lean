import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKz125

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-125.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 125 st. 1 and 2: time to the deletion of a prison sentence, by its length.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: A conviction to prison (not long-term), by the length of the sentence in years.
* measures: izrečena kazna zatvora (godina; čl. 125 st. 1 tač. d: "osuda na kaznu zatvora u trajanju preko jedne do tri godine").
* gap domain: every conviction to prison (čl. 125 st. 1: "osuda se briše po sili zakona kada proteknu sljedeći rokovi").
* reading: Whole years; the bands are stated by one threshold each ('preko' strict, 'do' inclusive), so months between two whole years fall in the same band as the text puts them.
* reading: St. 2 is a power of the court on request, st. 1 deletion by force of law; both are entered by their period only.
* reading: Long-term imprisonment and the offences of st. 4 are never deleted and are outside.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKz125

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

/-- the time after which the conviction is deleted. -/
inductive Outcome where
  /-- roka od tri godine -/
  | y3
  /-- roka od pet godina -/
  | y5
  /-- roka od deset godina -/
  | y10
  /-- roka od 15 godina -/
  | y15
  /-- rok od 20 godina -/
  | y20
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "izrečena kazna zatvora", unit := "godina" }]

/-- čl. 125 st. 1 tač. c, its own conditions: "na kaznu zatvora u trajanju do jedne godine briše se iz kaznene evidencije po proteku roka od tri godine" -/
def c125_1_c : FRule Features Outcome :=
  ⟨"čl. 125 st. 1 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "godina"))⟩], Outcome.y3⟩
def g125_1_c : FRule Features Outcome := c125_1_c
/-- čl. 125 st. 1 tač. d, its own conditions: "osuda na kaznu zatvora u trajanju preko jedne do tri godine briše se iz kaznene evidencije po proteku roka od pet godina" -/
def c125_1_d : FRule Features Outcome :=
  ⟨"čl. 125 st. 1 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 1 "godina")) (.atom (.cmp 0 .le 3 "godina")))⟩], Outcome.y5⟩
def g125_1_d : FRule Features Outcome := c125_1_d
/-- čl. 125 st. 1 tač. e, its own conditions: "osuda na kaznu zatvora u trajanju preko tri do pet godina briše se iz kaznene evidencije po proteku roka od deset godina" -/
def c125_1_e : FRule Features Outcome :=
  ⟨"čl. 125 st. 1 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.y10⟩
def g125_1_e : FRule Features Outcome := c125_1_e
/-- čl. 125 st. 1 tač. f, its own conditions: "osuda na kaznu zatvora u trajanju preko pet do deset godina briše se iz kaznene evidencije po proteku roka od 15 godina" -/
def c125_1_f : FRule Features Outcome :=
  ⟨"čl. 125 st. 1 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 5 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.y15⟩
def g125_1_f : FRule Features Outcome := c125_1_f
/-- čl. 125 st. 2, its own conditions: "osuda na kaznu zatvora u trajanju preko deset godina ako je protekao rok od 20 godina" -/
def c125_2 : FRule Features Outcome :=
  ⟨"čl. 125 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 10 "godina"))⟩], Outcome.y20⟩
def g125_2 : FRule Features Outcome := c125_2

def rules : List (FRule Features Outcome) :=
  [g125_1_c, g125_1_d, g125_1_e, g125_1_f, g125_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every conviction to prison. -/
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

theorem text_reach_c125_1_c : Text.g125_1_c.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g125_1_c.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c125_1_d : Text.g125_1_d.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g125_1_d.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c125_1_e : Text.g125_1_e.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g125_1_e.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c125_1_f : Text.g125_1_f.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g125_1_f.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c125_2 : Text.g125_2.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g125_2.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihKz125
