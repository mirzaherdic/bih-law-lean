import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskKup16

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-kup-16.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK collective agreement for the police čl. 16 st. 2: working days of annual leave by completed years of insurance.

* act: Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 13/24; jurisdiction `canton-unsko-sanski`, rank `bylaw`;
  version: 13/24 as published.
* situation: The annual leave of one police officer with at least six months of insurance (čl. 16 st. 2), by completed years of insurance.
* measures: staž osiguranja (navršene godine) (godina; čl. 16 st. 2: "Godine staža osiguranja | Radni dani").
* gap domain: every police officer with at least six months of insurance: the first row of the table begins there (čl. 16 st. 2: "Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli:").
* reading: The rows are read in completed years: an officer with two years and seven months has two completed years, the first row. Read in months the table would leave the time between the end of one row and the start of the next (25 to 35 months, and so on) without a row; čl. 16 st. 1 would still give at least 22 days.
* reading: The first row starts at six months; below that the table gives nothing, and the grid, which counts in years, takes the six months as part of the domain.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskKup16

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 13/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of working days of annual leave čl. 16 st. 2 gives. -/
inductive Outcome where
  /-- 22 -/
  | d22
  /-- 24 -/
  | d24
  /-- 26 -/
  | d26
  /-- 28 -/
  | d28
  /-- 30 -/
  | d30
  /-- 32 -/
  | d32
  /-- 33 -/
  | d33
  /-- 34 -/
  | d34
  /-- 35 -/
  | d35
  /-- 36 -/
  | d36
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "staž osiguranja (navršene godine)", unit := "godina" }]

/-- čl. 16 st. 2 row 1, its own conditions: "Od 6 mjeseci do 2 godine | 22" -/
def c16_2_r1 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 1", [⟨fun _ => true, (.atom (.cmp 0 .le 2 "godina"))⟩], Outcome.d22⟩
def g16_2_r1 : FRule Features Outcome := c16_2_r1
/-- čl. 16 st. 2 row 2, its own conditions: "Od 3 do 5 godina | 24" -/
def c16_2_r2 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d24⟩
def g16_2_r2 : FRule Features Outcome := c16_2_r2
/-- čl. 16 st. 2 row 3, its own conditions: "Od 6 do 8 godina | 26" -/
def c16_2_r3 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 6 "godina")) (.atom (.cmp 0 .le 8 "godina")))⟩], Outcome.d26⟩
def g16_2_r3 : FRule Features Outcome := c16_2_r3
/-- čl. 16 st. 2 row 4, its own conditions: "Od 9 do 11 godina | 28" -/
def c16_2_r4 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 9 "godina")) (.atom (.cmp 0 .le 11 "godina")))⟩], Outcome.d28⟩
def g16_2_r4 : FRule Features Outcome := c16_2_r4
/-- čl. 16 st. 2 row 5, its own conditions: "Od 12 do 14 godina | 30" -/
def c16_2_r5 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "godina")) (.atom (.cmp 0 .le 14 "godina")))⟩], Outcome.d30⟩
def g16_2_r5 : FRule Features Outcome := c16_2_r5
/-- čl. 16 st. 2 row 6, its own conditions: "Od 15 do 17 godina | 32" -/
def c16_2_r6 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 6", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 17 "godina")))⟩], Outcome.d32⟩
def g16_2_r6 : FRule Features Outcome := c16_2_r6
/-- čl. 16 st. 2 row 7, its own conditions: "Od 18 do 20 godina | 33" -/
def c16_2_r7 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 7", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 18 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d33⟩
def g16_2_r7 : FRule Features Outcome := c16_2_r7
/-- čl. 16 st. 2 row 8, its own conditions: "Od 21 do 23 godina | 34" -/
def c16_2_r8 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 8", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 21 "godina")) (.atom (.cmp 0 .le 23 "godina")))⟩], Outcome.d34⟩
def g16_2_r8 : FRule Features Outcome := c16_2_r8
/-- čl. 16 st. 2 row 9, its own conditions: "Od 24 do 26 godina | 35" -/
def c16_2_r9 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 9", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 24 "godina")) (.atom (.cmp 0 .le 26 "godina")))⟩], Outcome.d35⟩
def g16_2_r9 : FRule Features Outcome := c16_2_r9
/-- čl. 16 st. 2 row 10, its own conditions: "Od 27 godina i više | 36" -/
def c16_2_r10 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 10", [⟨fun _ => true, (.atom (.cmp 0 .ge 27 "godina"))⟩], Outcome.d36⟩
def g16_2_r10 : FRule Features Outcome := c16_2_r10

def rules : List (FRule Features Outcome) :=
  [g16_2_r1, g16_2_r2, g16_2_r3, g16_2_r4, g16_2_r5, g16_2_r6, g16_2_r7, g16_2_r8, g16_2_r9, g16_2_r10]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every police officer with at least six months of insurance: the first row of the table begins there. -/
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

theorem text_reach_c16_2_r1 : Text.g16_2_r1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r2 : Text.g16_2_r2.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r2.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r3 : Text.g16_2_r3.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r3.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r4 : Text.g16_2_r4.Holds a0 (Logic.vecFun [9]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r4.cond a0) = .found [[9]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r5 : Text.g16_2_r5.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r5.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r6 : Text.g16_2_r6.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r6.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r7 : Text.g16_2_r7.Holds a0 (Logic.vecFun [18]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r7.cond a0) = .found [[18]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r8 : Text.g16_2_r8.Holds a0 (Logic.vecFun [21]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r8.cond a0) = .found [[21]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r9 : Text.g16_2_r9.Holds a0 (Logic.vecFun [24]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r9.cond a0) = .found [[24]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r10 : Text.g16_2_r10.Holds a0 (Logic.vecFun [27]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r10.cond a0) = .found [[27]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskKup16
