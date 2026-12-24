import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsOkr26T1

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-okr-26-1.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Odluka o upravljanju kreditnim rizikom čl. 26 st. 1 Table 1, secured by acceptable collateral: the least expected credit loss of a level 3 exposure, by days past due.

* act: Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака, Službeni glasnik Republike Srpske 50/26; jurisdiction `rs`, rank `bylaw`;
  version: 50/26 as published (no amendment in the corpus).
* situation: An exposure in credit risk level 3 (Table 1, secured by acceptable collateral), by its days past due.
* measures: дани кашњења (dan; čl. 26 st. 1: "1. | дo 180 дaнa | 15%").
* gap domain: every level 3 exposure of the table's kind: st. 1 obliges the bank to record at least the loss of Table 1 or Table 2 (čl. 26 st. 1: "Банка је дужна да за изложености распоређене у ниво кредитног ризика 3 утврди и књиговодствено евидентира очекиване кредитне губитке најмање у износима дефинисаним у Тaбeли 1 или Табели 2 из овог члана.").
* reading: The two tables stand in one paragraph; rows are counted through both, the second table's header being row 7. This schedule takes the rows of one table; st. 2 says which part of an exposure falls under which.
* reading: Whole days: the bands meet ('дo 180', 'oд 181').
* not modelled (not a case): čl. 26 st. 3, "Изузетно од става 1. овог члана": an express exception from st. 1 (80 % while collection within three years is documented).
* not modelled (unsupported): čl. 26 st. 4, "не може бити нижи од 15% изложености": a floor for restructured exposures in the recovery period; compatible with a higher minimum.
* not modelled (unsupported): čl. 26 st. 5, "за трећу и сваку наредну реструктуру": 100 % by the number of restructurings, another measure; it also meets the minima of st. 1.
* not modelled (not a case): čl. 26 st. 6, "Изузетно од става 1. овог члана": an express exception from st. 1 (100 % after an unpaid guarantee protest); it also meets the minima of st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsOkr26T1

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака (Službeni glasnik Republike Srpske 50/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака",
    gazette := "Službeni glasnik Republike Srpske 50/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the least expected credit loss as a percentage of the exposure. -/
inductive Outcome where
  /-- 15% -/
  | p15
  /-- 25% -/
  | p25
  /-- 40% -/
  | p40
  /-- 60% -/
  | p60
  /-- 80% -/
  | p80
  /-- 100% -/
  | p100
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "дани кашњења", unit := "dan" }]

/-- čl. 26 st. 1 row 1, its own conditions: "1. | дo 180 дaнa | 15%" -/
def c26_1_r1 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 row 1", [⟨fun _ => true, (.atom (.cmp 0 .le 180 "dan"))⟩], Outcome.p15⟩
def g26_1_r1 : FRule Features Outcome := c26_1_r1
/-- čl. 26 st. 1 row 2, its own conditions: "2. | oд 181 дo 270 дaнa | 25%" -/
def c26_1_r2 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 181 "dan")) (.atom (.cmp 0 .le 270 "dan")))⟩], Outcome.p25⟩
def g26_1_r2 : FRule Features Outcome := c26_1_r2
/-- čl. 26 st. 1 row 3, its own conditions: "3. | oд 271 дo 365 дaнa | 40%" -/
def c26_1_r3 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 271 "dan")) (.atom (.cmp 0 .le 365 "dan")))⟩], Outcome.p40⟩
def g26_1_r3 : FRule Features Outcome := c26_1_r3
/-- čl. 26 st. 1 row 4, its own conditions: "4. | oд 366 дo 730 дaнa | 60%" -/
def c26_1_r4 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 row 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 366 "dan")) (.atom (.cmp 0 .le 730 "dan")))⟩], Outcome.p60⟩
def g26_1_r4 : FRule Features Outcome := c26_1_r4
/-- čl. 26 st. 1 row 5, its own conditions: "5. | oд 731 дo 1460 дaнa | 80%" -/
def c26_1_r5 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 row 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 731 "dan")) (.atom (.cmp 0 .le 1460 "dan")))⟩], Outcome.p80⟩
def g26_1_r5 : FRule Features Outcome := c26_1_r5
/-- čl. 26 st. 1 row 6, its own conditions: "6. | преко 1460 дaнa | 100%" -/
def c26_1_r6 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 row 6", [⟨fun _ => true, (.atom (.cmp 0 .gt 1460 "dan"))⟩], Outcome.p100⟩
def g26_1_r6 : FRule Features Outcome := c26_1_r6

def rules : List (FRule Features Outcome) :=
  [g26_1_r1, g26_1_r2, g26_1_r3, g26_1_r4, g26_1_r5, g26_1_r6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every level 3 exposure of the table's kind: st. 1 obliges the bank to record at least the loss of Table 1 or Table 2. -/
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

theorem text_reach_c26_1_r1 : Text.g26_1_r1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_r1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_r2 : Text.g26_1_r2.Holds a0 (Logic.vecFun [181]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_r2.cond a0) = .found [[181]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_r3 : Text.g26_1_r3.Holds a0 (Logic.vecFun [271]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_r3.cond a0) = .found [[271]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_r4 : Text.g26_1_r4.Holds a0 (Logic.vecFun [366]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_r4.cond a0) = .found [[366]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_r5 : Text.g26_1_r5.Holds a0 (Logic.vecFun [731]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_r5.cond a0) = .found [[731]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_r6 : Text.g26_1_r6.Holds a0 (Logic.vecFun [1461]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_r6.cond a0) = .found [[1461]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsOkr26T1
