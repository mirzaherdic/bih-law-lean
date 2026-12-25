import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsOkr27

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-okr-27.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Odluka o upravljanju kreditnim rizikom čl. 27 st. 1 Table 3: the least expected credit loss rate of trade receivables, factoring, leasing and other receivables, by days past due.

* act: Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака, Službeni glasnik Republike Srpske 50/26; jurisdiction `rs`, rank `bylaw`;
  version: 50/26 as published (no amendment in the corpus).
* situation: A trade receivable, a factoring or financial leasing receivable or another receivable of a bank that is past due in a material amount, by its days past due.
* measures: дани кашњења (dan; čl. 27 st. 1: "2. | дo 30 дaнa | 2%").
* gap domain: every receivable of the article that is past due: st. 1 obliges the bank to set at least the rate of Table 3 (čl. 27 st. 1: "(1) Бaнкa je дужнa дa стoпe oчeкивaних крeдитних губитaкa зa пoтрaживaњa oд купaцa, пoтрaживaњa пo oснoву факторинга и финансијског лизингa, те осталих потраживања утврди нajмaњe у изнoсимa кaкo je нaвeдeнo у Тaбeли 3 из овог члана.").
* reading: Rows are counted without the header. Row 1 (no delay in a material amount, 0,5%) has no count and is left out; the situation is a receivable that is past due.
* reading: Whole days: the bands meet.
* not modelled (not a case): čl. 27 st. 3, "дужна је примијенити тако утврђен већи износ": a higher amount found by the bank's own methodology prevails; the rates of st. 1 are minima.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsOkr27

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

/-- the least expected credit loss rate. -/
inductive Outcome where
  /-- 2% -/
  | p2
  /-- 5% -/
  | p5
  /-- 10% -/
  | p10
  /-- 15% -/
  | p15
  /-- 50% -/
  | p50
  /-- 75% -/
  | p75
  /-- 100% -/
  | p100
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "дани кашњења", unit := "dan" }]

/-- čl. 27 st. 1 row 2, its own conditions: "2. | дo 30 дaнa | 2%" -/
def c27_1_r2 : FRule Features Outcome :=
  ⟨"čl. 27 st. 1 row 2", [⟨fun _ => true, (.atom (.cmp 0 .le 30 "dan"))⟩], Outcome.p2⟩
def g27_1_r2 : FRule Features Outcome := c27_1_r2
/-- čl. 27 st. 1 row 3, its own conditions: "3. | oд 31 дo 60 дaнa | 5%" -/
def c27_1_r3 : FRule Features Outcome :=
  ⟨"čl. 27 st. 1 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 31 "dan")) (.atom (.cmp 0 .le 60 "dan")))⟩], Outcome.p5⟩
def g27_1_r3 : FRule Features Outcome := c27_1_r3
/-- čl. 27 st. 1 row 4, its own conditions: "4. | oд 61 дo 90 дaнa | 10%" -/
def c27_1_r4 : FRule Features Outcome :=
  ⟨"čl. 27 st. 1 row 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 61 "dan")) (.atom (.cmp 0 .le 90 "dan")))⟩], Outcome.p10⟩
def g27_1_r4 : FRule Features Outcome := c27_1_r4
/-- čl. 27 st. 1 row 5, its own conditions: "5. | oд 91 дo 120 дaнa | 15%" -/
def c27_1_r5 : FRule Features Outcome :=
  ⟨"čl. 27 st. 1 row 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 91 "dan")) (.atom (.cmp 0 .le 120 "dan")))⟩], Outcome.p15⟩
def g27_1_r5 : FRule Features Outcome := c27_1_r5
/-- čl. 27 st. 1 row 6, its own conditions: "6. | oд 121 дo 180 дaнa | 50%" -/
def c27_1_r6 : FRule Features Outcome :=
  ⟨"čl. 27 st. 1 row 6", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 121 "dan")) (.atom (.cmp 0 .le 180 "dan")))⟩], Outcome.p50⟩
def g27_1_r6 : FRule Features Outcome := c27_1_r6
/-- čl. 27 st. 1 row 7, its own conditions: "7. | од 181 до 365 дана | 75%" -/
def c27_1_r7 : FRule Features Outcome :=
  ⟨"čl. 27 st. 1 row 7", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 181 "dan")) (.atom (.cmp 0 .le 365 "dan")))⟩], Outcome.p75⟩
def g27_1_r7 : FRule Features Outcome := c27_1_r7
/-- čl. 27 st. 1 row 8, its own conditions: "8. | прeкo 365 дaнa | 100%" -/
def c27_1_r8 : FRule Features Outcome :=
  ⟨"čl. 27 st. 1 row 8", [⟨fun _ => true, (.atom (.cmp 0 .gt 365 "dan"))⟩], Outcome.p100⟩
def g27_1_r8 : FRule Features Outcome := c27_1_r8

def rules : List (FRule Features Outcome) :=
  [g27_1_r2, g27_1_r3, g27_1_r4, g27_1_r5, g27_1_r6, g27_1_r7, g27_1_r8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every receivable of the article that is past due: st. 1 obliges the bank to set at least the rate of Table 3. -/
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

theorem text_reach_c27_1_r2 : Text.g27_1_r2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_1_r2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_1_r3 : Text.g27_1_r3.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_1_r3.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_1_r4 : Text.g27_1_r4.Holds a0 (Logic.vecFun [61]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_1_r4.cond a0) = .found [[61]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_1_r5 : Text.g27_1_r5.Holds a0 (Logic.vecFun [91]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_1_r5.cond a0) = .found [[91]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_1_r6 : Text.g27_1_r6.Holds a0 (Logic.vecFun [121]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_1_r6.cond a0) = .found [[121]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_1_r7 : Text.g27_1_r7.Holds a0 (Logic.vecFun [181]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_1_r7.cond a0) = .found [[181]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_1_r8 : Text.g27_1_r8.Holds a0 (Logic.vecFun [366]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_1_r8.cond a0) = .found [[366]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsOkr27
