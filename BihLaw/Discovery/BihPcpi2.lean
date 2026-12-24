import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihPcpi2

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-pcpi-2.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o cijeni putnih isprava čl. 2 tač. a: price of an ordinary passport by its period of validity.

* act: Pravilnik o cijeni putnih isprava, Službeni glasnik BiH 86/14; jurisdiction `state`, rank `bylaw`;
  version: 86/14.
* situation: An ordinary passport issued to a citizen of BiH, by the period of validity with which it is issued.
* measures: .
* feature `validity` (`ten` (sa rokom važenja 10 godina), `five` (sa rokom važenja od 5 godina), `three` (sa rokom važenja od 3 godine), `other` (cijena putnih isprava)): rok važenja pasoša (čl. 2 st. 1 tač. a 1: "1) Pasoš za državljane sa rokom važenja 10 godina 50 KM").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every ordinary passport, whatever its period of validity (čl. 1: "Ovim pravilnikom se propisuje cijena putnih isprava u Bosni i Hercegovini").
* reading: Each row names the period of validity of the passport it prices; the ages of rows 2) and 3) are those to which Zakon o putnim ispravama čl. 29 st. 1 gives that period, so the period alone sorts the rows.
* reading: The value 'other' stands for a passport with a period of validity that čl. 2 tač. a does not name. The act does not mention such a passport; the state Zakon o putnim ispravama does: 2 years for a displaced person (čl. 29 st. 3) and a shorter period where fingerprints temporarily cannot be taken (čl. 29 st. 4; 1 year by čl. 3 of the Agency's instruction).
* not modelled (unsupported): čl. 4 st. 1, "pripada 34% prikupljenih novčanih sredstava": a share of the money collected, not of a passport's price by a condition.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihPcpi2

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o cijeni putnih isprava (Službeni glasnik BiH 86/14). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o cijeni putnih isprava",
    gazette := "Službeni glasnik BiH 86/14", article }

/-- rok važenja pasoša (čl. 2 st. 1 tač. a 1: "1) Pasoš za državljane sa rokom važenja 10 godina 50 KM"). -/
inductive ValidityPeriod where
  /-- sa rokom važenja 10 godina (čl. 2 st. 1 tač. a 1) -/
  | ten
  /-- sa rokom važenja od 5 godina (čl. 2 st. 1 tač. a 2) -/
  | five
  /-- sa rokom važenja od 3 godine (čl. 2 st. 1 tač. a 3) -/
  | three
  /-- cijena putnih isprava (čl. 1) -/
  | other
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- rok važenja pasoša (čl. 2 st. 1 tač. a 1: "1) Pasoš za državljane sa rokom važenja 10 godina 50 KM") -/
  validity : ValidityPeriod
  deriving DecidableEq, Repr

/-- validity = ten -/
def a0 : Features := ⟨.ten⟩
/-- validity = five -/
def a1 : Features := ⟨.five⟩
/-- validity = three -/
def a2 : Features := ⟨.three⟩
/-- validity = other -/
def a3 : Features := ⟨.other⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the price of the passport. -/
inductive Outcome where
  /-- 50 KM -/
  | fifty
  /-- 40 KM -/
  | forty
  /-- 30 KM -/
  | thirty
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 2 st. 1 tač. a 1, its own conditions: "1) Pasoš za državljane sa rokom važenja 10 godina 50 KM" -/
def c2_1_a1 : FRule Features Outcome :=
  ⟨"čl. 2 st. 1 tač. a 1", [⟨fun f => decide (f.validity = .ten), .always⟩], Outcome.fifty⟩
def g2_1_a1 : FRule Features Outcome := c2_1_a1
/-- čl. 2 st. 1 tač. a 2, its own conditions: "2) Pasoš za državljane u dobi od 3-18 godina sa rokom važenja od 5 godina 40 KM" -/
def c2_1_a2 : FRule Features Outcome :=
  ⟨"čl. 2 st. 1 tač. a 2", [⟨fun f => decide (f.validity = .five), .always⟩], Outcome.forty⟩
def g2_1_a2 : FRule Features Outcome := c2_1_a2
/-- čl. 2 st. 1 tač. a 3, its own conditions: "3) Pasoš za državljane koji nisu navršili 3 godine sa rokom važenja od 3 godine 30 KM" -/
def c2_1_a3 : FRule Features Outcome :=
  ⟨"čl. 2 st. 1 tač. a 3", [⟨fun f => decide (f.validity = .three), .always⟩], Outcome.thirty⟩
def g2_1_a3 : FRule Features Outcome := c2_1_a3

def rules : List (FRule Features Outcome) :=
  [g2_1_a1, g2_1_a2, g2_1_a3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every ordinary passport, whatever its period of validity. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: values of the domain with no outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .found [[]] := by decide

theorem text_reach_c2_1_a1 : Text.g2_1_a1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g2_1_a1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c2_1_a2 : Text.g2_1_a2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g2_1_a2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c2_1_a3 : Text.g2_1_a3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g2_1_a3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihPcpi2
