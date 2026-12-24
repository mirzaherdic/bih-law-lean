import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZps107

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zps-107.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o policijskim službenicima čl. 107 st. 2 (table): a police officer's annual leave in working days by years of working experience, from 2 years.

* act: Zakon o policijskim službenicima Tuzlanskog kantona, Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 7/22 (consolidated text) with 17/23 and 10/26 applied (the table as 10/26 replaced it, Cyrillic).
* situation: A police officer's paid annual leave for a year, by the officer's working experience in completed years, for the rows of the table from 'од 2 до 5 година'.
* measures: godine radnog iskustva (godina; čl. 107 st. 2 row 2: "од 2 до 5 година 24").
* gap domain: every officer with at least two years of working experience: the table fixes the leave by years, and its first row, which counts months, is outside the grid (čl. 107 st. 2: "Годишњи одмор на који полицијски службеници имају право одређује се на сљедећи начин").
* reading: 'Од 2 до 5 година' is read with both ends inclusive, as the method reads 'od' and 'do'. On that reading each row shares its upper end with the next row's lower end. If 'до' excluded its end where the next row begins with the same number, no collision would remain; the text does not say which, but its last row 'преко 26 година' leaves exactly 26 years to 'од 23 до 26 година'.
* reading: The rows are alternatives, so two numbers of days for one officer clash (Outcomes.exact).
* not modelled (unsupported): čl. 107 st. 2 row 1, "од 6 мјесеци до 2 године 22": the row counts its lower end in months and its upper end in years, and the grid never converts units. Read: exactly two years falls in this row (22 days) and in the next (24), the same question as the other shared ends; named in BIH-0685.
* not modelled (unsupported): čl. 107 st. 1, "najmanje 22, a najviše 36 radnih dana": a floor and a ceiling on the leave; every row lies between them (read).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZps107

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o policijskim službenicima Tuzlanskog kantona (Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o policijskim službenicima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of working days of leave the table gives. -/
inductive Outcome where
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

def measures : List Measure := [{ name := "godine radnog iskustva", unit := "godina" }]

/-- čl. 107 st. 2 row 2, its own conditions: "од 2 до 5 година 24" -/
def c107_2_r2 : FRule Features Outcome :=
  ⟨"čl. 107 st. 2 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 2 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d24⟩
def g107_2_r2 : FRule Features Outcome := c107_2_r2
/-- čl. 107 st. 2 row 3, its own conditions: "од 5 до 8 година 26" -/
def c107_2_r3 : FRule Features Outcome :=
  ⟨"čl. 107 st. 2 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 8 "godina")))⟩], Outcome.d26⟩
def g107_2_r3 : FRule Features Outcome := c107_2_r3
/-- čl. 107 st. 2 row 4, its own conditions: "од 8 до 11 година 28" -/
def c107_2_r4 : FRule Features Outcome :=
  ⟨"čl. 107 st. 2 row 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 8 "godina")) (.atom (.cmp 0 .le 11 "godina")))⟩], Outcome.d28⟩
def g107_2_r4 : FRule Features Outcome := c107_2_r4
/-- čl. 107 st. 2 row 5, its own conditions: "од 11 до 14 година 30" -/
def c107_2_r5 : FRule Features Outcome :=
  ⟨"čl. 107 st. 2 row 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 11 "godina")) (.atom (.cmp 0 .le 14 "godina")))⟩], Outcome.d30⟩
def g107_2_r5 : FRule Features Outcome := c107_2_r5
/-- čl. 107 st. 2 row 6, its own conditions: "од 14 до 17 година 32" -/
def c107_2_r6 : FRule Features Outcome :=
  ⟨"čl. 107 st. 2 row 6", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 14 "godina")) (.atom (.cmp 0 .le 17 "godina")))⟩], Outcome.d32⟩
def g107_2_r6 : FRule Features Outcome := c107_2_r6
/-- čl. 107 st. 2 row 7, its own conditions: "од 17 до 20 година 33" -/
def c107_2_r7 : FRule Features Outcome :=
  ⟨"čl. 107 st. 2 row 7", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 17 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d33⟩
def g107_2_r7 : FRule Features Outcome := c107_2_r7
/-- čl. 107 st. 2 row 8, its own conditions: "од 20 до 23 година 34" -/
def c107_2_r8 : FRule Features Outcome :=
  ⟨"čl. 107 st. 2 row 8", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 23 "godina")))⟩], Outcome.d34⟩
