import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateZkom20

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-zkom-20.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o komunikacijama čl. 20 st. 3 and 4: consent to an operator's terms of business, or submission to the Agency.

* act: Zakon o komunikacijama, Službeni glasnik BiH 31/03, 75/06, 32/10, 98/12; jurisdiction `state`, rank `law`;
  version: 31/03 with 75/06, 32/10 and 98/12 applied here (no official consolidated text).
* situation: The terms of business of a telecommunications operator for one service, by whether the operator has significant market power and by the service.
* measures: .
* feature `significantPower` (yes/no): značajna tržišna snaga operatora (čl. 20 st. 3: "O pitanju uslova poslovanja operatora telekomunikacija sa značajnom tržišnom snagom").
* feature `service` (`voice` (govorna telefonska usluga), `leasedLines` (iznajmljivanje linija), `other` (usluge koje nude)): telekomunikaciona usluga (čl. 20 st. 3: "Agencija daje saglasnost za sljedeće telekomunikacione usluge").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* gap domain: the terms of business of every telecommunications operator, for every service it offers (čl. 20 st. 1: "Operatori telekomunikacija određuju uslove poslovanja, opisuju usluge koje nude i preciziraju relevantne cijene.").
* reading: Prices are sorted the same way by st. 6 and 7 of the article, for the same two services; they are not a second schedule.
* reading: The value 'other' stands for a service that st. 3 does not list. For an operator with significant market power such a service falls under no rule of this schedule, but čl. 20 st. 1 covers it: the terms of business of every operator are sent to the Agency and published, and consent is needed only 'shodno st. 3. i 6.'. The gap the search reports is therefore not one of the act.
* reading: St. 1 is left out of the rules because sending the terms to the Agency is compatible with needing its consent; as a fixed outcome it would appear to collide with st. 3.
* not modelled (unsupported): čl. 20 st. 4, "Agencija može osporiti uslove poslovanja u roku od osam sedmica": a period in which the Agency may object if the terms are contrary to the law: a power, not an outcome sorted by the features.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateZkom20

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o komunikacijama (Službeni glasnik BiH 31/03, 75/06, 32/10, 98/12). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o komunikacijama",
    gazette := "Službeni glasnik BiH 31/03, 75/06, 32/10, 98/12", article }

/-- telekomunikaciona usluga (čl. 20 st. 3: "Agencija daje saglasnost za sljedeće telekomunikacione usluge"). -/
inductive Service where
  /-- govorna telefonska usluga (čl. 20 st. 3 tač. a) -/
  | voice
  /-- iznajmljivanje linija (čl. 20 st. 3 tač. b) -/
  | leasedLines
  /-- usluge koje nude (čl. 20 st. 1) -/
  | other
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- značajna tržišna snaga operatora (čl. 20 st. 3: "O pitanju uslova poslovanja operatora telekomunikacija sa značajnom tržišnom snagom") -/
  significantPower : Bool
  /-- telekomunikaciona usluga (čl. 20 st. 3: "Agencija daje saglasnost za sljedeće telekomunikacione usluge") -/
  service : Service
  deriving DecidableEq, Repr

/-- significantPower = false, service = voice -/
def a0 : Features := ⟨false, .voice⟩
/-- significantPower = false, service = leasedLines -/
def a1 : Features := ⟨false, .leasedLines⟩
/-- significantPower = false, service = other -/
def a2 : Features := ⟨false, .other⟩
/-- significantPower = true, service = voice -/
def a3 : Features := ⟨true, .voice⟩
/-- significantPower = true, service = leasedLines -/
def a4 : Features := ⟨true, .leasedLines⟩
/-- significantPower = true, service = other -/
def a5 : Features := ⟨true, .other⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- what the Agency's part in the terms of business is. -/
inductive Outcome where
  /-- daje saglasnost -/
  | consent
  /-- predočavaju se Agenciji -/
  | submitted
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 20 st. 3 tač. a, its own conditions: "a) govorna telefonska usluga putem fiksne ili mobilne mreže" -/
def c20_3_a : FRule Features Outcome :=
  ⟨"čl. 20 st. 3 tač. a", [⟨fun f => decide (f.significantPower = true) && decide (f.service = .voice), .always⟩], Outcome.consent⟩
def g20_3_a : FRule Features Outcome := c20_3_a
/-- čl. 20 st. 3 tač. b, its own conditions: "b) iznajmljivanje linija" -/
def c20_3_b : FRule Features Outcome :=
  ⟨"čl. 20 st. 3 tač. b", [⟨fun f => decide (f.significantPower = true) && decide (f.service = .leasedLines), .always⟩], Outcome.consent⟩
def g20_3_b : FRule Features Outcome := c20_3_b
/-- čl. 20 st. 4, its own conditions: "Ako operater telekomunikacija nema značajnu tržišnu snagu, uslovi poslovanja i znatnije promjene tih uslova predočavaju se Agenciji prije početka pružanja usluga ili datuma stupanja promjena na snagu." -/
def c20_4 : FRule Features Outcome :=
  ⟨"čl. 20 st. 4", [⟨fun f => decide (f.significantPower = false), .always⟩], Outcome.submitted⟩
def g20_4 : FRule Features Outcome := c20_4

def rules : List (FRule Features Outcome) :=
  [g20_3_a, g20_3_b, g20_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: the terms of business of every telecommunications operator, for every service it offers. -/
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

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: values of the domain with no outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .found [[]] := by decide

theorem text_reach_c20_3_a : Text.g20_3_a.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_3_a.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_3_b : Text.g20_3_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_3_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_4 : Text.g20_4.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_4.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.StateZkom20
