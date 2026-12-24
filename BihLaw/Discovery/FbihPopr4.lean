import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPopr4

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-popr-4.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o obrascima prijave rođenja djeteta čl. 4 st. 2: the form on which a birth is reported.

* act: Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti, Službene novine Federacije BiH 68/12, 83/14; jurisdiction `fbih`, rank `bylaw`;
  version: 68/12 with 83/14 applied here (no official consolidated text).
* situation: The birth of a child in the Federation, by whether it happened in a health institution and whether a doctor or midwife was present.
* measures: .
* feature `inInstitution` (yes/no): rođenje u zdravstvenoj ustanovi (čl. 4 st. 2: "Prijava o rođenju djeteta u zdravstvenoj ustanovi").
* feature `attended` (yes/no): prisustvo ljekara ili babice (čl. 4 st. 2: "bez prisustva ljekara ili babice").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every birth of a child, in a health institution or outside one (čl. 1: "obrasci prijave rođenja djeteta u zdravstvenoj ustanovi i van zdravstvene ustanove radi upisa u matične knjige rođenih").
* reading: A birth in a health institution is reported on Obrazac 1 whether or not staff were present: the first half of čl. 4 st. 2 has no further condition.
* reading: Birth in transport (čl. 7 st. 2) is a birth outside an institution here; čl. 7 st. 2 mentions Obrazac 1 only for the place where the mother's residence is entered.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPopr4

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti (Službene novine Federacije BiH 68/12, 83/14). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti",
    gazette := "Službene novine Federacije BiH 68/12, 83/14", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- rođenje u zdravstvenoj ustanovi (čl. 4 st. 2: "Prijava o rođenju djeteta u zdravstvenoj ustanovi") -/
  inInstitution : Bool
  /-- prisustvo ljekara ili babice (čl. 4 st. 2: "bez prisustva ljekara ili babice") -/
  attended : Bool
  deriving DecidableEq, Repr

/-- inInstitution = false, attended = false -/
def a0 : Features := ⟨false, false⟩
/-- inInstitution = false, attended = true -/
def a1 : Features := ⟨false, true⟩
/-- inInstitution = true, attended = false -/
def a2 : Features := ⟨true, false⟩
/-- inInstitution = true, attended = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the form on which the report of the birth is issued. -/
inductive Outcome where
  /-- Obrascu broj 1 -/
  | obrazac1
  /-- Obrascu broj 2 -/
  | obrazac2
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4 st. 2, its own conditions: "Prijava o rođenju djeteta u zdravstvenoj ustanovi izdaje se na Obrascu broj 1" -/
def c4_2 : FRule Features Outcome :=
  ⟨"čl. 4 st. 2", [⟨fun f => decide (f.inInstitution = true), .always⟩], Outcome.obrazac1⟩
def g4_2 : FRule Features Outcome := c4_2
/-- čl. 4, its own conditions: "prijava o rođenju djeteta van zdravstvene ustanove bez prisustva ljekara ili babice izdaje se na Obrascu broj 2" -/
def c4 : FRule Features Outcome :=
  ⟨"čl. 4", [⟨fun f => decide (f.inInstitution = false) && decide (f.attended = false), .always⟩], Outcome.obrazac2⟩
def g4 : FRule Features Outcome := c4

def rules : List (FRule Features Outcome) :=
  [g4_2, g4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every birth of a child, in a health institution or outside one. -/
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

/-- Text, a1: values of the domain with no outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .found [[]] := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

theorem text_reach_c4_2 : Text.g4_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4 : Text.g4.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihPopr4