def g107_2_r8 : FRule Features Outcome := c107_2_r8
/-- čl. 107 st. 2 row 9, its own conditions: "од 23 до 26 година 35" -/
def c107_2_r9 : FRule Features Outcome :=
  ⟨"čl. 107 st. 2 row 9", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 23 "godina")) (.atom (.cmp 0 .le 26 "godina")))⟩], Outcome.d35⟩
def g107_2_r9 : FRule Features Outcome := c107_2_r9
/-- čl. 107 st. 2 row 10, its own conditions: "преко 26 година 36" -/
def c107_2_r10 : FRule Features Outcome :=
  ⟨"čl. 107 st. 2 row 10", [⟨fun _ => true, (.atom (.cmp 0 .gt 26 "godina"))⟩], Outcome.d36⟩
def g107_2_r10 : FRule Features Outcome := c107_2_r10

def rules : List (FRule Features Outcome) :=
  [g107_2_r2, g107_2_r3, g107_2_r4, g107_2_r5, g107_2_r6, g107_2_r7, g107_2_r8, g107_2_r9, g107_2_r10]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every officer with at least two years of working experience: the table fixes the leave by years, and its first row, which counts months, is outside the grid. -/
def domain : Condition := (.atom (.cmp 0 .ge 2 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 107 st. 2 row 2", "čl. 107 st. 2 row 3"),
      ([5], "čl. 107 st. 2 row 3", "čl. 107 st. 2 row 2"),
      ([8], "čl. 107 st. 2 row 3", "čl. 107 st. 2 row 4"),
      ([8], "čl. 107 st. 2 row 4", "čl. 107 st. 2 row 3"),
      ([11], "čl. 107 st. 2 row 4", "čl. 107 st. 2 row 5"),
      ([11], "čl. 107 st. 2 row 5", "čl. 107 st. 2 row 4"),
      ([14], "čl. 107 st. 2 row 5", "čl. 107 st. 2 row 6"),
      ([14], "čl. 107 st. 2 row 6", "čl. 107 st. 2 row 5"),
      ([17], "čl. 107 st. 2 row 6", "čl. 107 st. 2 row 7"),
      ([17], "čl. 107 st. 2 row 7", "čl. 107 st. 2 row 6"),
      ([20], "čl. 107 st. 2 row 7", "čl. 107 st. 2 row 8"),
      ([20], "čl. 107 st. 2 row 8", "čl. 107 st. 2 row 7"),
      ([23], "čl. 107 st. 2 row 8", "čl. 107 st. 2 row 9"),
      ([23], "čl. 107 st. 2 row 9", "čl. 107 st. 2 row 8")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c107_2_r2 : Text.g107_2_r2.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g107_2_r2.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c107_2_r3 : Text.g107_2_r3.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g107_2_r3.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c107_2_r4 : Text.g107_2_r4.Holds a0 (Logic.vecFun [8]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g107_2_r4.cond a0) = .found [[8]] by decide)
    (List.Mem.head _)

theorem text_reach_c107_2_r5 : Text.g107_2_r5.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g107_2_r5.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c107_2_r6 : Text.g107_2_r6.Holds a0 (Logic.vecFun [14]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g107_2_r6.cond a0) = .found [[14]] by decide)
    (List.Mem.head _)

theorem text_reach_c107_2_r7 : Text.g107_2_r7.Holds a0 (Logic.vecFun [17]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g107_2_r7.cond a0) = .found [[17]] by decide)
    (List.Mem.head _)

theorem text_reach_c107_2_r8 : Text.g107_2_r8.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g107_2_r8.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c107_2_r9 : Text.g107_2_r9.Holds a0 (Logic.vecFun [23]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g107_2_r9.cond a0) = .found [[23]] by decide)
    (List.Mem.head _)

