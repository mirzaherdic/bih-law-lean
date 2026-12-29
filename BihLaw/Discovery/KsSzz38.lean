import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsSzz38

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-szz-38.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton Sarajevo Zakon o socijalnoj zaštiti čl. 38 st. 1: which body establishes the ground for training, by group.

* act: Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25; jurisdiction `canton-sarajevo`, rank `law`;
  version: the corpus text of 38/14 with the amendments to 13/25 applied.
* situation: A person asking for schooling or training for life and work, by the article that gives the person the right.
* measures: .
* feature `group` (`art35` (osobe iz člana 35.), `art36` (osobe iz čl. 36.), `art37` (osobe iz čl. 36. i 37.)): the article that gives the right (čl. 38 st. 1: "za osobe iz člana 35. ovog zakona").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every person with the right under čl. 35, 36 or 37 (čl. 38 st. 1: "Utvrđivanje postojanja osnova za ostvarivanje prava na školovanje i osposobljavanje za život i rad").
* reading: The three groups are read as apart: čl. 36 asks for finished primary schooling, čl. 35 st. 2 is for those who could not finish it, and čl. 37 is for adults who could not use čl. 36.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsSzz38

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article }

/-- the article that gives the right (čl. 38 st. 1: "za osobe iz člana 35. ovog zakona"). -/
inductive TrainingGroup where
  /-- osobe iz člana 35. (čl. 38 st. 1) -/
  | art35
  /-- osobe iz čl. 36. (čl. 38 st. 1) -/
  | art36
  /-- osobe iz čl. 36. i 37. (čl. 38 st. 1) -/
  | art37
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the article that gives the right (čl. 38 st. 1: "za osobe iz člana 35. ovog zakona") -/
  group : TrainingGroup
  deriving DecidableEq, Repr

/-- group = art35 -/
def a0 : Features := ⟨.art35⟩
/-- group = art36 -/
def a1 : Features := ⟨.art36⟩
/-- group = art37 -/
def a2 : Features := ⟨.art37⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the body that establishes the ground for the right. -/
inductive Outcome where
  /-- Stručna komisija -/
  | commission
  /-- Stručna institucija -/
  | institution
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 38 st. 1 clause 1, its own conditions: "za osobe iz člana 35. ovog zakona vrši Stručna komisija" -/
def c38_1_k1 : FRule Features Outcome :=
  ⟨"čl. 38 st. 1 clause 1", [⟨fun f => decide (f.group = .art35), .always⟩], Outcome.commission⟩
def g38_1_k1 : FRule Features Outcome := c38_1_k1
/-- čl. 38 st. 1 clause 2, its own conditions: "za osobe iz čl. 36. i 37. ovog zakona Stručna institucija" | "za osobe iz čl. 36. i 37. ovog zakona Stručna institucija" -/
def c38_1_k2 : FRule Features Outcome :=
  ⟨"čl. 38 st. 1 clause 2", [⟨fun f => decide (f.group = .art36), .always⟩, ⟨fun f => decide (f.group = .art37), .always⟩], Outcome.institution⟩
def g38_1_k2 : FRule Features Outcome := c38_1_k2

def rules : List (FRule Features Outcome) :=
  [g38_1_k1, g38_1_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every person with the right under čl. 35, 36 or 37. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c38_1_k1 : Text.g38_1_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g38_1_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c38_1_k2 : Text.g38_1_k2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g38_1_k2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsSzz38
