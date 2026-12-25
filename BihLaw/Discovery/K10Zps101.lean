import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Zps101

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-zps-101.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 Zakon o policijskim službenicima čl. 101 st. 2 (table): a police officer's annual leave in working days by years of service (godine radnog staža), from 2 years.

* act: Zakon o policijskim službenicima Kantona 10, Narodne novine Hercegbosanske županije 11/23, 10/26; jurisdiction `canton-10`, rank `law`;
  version: the corpus text of 11/23 with 10/26 applied (MH-1686).
* situation: A police officer's paid annual leave for a year (čl. 101 st. 1), by the officer's length of service in completed years, for the rows of the table of st. 2 from 'od 2 do 4 godine'.
* measures: godine radnog staža (godina; čl. 101 st. 2 row 2: "od 2 do 4 godine 22").
* gap domain: every officer with at least two years of service: the table of st. 2 fixes the leave 'kako slijedi u tabeli' by years of service; its first row ('od 6 mjeseci do 2 godine', 20 days) counts months and years and is outside the grid, so the domain starts at 2 years, where the second row begins (čl. 101 st. 2: "Godišnji odmor na koji policijski službenici imaju pravo određen je kako slijedi u tabeli:").
* reading: Length of service (godine radnog staža) in completed years. 'od 2 do 4 godine' is read as the method reads 'od' (from, ge) and 'do' (up to, le): both ends inclusive. On that reading each row shares its upper end with the next row's lower end (4, 6, 8, 10, 12, 15, 18, 20 and 23 years). The other reading, 'do' exclusive where the next row begins with the same number, removes every collision; the text does not say which it means.
* reading: 'preko 25 godina' is above 25 (gt, MH-508); 'od 23 do 25 godina' ends at 25 inclusive, so 25 years falls in that row only.
* reading: The outcome is the number of working days of leave the table fixes for the officer; two different numbers for one officer and year clash (Outcomes.exact): the rows are alternatives (an officer is in one row). St. 1 ('najmanje 20, a najviše 36 dana') bounds the table and agrees with every row.
* reading: The text layer gives the table as one run of cells (meta.json: 'come out of the text layer as one run of cells and are kept so'); the rows are declared in `table_rows` (header 'Godine radnog staža Radni dani', then each row's years and days), which run.py checks make up the run exactly (MH-234), and cited 'čl. 101 st. 2 row N'; a finding cites the paragraph 'čl. 101 st. 2' and quotes the row.
* not modelled (unsupported): čl. 101 st. 2 row 1, "od 6 mjeseci do 2 godine 20": the row counts its lower end in months and its upper end in years; the grid never converts units, so the row cannot be put on the measure 'godina'. Read: on the inclusive reading of 'do 2 godine' and 'od 2', exactly two years falls in this row (20 days) and in the next (22 days), the same question as the shared ends the grid searches; named in the same finding, not apart.
* not modelled (unsupported): čl. 101 st. 1, "Policijski službenici imaju pravo na najmanje 20, a najviše 36 dana plaćenog godišnjeg odmora, ovisno od dužine radnog staža": a floor and a ceiling on the leave; every row of st. 2 lies between 20 and 36, so st. 1 and the table agree (read); the grid takes no bound on the outcome here.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Zps101

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o policijskim službenicima Kantona 10 (Narodne novine Hercegbosanske županije 11/23, 10/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o policijskim službenicima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26", article }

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
  /-- 22 -/
  | d22
  /-- 24 -/
  | d24
  /-- 25 -/
  | d25
  /-- 26 -/
  | d26
  /-- 27 -/
  | d27
  /-- 28 -/
  | d28
  /-- 29 -/
  | d29
  /-- 30 -/
  | d30
  /-- 32 -/
  | d32
  /-- 34 -/
  | d34
  /-- 36 -/
  | d36
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "godine radnog staža", unit := "godina" }]

