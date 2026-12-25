import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpKup23

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-kup-23.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Županija Posavska collective agreement for the police (7/25) čl. 23 st. 1: the increase of annual leave by years of work experience.

* act: Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske, Narodne novine Županije Posavske 7/25; jurisdiction `canton-posavski`, rank `bylaw`;
  version: the corpus text of 7/25 as published (no amendment to 15/26).
* situation: A police officer's annual leave for a year (čl. 19), by the officer's work experience (radno iskustvo) in completed years, for the increase of čl. 23 st. 1.
* measures: radno iskustvo (godina) (godina; čl. 23 st. 1: "uposleniku se uvećava, ovisno od dužine radnog iskustva").
* gap domain: every officer with at least three years of work experience: the bands begin at 3 years; below that the list gives no increase, which is an outcome (the base of čl. 19), not a gap (čl. 23 st. 1: "Polazni temelj godišnjeg odmora iz članka 19. ovog Ugovora uposleniku se uvećava, ovisno od dužine radnog iskustva, i to:").
* reading: Work experience in completed years. 'od 3 do 5 godina' is read as the method reads 'od' (ge) and 'do' (le): both ends inclusive, so each band shares its upper end with the next (5, 10, 15, 20 years). The other reading, 'do' exclusive where the next band begins with the same number, removes every collision; the text does not say which it means.
* reading: 'više od 25 godina' is above 25 (gt); the band before ends at 25 inclusive, so 25 years falls there only.
* reading: Two different increases for one officer and year clash (Outcomes.exact): the bands are alternatives, not increases that add up.
* reading: The bands are those of the police law, čl. 108 st. 2 (schedule zp-zps-108), which measures insurance service of effective duration instead of work experience.
* not modelled (unsupported): čl. 23 st. 1, "3 radna dana za ratne vojne invalide, invalide rada i sudionike domovinskog rata": an increase by another ground, which adds to the band.
* not modelled (unsupported): čl. 23 st. 1, "3 radna dana za loše zdravstveno stanje i fizičku iscrpljenost": an increase by another ground, which adds to the band.
* not modelled (unsupported): čl. 23 st. 1, "3 radna dana za roditelje djece do 7 godina starosti": an increase by another ground, which adds to the band.
* not modelled (unsupported): čl. 23 st. 2, "Godišnji odmor može trajati najduže 36 radnih dana.": a ceiling on the total leave, a computed sum; it cuts the sum and collides with no band.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpKup23

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske (Narodne novine Županije Posavske 7/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw, act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske",
    gazette := "Narodne novine Županije Posavske 7/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of working days by which čl. 23 st. 1 increases the base annual leave for work experience. -/
inductive Outcome where
  /-- 2 radna dana -/
  | d2
  /-- 4 radna dana -/
  | d4
  /-- 5 radnih dana -/
  | d5
  /-- 6 radnih dana -/
  | d6
  /-- 8 radnih dana -/
  | d8
  /-- 10 radnih dana -/
  | d10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radno iskustvo (godina)", unit := "godina" }]

/-- čl. 23 st. 1 row 1, its own conditions: "od 3 do 5 godina = 2 radna dana" -/
def c23_1_r1 : FRule Features Outcome :=
  ⟨"čl. 23 st. 1 row 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d2⟩
def g23_1_r1 : FRule Features Outcome := c23_1_r1
/-- čl. 23 st. 1 row 2, its own conditions: "od 5 do 10 godina = 4 radna dana" -/
def c23_1_r2 : FRule Features Outcome :=
  ⟨"čl. 23 st. 1 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.d4⟩
def g23_1_r2 : FRule Features Outcome := c23_1_r2
/-- čl. 23 st. 1 row 3, its own conditions: "od 10 do 15 godina = 5 radnih dana" -/
def c23_1_r3 : FRule Features Outcome :=
  ⟨"čl. 23 st. 1 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.d5⟩
def g23_1_r3 : FRule Features Outcome := c23_1_r3
/-- čl. 23 st. 1 row 4, its own conditions: "od 15 do 20 godina = 6 radnih dana" -/
def c23_1_r4 : FRule Features Outcome :=
  ⟨"čl. 23 st. 1 row 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d6⟩
def g23_1_r4 : FRule Features Outcome := c23_1_r4
/-- čl. 23 st. 1 row 5, its own conditions: "od 20 do 25 godina = 8 radnih dana" -/
def c23_1_r5 : FRule Features Outcome :=
  ⟨"čl. 23 st. 1 row 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.d8⟩
def g23_1_r5 : FRule Features Outcome := c23_1_r5
/-- čl. 23 st. 1 row 6, its own conditions: "više od 25 godina = 10 radnih dana" -/
def c23_1_r6 : FRule Features Outcome :=
  ⟨"čl. 23 st. 1 row 6", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.d10⟩
def g23_1_r6 : FRule Features Outcome := c23_1_r6

def rules : List (FRule Features Outcome) :=
  [g23_1_r1, g23_1_r2, g23_1_r3, g23_1_r4, g23_1_r5, g23_1_r6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every officer with at least three years of work experience: the bands begin at 3 years; below that the list gives no increase, which is an outcome (the base of čl. 19), not a gap. -/
def domain : Condition := (.atom (.cmp 0 .ge 3 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 23 st. 1 row 1", "čl. 23 st. 1 row 2"),
      ([5], "čl. 23 st. 1 row 2", "čl. 23 st. 1 row 1"),
      ([10], "čl. 23 st. 1 row 2", "čl. 23 st. 1 row 3"),
      ([10], "čl. 23 st. 1 row 3", "čl. 23 st. 1 row 2"),
      ([15], "čl. 23 st. 1 row 3", "čl. 23 st. 1 row 4"),
      ([15], "čl. 23 st. 1 row 4", "čl. 23 st. 1 row 3"),
      ([20], "čl. 23 st. 1 row 4", "čl. 23 st. 1 row 5"),
      ([20], "čl. 23 st. 1 row 5", "čl. 23 st. 1 row 4")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c23_1_r1 : Text.g23_1_r1.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_1_r1.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_1_r2 : Text.g23_1_r2.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_1_r2.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_1_r3 : Text.g23_1_r3.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_1_r3.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_1_r4 : Text.g23_1_r4.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_1_r4.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_1_r5 : Text.g23_1_r5.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_1_r5.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_1_r6 : Text.g23_1_r6.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_1_r6.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's annual leave for a year (čl. 19), by the officer's work experience (radno iskustvo) in completed years, for the increase of čl. 23 st. 1. -/
structure LeaveIncreaseKup where
  /-- radno iskustvo (godina), in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `LeaveIncreaseKup`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading LeaveIncreaseKup where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `LeaveIncreaseKup`. -/
def feat (s : LeaveIncreaseKup) : Features := ⟨⟩

/-- čl. 23 st. 1 row 1, a duty with no exception written elsewhere. -/
abbrev n_c23_1_r1 : Norm LeaveIncreaseKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 23 st. 1 row 1") Text.c23_1_r1 []

/-- čl. 23 st. 1 row 2, a duty with no exception written elsewhere. -/
abbrev n_c23_1_r2 : Norm LeaveIncreaseKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 23 st. 1 row 2") Text.c23_1_r2 []

/-- čl. 23 st. 1 row 3, a duty with no exception written elsewhere. -/
abbrev n_c23_1_r3 : Norm LeaveIncreaseKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 23 st. 1 row 3") Text.c23_1_r3 []

/-- čl. 23 st. 1 row 4, a duty with no exception written elsewhere. -/
abbrev n_c23_1_r4 : Norm LeaveIncreaseKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 23 st. 1 row 4") Text.c23_1_r4 []

/-- čl. 23 st. 1 row 5, a duty with no exception written elsewhere. -/
abbrev n_c23_1_r5 : Norm LeaveIncreaseKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 23 st. 1 row 5") Text.c23_1_r5 []

theorem collide_c23_1_r1_c23_1_r2 : Collide n_c23_1_r1 n_c23_1_r2 ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 23 st. 1 row 1 only, one under čl. 23 st. 1 row 2 only): no
priority rule settles the collision. -/
theorem genuine_c23_1_r1_c23_1_r2 : GenuineConflictAt n_c23_1_r1 n_c23_1_r2 ⟨5⟩ :=
  ⟨collide_c23_1_r1_c23_1_r2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c23_1_r2_c23_1_r3 : Collide n_c23_1_r2 n_c23_1_r3 ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 23 st. 1 row 2 only, one under čl. 23 st. 1 row 3 only): no
priority rule settles the collision. -/
theorem genuine_c23_1_r2_c23_1_r3 : GenuineConflictAt n_c23_1_r2 n_c23_1_r3 ⟨10⟩ :=
  ⟨collide_c23_1_r2_c23_1_r3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c23_1_r3_c23_1_r4 : Collide n_c23_1_r3 n_c23_1_r4 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 23 st. 1 row 3 only, one under čl. 23 st. 1 row 4 only): no
priority rule settles the collision. -/
theorem genuine_c23_1_r3_c23_1_r4 : GenuineConflictAt n_c23_1_r3 n_c23_1_r4 ⟨15⟩ :=
  ⟨collide_c23_1_r3_c23_1_r4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c23_1_r4_c23_1_r5 : Collide n_c23_1_r4 n_c23_1_r5 ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 23 st. 1 row 4 only, one under čl. 23 st. 1 row 5 only): no
priority rule settles the collision. -/
theorem genuine_c23_1_r4_c23_1_r5 : GenuineConflictAt n_c23_1_r4 n_c23_1_r5 ⟨20⟩ :=
  ⟨collide_c23_1_r4_c23_1_r5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZpKup23