theorem text_reach_c107_2_r10 : Text.g107_2_r10.Holds a0 (Logic.vecFun [27]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g107_2_r10.cond a0) = .found [[27]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's paid annual leave for a year, by the officer's working experience in completed years, for the rows of the table from 'од 2 до 5 година'. -/
structure AnnualLeave where
  /-- godine radnog iskustva, in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `AnnualLeave`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading AnnualLeave where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `AnnualLeave`. -/
def feat (s : AnnualLeave) : Features := ⟨⟩

/-- čl. 107 st. 2 row 2, a duty with no exception written elsewhere. -/
abbrev n_c107_2_r2 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 107 st. 2 row 2") Text.c107_2_r2 []

/-- čl. 107 st. 2 row 3, a duty with no exception written elsewhere. -/
abbrev n_c107_2_r3 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 107 st. 2 row 3") Text.c107_2_r3 []

/-- čl. 107 st. 2 row 4, a duty with no exception written elsewhere. -/
abbrev n_c107_2_r4 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 107 st. 2 row 4") Text.c107_2_r4 []

/-- čl. 107 st. 2 row 5, a duty with no exception written elsewhere. -/
abbrev n_c107_2_r5 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 107 st. 2 row 5") Text.c107_2_r5 []

/-- čl. 107 st. 2 row 6, a duty with no exception written elsewhere. -/
abbrev n_c107_2_r6 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 107 st. 2 row 6") Text.c107_2_r6 []

/-- čl. 107 st. 2 row 7, a duty with no exception written elsewhere. -/
abbrev n_c107_2_r7 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 107 st. 2 row 7") Text.c107_2_r7 []

/-- čl. 107 st. 2 row 8, a duty with no exception written elsewhere. -/
abbrev n_c107_2_r8 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 107 st. 2 row 8") Text.c107_2_r8 []

/-- čl. 107 st. 2 row 9, a duty with no exception written elsewhere. -/
abbrev n_c107_2_r9 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 107 st. 2 row 9") Text.c107_2_r9 []

theorem collide_c107_2_r2_c107_2_r3 : Collide n_c107_2_r2 n_c107_2_r3 ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 107 st. 2 row 2 only, one under čl. 107 st. 2 row 3 only): no
priority rule settles the collision. -/
theorem genuine_c107_2_r2_c107_2_r3 : GenuineConflictAt n_c107_2_r2 n_c107_2_r3 ⟨5⟩ :=
  ⟨collide_c107_2_r2_c107_2_r3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨2⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c107_2_r3_c107_2_r4 : Collide n_c107_2_r3 n_c107_2_r4 ⟨8⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 107 st. 2 row 3 only, one under čl. 107 st. 2 row 4 only): no
priority rule settles the collision. -/
theorem genuine_c107_2_r3_c107_2_r4 : GenuineConflictAt n_c107_2_r3 n_c107_2_r4 ⟨8⟩ :=
  ⟨collide_c107_2_r3_c107_2_r4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨9⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c107_2_r4_c107_2_r5 : Collide n_c107_2_r4 n_c107_2_r5 ⟨11⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 107 st. 2 row 4 only, one under čl. 107 st. 2 row 5 only): no
priority rule settles the collision. -/
theorem genuine_c107_2_r4_c107_2_r5 : GenuineConflictAt n_c107_2_r4 n_c107_2_r5 ⟨11⟩ :=
  ⟨collide_c107_2_r4_c107_2_r5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨8⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨12⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c107_2_r5_c107_2_r6 : Collide n_c107_2_r5 n_c107_2_r6 ⟨14⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 107 st. 2 row 5 only, one under čl. 107 st. 2 row 6 only): no
priority rule settles the collision. -/
theorem genuine_c107_2_r5_c107_2_r6 : GenuineConflictAt n_c107_2_r5 n_c107_2_r6 ⟨14⟩ :=
  ⟨collide_c107_2_r5_c107_2_r6, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c107_2_r6_c107_2_r7 : Collide n_c107_2_r6 n_c107_2_r7 ⟨17⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 107 st. 2 row 6 only, one under čl. 107 st. 2 row 7 only): no
priority rule settles the collision. -/
theorem genuine_c107_2_r6_c107_2_r7 : GenuineConflictAt n_c107_2_r6 n_c107_2_r7 ⟨17⟩ :=
  ⟨collide_c107_2_r6_c107_2_r7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨14⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨18⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c107_2_r7_c107_2_r8 : Collide n_c107_2_r7 n_c107_2_r8 ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 107 st. 2 row 7 only, one under čl. 107 st. 2 row 8 only): no
priority rule settles the collision. -/
theorem genuine_c107_2_r7_c107_2_r8 : GenuineConflictAt n_c107_2_r7 n_c107_2_r8 ⟨20⟩ :=
  ⟨collide_c107_2_r7_c107_2_r8, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨17⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c107_2_r8_c107_2_r9 : Collide n_c107_2_r8 n_c107_2_r9 ⟨23⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 107 st. 2 row 8 only, one under čl. 107 st. 2 row 9 only): no
priority rule settles the collision. -/
theorem genuine_c107_2_r8_c107_2_r9 : GenuineConflictAt n_c107_2_r8 n_c107_2_r9 ⟨23⟩ :=
  ⟨collide_c107_2_r8_c107_2_r9, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨20⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨24⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.TkZps107