/-- čl. 101 st. 2 row 2, its own conditions: "od 2 do 4 godine 22" -/
def c101_2_r2 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 2 "godina")) (.atom (.cmp 0 .le 4 "godina")))⟩], Outcome.d22⟩
def g101_2_r2 : FRule Features Outcome := c101_2_r2
/-- čl. 101 st. 2 row 3, its own conditions: "od 4 do 6 godina 24" -/
def c101_2_r3 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 4 "godina")) (.atom (.cmp 0 .le 6 "godina")))⟩], Outcome.d24⟩
def g101_2_r3 : FRule Features Outcome := c101_2_r3
/-- čl. 101 st. 2 row 4, its own conditions: "od 6 do 8 godina 25" -/
def c101_2_r4 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 6 "godina")) (.atom (.cmp 0 .le 8 "godina")))⟩], Outcome.d25⟩
def g101_2_r4 : FRule Features Outcome := c101_2_r4
/-- čl. 101 st. 2 row 5, its own conditions: "od 8 do 10 godina 26" -/
def c101_2_r5 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 8 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.d26⟩
def g101_2_r5 : FRule Features Outcome := c101_2_r5
/-- čl. 101 st. 2 row 6, its own conditions: "od 10 do 12 godina 27" -/
def c101_2_r6 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 6", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 12 "godina")))⟩], Outcome.d27⟩
def g101_2_r6 : FRule Features Outcome := c101_2_r6
/-- čl. 101 st. 2 row 7, its own conditions: "od 12 do 15 godina 28" -/
def c101_2_r7 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 7", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.d28⟩
def g101_2_r7 : FRule Features Outcome := c101_2_r7
/-- čl. 101 st. 2 row 8, its own conditions: "od 15 do 18 godina 29" -/
def c101_2_r8 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 8", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 18 "godina")))⟩], Outcome.d29⟩
def g101_2_r8 : FRule Features Outcome := c101_2_r8
/-- čl. 101 st. 2 row 9, its own conditions: "od 18 do 20 godina 30" -/
def c101_2_r9 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 9", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 18 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d30⟩
def g101_2_r9 : FRule Features Outcome := c101_2_r9
/-- čl. 101 st. 2 row 10, its own conditions: "od 20 do 23 godina 32" -/
def c101_2_r10 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 10", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 23 "godina")))⟩], Outcome.d32⟩
def g101_2_r10 : FRule Features Outcome := c101_2_r10
/-- čl. 101 st. 2 row 11, its own conditions: "od 23 do 25 godina 34" -/
def c101_2_r11 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 11", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 23 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.d34⟩
def g101_2_r11 : FRule Features Outcome := c101_2_r11
/-- čl. 101 st. 2 row 12, its own conditions: "preko 25 godina 36" -/
def c101_2_r12 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 row 12", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.d36⟩
def g101_2_r12 : FRule Features Outcome := c101_2_r12

def rules : List (FRule Features Outcome) :=
  [g101_2_r2, g101_2_r3, g101_2_r4, g101_2_r5, g101_2_r6, g101_2_r7, g101_2_r8, g101_2_r9, g101_2_r10, g101_2_r11, g101_2_r12]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every officer with at least two years of service: the table of st. 2 fixes the leave 'kako slijedi u tabeli' by years of service; its first row ('od 6 mjeseci do 2 godine', 20 days) counts months and years and is outside the grid, so the domain starts at 2 years, where the second row begins. -/
