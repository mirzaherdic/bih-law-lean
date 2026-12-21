import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhZps101

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-zps-101.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZZH Zakon o policijskim službenicima čl. 101 st. 2 (table, 21/21): a police officer's annual leave in working days by years of working experience (godine radnog iskustva), from 3 years.

* act: Zakon o policijskim službenicima Županije Zapadnohercegovačke, Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: the corpus text of 8/07 with the amending laws to 2/25 applied (čl. 101 st. 2 with the leave days of its table as set by 21/21 čl. 6).
* situation: A police officer's paid annual leave for a year (čl. 101 st. 1), by the officer's working experience in completed years, for the rows of the table of st. 2 from 'Od 3 do 5 godina'.
* measures: godine radnog iskustva (godina; čl. 101 st. 2 row 2: "Od 3 do 5 godina | 21").
* gap domain: every officer with at least three years of working experience: the table of st. 2 fixes the leave 'kako slijedi u tabeli' by years of working experience; its first row ('Od 6 mjeseci do 3 godine', 20 days) counts months and years and is outside the grid, so the domain starts at 3 years, where the second row begins (čl. 101 st. 2: "Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli:").
* reading: Working experience (godine radnog iskustva) in completed years. 'Od 3 do 5 godina' is read as the method reads 'od' (from, ge) and 'do' (up to, le): both ends inclusive. On that reading each row shares its upper end with the next row's lower end (5, 7, 10, 12, 15 and 20 years). The other reading, 'do' exclusive where the next row begins with the same number, removes every collision; the text does not say which it means (the table as 21/21 čl. 6 set its days; the row bounds are those of 8/07).
* reading: 'Preko 25 godina' is above 25 (gt, MH-508); 'Od 20 do 25 godina' ends at 25 inclusive, so 25 years falls in that row only.
* reading: The outcome is the number of working days of leave the table fixes for the officer; two different numbers for one officer and year clash (Outcomes.exact): the rows are alternatives (an officer is in one row).
* reading: A row of the table is cited as 'čl. 101 st. 2 row N' (run.py since MH-216: the N-th line of cells after the header 'Godine radnog iskustva | Radni dani'); a finding cites the paragraph 'čl. 101 st. 2' and quotes the row.
* not modelled (unsupported): čl. 101 st. 2 row 1, "Od 6 mjeseci do 3 godine | 20": the row counts its lower end in months and its upper end in years; the grid never converts units (a month is not a twelfth of a year for run.py), so the row cannot be put on the measure 'godina'. Read: on the inclusive reading of 'do 3 godine' and 'Od 3', exactly three years falls in this row (20 days) and in the next (21 days), the same question as the shared ends the grid searches; recorded in the same finding's explanation, not apart.
* not modelled (unsupported): čl. 101 st. 1, "Policijski službenici imaju pravo na najmanje 20 a najviše 30 radnih dana plaćenoga godišnjeg odmora, ovisno od dužine radnog iskustva.": a floor and a ceiling on the leave; every row of st. 2 lies between 20 and 30, so st. 1 and the table agree (read); the grid takes no bound on the outcome here.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhZps101

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o policijskim službenicima Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of working days of paid annual leave the table of st. 2 gives. -/
inductive Outcome where
  /-- 21 -/
  | d21
  /-- 22 -/
  | d22
  /-- 23 -/
  | d23
  /-- 24 -/
  | d24
  /-- 25 -/
  | d25
  /-- 27 -/
  | d27
  /-- 29 -/
  | d29
  /-- 30 -/
  | d30
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "godine radnog iskustva", unit := "godina" }]

/-- čl. 101 st. 2 row 2, its own conditions: "Od 3 do 5 godina | 21" -/
def c101_2_r2 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d21⟩
def g101_2_r2 : FRule Features Outcome := c101_2_r2
/-- čl. 101 st. 2 row 3, its own conditions: "Od 5 do 7 godina | 22" -/
def c101_2_r3 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 7 "godina")))⟩], Outcome.d22⟩
def g101_2_r3 : FRule Features Outcome := c101_2_r3
/-- čl. 101 st. 2 row 4, its own conditions: "Od 7 do 10 godina | 23" -/
def c101_2_r4 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 7 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.d23⟩
def g101_2_r4 : FRule Features Outcome := c101_2_r4
/-- čl. 101 st. 2 row 5, its own conditions: "Od 10 do 12 godina | 24" -/
def c101_2_r5 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 12 "godina")))⟩], Outcome.d24⟩
def g101_2_r5 : FRule Features Outcome := c101_2_r5
/-- čl. 101 st. 2 row 6, its own conditions: "Od 12 do 15 godina | 25" -/
def c101_2_r6 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 6", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.d25⟩
def g101_2_r6 : FRule Features Outcome := c101_2_r6
/-- čl. 101 st. 2 row 7, its own conditions: "Od 15 do 20 godina | 27" -/
def c101_2_r7 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 7", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d27⟩
def g101_2_r7 : FRule Features Outcome := c101_2_r7
/-- čl. 101 st. 2 row 8, its own conditions: "Od 20 do 25 godina | 29" -/
def c101_2_r8 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 8", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.d29⟩
def g101_2_r8 : FRule Features Outcome := c101_2_r8
/-- čl. 101 st. 2 row 9, its own conditions: "Preko 25 godina | 30" -/
def c101_2_r9 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 9", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.d30⟩
def g101_2_r9 : FRule Features Outcome := c101_2_r9

