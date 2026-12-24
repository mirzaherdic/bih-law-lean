import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsOik60

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-oik-60.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Odluka o izračunavanju kapitala banaka čl. 60 st. 1–2: the risk weight table for a rated exposure to an institution, by residual maturity.

* act: Одлука о израчунавању капитала банака, Službeni glasnik Republike Srpske 6/24, 70/26; jurisdiction `rs`, rank `bylaw`;
  version: 6/24 with 70/26 applied in corpus/.
* situation: An exposure to an institution with a credit assessment of a nominated ECAI, by its residual maturity in months.
* measures: преостали рок до доспијећа (mjesec; čl. 60 st. 1: "чији је преостали рок до доспијећа дужи од три мјесеца").
* gap domain: every exposure to an institution with a credit assessment of a nominated ECAI (the article's heading: exposures to rated institutions): st. 1 and 2 give a table by residual maturity (čl. 60 st. 1: "Изложеностима према институцијама чији је преостали рок до доспијећа дужи од три мјесеца и за које постоји кредитна процјена одабраног ECAI-ја додјељује се пондер ризика наведен у Табели 3").
* reading: 'дужи од три мјесеца' is above three and 'једнак или краћи од три мјесеца' at most three: the two meet in any unit.
* not modelled (unsupported): čl. 60 st. 3, "Однос између третмана краткорочне кредитне процјене из члана 68. ове одлуке и општег повлаштеног третмана за краткорочне изложености": orders the short-term assessment (čl. 68) and st. 2 expressly, by comparing two risk weights.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsOik60

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Одлука о израчунавању капитала банака (Službeni glasnik Republike Srpske 6/24, 70/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о израчунавању капитала банака",
    gazette := "Službeni glasnik Republike Srpske 6/24, 70/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the table that gives the risk weight. -/
inductive Outcome where
  /-- у Табели 3 -/
  | table3
  /-- у Табели 4 -/
  | table4
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "преостали рок до доспијећа", unit := "mjesec" }]

/-- čl. 60 st. 1, its own conditions: "Изложеностима према институцијама чији је преостали рок до доспијећа дужи од три мјесеца и за које постоји кредитна процјена одабраног ECAI-ја додјељује се пондер ризика наведен у Табели 3" -/
def c60_1 : FRule Features Outcome :=
  ⟨"čl. 60 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "mjesec"))⟩], Outcome.table3⟩
def g60_1 : FRule Features Outcome := c60_1
/-- čl. 60 st. 2, its own conditions: "Изложеностима према институцијама чији је преостали рок до доспијећа једнак или краћи од три мјесеца и за које постоји кредитна процјена одабраног ECAI-ја додјељује се пондер ризика наведен у Табели 4" -/
def c60_2 : FRule Features Outcome :=
  ⟨"čl. 60 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "mjesec"))⟩], Outcome.table4⟩
def g60_2 : FRule Features Outcome := c60_2

def rules : List (FRule Features Outcome) :=
  [g60_1, g60_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every exposure to an institution with a credit assessment of a nominated ECAI (the article's heading: exposures to rated institutions): st. 1 and 2 give a table by residual maturity. -/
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

theorem text_reach_c60_1 : Text.g60_1.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g60_1.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c60_2 : Text.g60_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g60_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsOik60