def domain : Condition := (.atom (.cmp 0 .ge 2 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([4], "čl. 101 st. 2 row 2", "čl. 101 st. 2 row 3"),
      ([4], "čl. 101 st. 2 row 3", "čl. 101 st. 2 row 2"),
      ([6], "čl. 101 st. 2 row 3", "čl. 101 st. 2 row 4"),
      ([6], "čl. 101 st. 2 row 4", "čl. 101 st. 2 row 3"),
      ([8], "čl. 101 st. 2 row 4", "čl. 101 st. 2 row 5"),
      ([8], "čl. 101 st. 2 row 5", "čl. 101 st. 2 row 4"),
      ([10], "čl. 101 st. 2 row 5", "čl. 101 st. 2 row 6"),
      ([10], "čl. 101 st. 2 row 6", "čl. 101 st. 2 row 5"),
      ([12], "čl. 101 st. 2 row 6", "čl. 101 st. 2 row 7"),
      ([12], "čl. 101 st. 2 row 7", "čl. 101 st. 2 row 6"),
      ([15], "čl. 101 st. 2 row 7", "čl. 101 st. 2 row 8"),
      ([15], "čl. 101 st. 2 row 8", "čl. 101 st. 2 row 7"),
      ([18], "čl. 101 st. 2 row 8", "čl. 101 st. 2 row 9"),
      ([18], "čl. 101 st. 2 row 9", "čl. 101 st. 2 row 8"),
      ([20], "čl. 101 st. 2 row 9", "čl. 101 st. 2 row 10"),
      ([20], "čl. 101 st. 2 row 10", "čl. 101 st. 2 row 9"),
      ([23], "čl. 101 st. 2 row 10", "čl. 101 st. 2 row 11"),
      ([23], "čl. 101 st. 2 row 11", "čl. 101 st. 2 row 10")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c101_2_r2 : Text.g101_2_r2.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r2.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r3 : Text.g101_2_r3.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r3.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r4 : Text.g101_2_r4.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r4.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r5 : Text.g101_2_r5.Holds a0 (Logic.vecFun [8]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r5.cond a0) = .found [[8]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r6 : Text.g101_2_r6.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r6.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r7 : Text.g101_2_r7.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r7.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r8 : Text.g101_2_r8.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r8.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r9 : Text.g101_2_r9.Holds a0 (Logic.vecFun [18]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r9.cond a0) = .found [[18]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r10 : Text.g101_2_r10.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r10.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r11 : Text.g101_2_r11.Holds a0 (Logic.vecFun [23]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r11.cond a0) = .found [[23]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_r12 : Text.g101_2_r12.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_r12.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's paid annual leave for a year (čl. 101 st. 1), by the officer's length of service in completed years, for the rows of the table of st. 2 from 'od 2 do 4 godine'. -/
structure AnnualLeave where
  /-- godine radnog staža, in godina -/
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

/-- čl. 101 st. 2 row 9, a duty with no exception written elsewhere. -/
abbrev n_c101_2_r9 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 row 9") Text.c101_2_r9 []

/-- čl. 101 st. 2 row 10, a duty with no exception written elsewhere. -/
abbrev n_c101_2_r10 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 row 10") Text.c101_2_r10 []

/-- čl. 101 st. 2 row 11, a duty with no exception written elsewhere. -/
abbrev n_c101_2_r11 : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 row 11") Text.c101_2_r11 []

theorem collide_c101_2_r2_c101_2_r3 : Collide n_c101_2_r2 n_c101_2_r3 ⟨4⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 2 only, one under čl. 101 st. 2 row 3 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r2_c101_2_r3 : GenuineConflictAt n_c101_2_r2 n_c101_2_r3 ⟨4⟩ :=
  ⟨collide_c101_2_r2_c101_2_r3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨2⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r3_c101_2_r4 : Collide n_c101_2_r3 n_c101_2_r4 ⟨6⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 3 only, one under čl. 101 st. 2 row 4 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r3_c101_2_r4 : GenuineConflictAt n_c101_2_r3 n_c101_2_r4 ⟨6⟩ :=
  ⟨collide_c101_2_r3_c101_2_r4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨4⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨7⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r4_c101_2_r5 : Collide n_c101_2_r4 n_c101_2_r5 ⟨8⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 4 only, one under čl. 101 st. 2 row 5 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r4_c101_2_r5 : GenuineConflictAt n_c101_2_r4 n_c101_2_r5 ⟨8⟩ :=
  ⟨collide_c101_2_r4_c101_2_r5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨9⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r5_c101_2_r6 : Collide n_c101_2_r5 n_c101_2_r6 ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 5 only, one under čl. 101 st. 2 row 6 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r5_c101_2_r6 : GenuineConflictAt n_c101_2_r5 n_c101_2_r6 ⟨10⟩ :=
  ⟨collide_c101_2_r5_c101_2_r6, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨8⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r6_c101_2_r7 : Collide n_c101_2_r6 n_c101_2_r7 ⟨12⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 6 only, one under čl. 101 st. 2 row 7 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r6_c101_2_r7 : GenuineConflictAt n_c101_2_r6 n_c101_2_r7 ⟨12⟩ :=
  ⟨collide_c101_2_r6_c101_2_r7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨13⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r7_c101_2_r8 : Collide n_c101_2_r7 n_c101_2_r8 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 7 only, one under čl. 101 st. 2 row 8 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r7_c101_2_r8 : GenuineConflictAt n_c101_2_r7 n_c101_2_r8 ⟨15⟩ :=
  ⟨collide_c101_2_r7_c101_2_r8, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r8_c101_2_r9 : Collide n_c101_2_r8 n_c101_2_r9 ⟨18⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 8 only, one under čl. 101 st. 2 row 9 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r8_c101_2_r9 : GenuineConflictAt n_c101_2_r8 n_c101_2_r9 ⟨18⟩ :=
  ⟨collide_c101_2_r8_c101_2_r9, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨19⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r9_c101_2_r10 : Collide n_c101_2_r9 n_c101_2_r10 ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 9 only, one under čl. 101 st. 2 row 10 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r9_c101_2_r10 : GenuineConflictAt n_c101_2_r9 n_c101_2_r10 ⟨20⟩ :=
  ⟨collide_c101_2_r9_c101_2_r10, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨18⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_r10_c101_2_r11 : Collide n_c101_2_r10 n_c101_2_r11 ⟨23⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 row 10 only, one under čl. 101 st. 2 row 11 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_r10_c101_2_r11 : GenuineConflictAt n_c101_2_r10 n_c101_2_r11 ⟨23⟩ :=
  ⟨collide_c101_2_r10_c101_2_r11, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨20⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨24⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.K10Zps101