def rules : List (FRule Features Outcome) :=
  [g101_2_r2, g101_2_r3, g101_2_r4, g101_2_r5, g101_2_r6, g101_2_r7, g101_2_r8, g101_2_r9]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every officer with at least three years of working experience: the table of st. 2 fixes the leave 'kako slijedi u tabeli' by years of working experience; its first row ('Od 6 mjeseci do 3 godine', 20 days) counts months and years and is outside the grid, so the domain starts at 3 years, where the second row begins. -/
def domain : Condition := (.atom (.cmp 0 .ge 3 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 101 st. 2 row 2", "čl. 101 st. 2 row 3"),
      ([5], "čl. 101 st. 2 row 3", "čl. 101 st. 2 row 2"),
      ([7], "čl. 101 st. 2 row 3", "čl. 101 st. 2 row 4"),
      ([7], "čl. 101 st. 2 row 4", "čl. 101 st. 2 row 3"),
      ([10], "čl. 101 st. 2 row 4", "čl. 101 st. 2 row 5"),
      ([10], "čl. 101 st. 2 row 5", "čl. 101 st. 2 row 4"),
      ([12], "čl. 101 st. 2 row 5", "čl. 101 st. 2 row 6"),
      ([12], "čl. 101 st. 2 row 6", "čl. 101 st. 2 row 5"),
      ([15], "čl. 101 st. 2 row 6", "čl. 101 st. 2 row 7"),
      ([15], "čl. 101 st. 2 row 7", "čl. 101 st. 2 row 6"),
      ([20], "čl. 101 st. 2 row 7", "čl. 101 st. 2 row 8"),
      ([20], "čl. 101 st. 2 row 8", "čl. 101 st. 2 row 7")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c101_2_r2 : Text.g101_2_r2.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r2.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r3 : Text.g101_2_r3.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r3.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r4 : Text.g101_2_r4.Holds a0 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r4.cond a0) = .found [[7]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r5 : Text.g101_2_r5.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r5.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r6 : Text.g101_2_r6.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r6.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r7 : Text.g101_2_r7.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r7.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r8 : Text.g101_2_r8.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r8.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r9 : Text.g101_2_r9.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r9.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's paid annual leave for a year (čl. 101 st. 1), by the officer's working experience in completed years, for the rows of the table of st. 2 from 'Od 3 do 5 godina'. -/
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

/-- čl. 101 st. 2 row 2, a duty with no exception written elsewhere. -/
abbrev n_c101_2_r2 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 row 2") Text.c101_2_r2 []

/-- čl. 101 st. 2 row 3, a duty with no exception written elsewhere. -/
abbrev n_c101_2_r3 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 row 3") Text.c101_2_r3 []

/-- čl. 101 st. 2 row 4, a duty with no exception written elsewhere. -/
abbrev n_c101_2_r4 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 row 4") Text.c101_2_r4 []

/-- čl. 101 st. 2 row 5, a duty with no exception written elsewhere. -/
abbrev n_c101_2_r5 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 row 5") Text.c101_2_r5 []

/-- čl. 101 st. 2 row 6, a duty with no exception written elsewhere. -/
abbrev n_c101_2_r6 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 row 6") Text.c101_2_r6 []

/-- čl. 101 st. 2 row 7, a duty with no exception written elsewhere. -/
abbrev n_c101_2_r7 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 row 7") Text.c101_2_r7 []

/-- čl. 101 st. 2 row 8, a duty with no exception written elsewhere. -/
abbrev n_c101_2_r8 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 row 8") Text.c101_2_r8 []

theorem collide_c101_2_r2_c101_2_r3 : Collide n_c101_2_r2 n_c101_2_r3 ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 2 only, one under čl. 101 st. 2 row 3 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r2_c101_2_r3 : GenuineConflictAt n_c101_2_r2 n_c101_2_r3 ⟨5⟩ :=
  ⟨collide_c101_2_r2_c101_2_r3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r3_c101_2_r4 : Collide n_c101_2_r3 n_c101_2_r4 ⟨7⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 3 only, one under čl. 101 st. 2 row 4 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r3_c101_2_r4 : GenuineConflictAt n_c101_2_r3 n_c101_2_r4 ⟨7⟩ :=
  ⟨collide_c101_2_r3_c101_2_r4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨8⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r4_c101_2_r5 : Collide n_c101_2_r4 n_c101_2_r5 ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 4 only, one under čl. 101 st. 2 row 5 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r4_c101_2_r5 : GenuineConflictAt n_c101_2_r4 n_c101_2_r5 ⟨10⟩ :=
  ⟨collide_c101_2_r4_c101_2_r5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨7⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r5_c101_2_r6 : Collide n_c101_2_r5 n_c101_2_r6 ⟨12⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 5 only, one under čl. 101 st. 2 row 6 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r5_c101_2_r6 : GenuineConflictAt n_c101_2_r5 n_c101_2_r6 ⟨12⟩ :=
  ⟨collide_c101_2_r5_c101_2_r6, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨13⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r6_c101_2_r7 : Collide n_c101_2_r6 n_c101_2_r7 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 6 only, one under čl. 101 st. 2 row 7 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r6_c101_2_r7 : GenuineConflictAt n_c101_2_r6 n_c101_2_r7 ⟨15⟩ :=
  ⟨collide_c101_2_r6_c101_2_r7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r7_c101_2_r8 : Collide n_c101_2_r7 n_c101_2_r8 ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 7 only, one under čl. 101 st. 2 row 8 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r7_c101_2_r8 : GenuineConflictAt n_c101_2_r7 n_c101_2_r8 ⟨20⟩ :=
  ⟨collide_c101_2_r7_c101_2_r8, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZzhZps101
