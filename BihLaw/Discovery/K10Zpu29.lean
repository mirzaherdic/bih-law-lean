import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Zpu29

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-zpu-29.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 law on employment mediation čl. 29 st. 1: months of unemployment benefit by completed years at work (godine na radu), from 1 year.

* act: Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije, Narodne novine Hercegbosanske županije 1/13; jurisdiction `canton-10`, rank `law`;
  version: the corpus text of 1/13 (no amendment found).
* situation: An unemployed person with the right to the benefit, by the time spent at work before the employment ended, in completed years.
* measures: vrijeme provedeno na radu (godina; čl. 29 st. 1 tač. 2: "2. šest mjeseci-ako je provela na radu od 5 do 10 godina").
* gap domain: every person with the right to the benefit and at least one completed year at work; the first point begins at eight months, which the grid does not convert, so the domain starts at one year (čl. 29 st. 1: "Novčana naknada iz članka 28. ovog Zakona isplaćuje se neuposlenoj osobi:").
* reading: Time at work in completed years of 12 months (čl. 27 st. 2), 'od' and 'do' both inclusive. On that reading each point shares its upper end with the lower end of the next (5, 10, 15, 25 and 30 years). The other reading, 'do' exclusive where the next point begins with the same number, removes every collision; the text does not say which it means.
* reading: 'više 35 godina' (sic, without 'od') is above 35; 'od 30 do 35' ends at 35 inclusive, so exactly 35 years falls in point 6 only. This supports the inclusive reading.
* reading: The outcome is the number of months the benefit is paid: one person has one duration, so two numbers clash.
* not modelled (unsupported): čl. 29 st. 1 tač. 1, "od osam mjeseci": the lower end is counted in months, the upper in years; the grid does not convert units. Read: nothing below it, as čl. 27 st. 1 asks for eight months at least.
* not modelled (unsupported): čl. 29 st. 2, "uračunava se samo vrijeme provedeno na radu poslije isteka posljednjeg utvrđenog prava na ovu naknadu": says which time counts, no condition on the measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Zpu29

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije (Narodne novine Hercegbosanske županije 1/13). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 1/13", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of months for which the benefit is paid. -/
inductive Outcome where
  /-- tri mjeseca -/
  | m3
  /-- šest mjeseci -/
  | m6
  /-- devet mjeseci -/
  | m9
  /-- 12 mjeseci -/
  | m12
  /-- 15 mjeseci -/
  | m15
  /-- 18 mjeseci -/
  | m18
  /-- 24 mjeseca -/
  | m24
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijeme provedeno na radu", unit := "godina" }]

/-- čl. 29 st. 1 tač. 1, its own conditions: "1. tri mjeseca-ako je provela na radu od osam mjeseci do 5 godina" -/
def c29_1_1 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 5 "godina"))⟩], Outcome.m3⟩
def g29_1_1 : FRule Features Outcome := c29_1_1
/-- čl. 29 st. 1 tač. 2, its own conditions: "2. šest mjeseci-ako je provela na radu od 5 do 10 godina" -/
def c29_1_2 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.m6⟩
def g29_1_2 : FRule Features Outcome := c29_1_2
/-- čl. 29 st. 1 tač. 3, its own conditions: "3. devet mjeseci-ako je provela na radu od 10 do 15 godina" -/
def c29_1_3 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 tač. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.m9⟩
def g29_1_3 : FRule Features Outcome := c29_1_3
/-- čl. 29 st. 1 tač. 4, its own conditions: "4. 12 mjeseci-ako je provela na radu od 15 do 25 godina" -/
def c29_1_4 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 tač. 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.m12⟩
def g29_1_4 : FRule Features Outcome := c29_1_4
/-- čl. 29 st. 1 tač. 5, its own conditions: "5. 15 mjeseci-ako je provela na radu od 25 do 30 godina" -/
def c29_1_5 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 tač. 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 25 "godina")) (.atom (.cmp 0 .le 30 "godina")))⟩], Outcome.m15⟩
def g29_1_5 : FRule Features Outcome := c29_1_5
/-- čl. 29 st. 1 tač. 6, its own conditions: "6. 18 mjeseci-ako je provela na radu od 30 do 35 godina" -/
def c29_1_6 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 tač. 6", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 30 "godina")) (.atom (.cmp 0 .le 35 "godina")))⟩], Outcome.m18⟩
def g29_1_6 : FRule Features Outcome := c29_1_6
/-- čl. 29 st. 1 tač. 7, its own conditions: "7. 24 mjeseca-ako je provela na radu više 35 godina" -/
def c29_1_7 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 tač. 7", [⟨fun _ => true, (.atom (.cmp 0 .gt 35 "godina"))⟩], Outcome.m24⟩
def g29_1_7 : FRule Features Outcome := c29_1_7

def rules : List (FRule Features Outcome) :=
  [g29_1_1, g29_1_2, g29_1_3, g29_1_4, g29_1_5, g29_1_6, g29_1_7]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every person with the right to the benefit and at least one completed year at work; the first point begins at eight months, which the grid does not convert, so the domain starts at one year. -/
def domain : Condition := (.atom (.cmp 0 .ge 1 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 29 st. 1 tač. 1", "čl. 29 st. 1 tač. 2"),
      ([5], "čl. 29 st. 1 tač. 2", "čl. 29 st. 1 tač. 1"),
      ([10], "čl. 29 st. 1 tač. 2", "čl. 29 st. 1 tač. 3"),
      ([10], "čl. 29 st. 1 tač. 3", "čl. 29 st. 1 tač. 2"),
      ([15], "čl. 29 st. 1 tač. 3", "čl. 29 st. 1 tač. 4"),
      ([15], "čl. 29 st. 1 tač. 4", "čl. 29 st. 1 tač. 3"),
      ([25], "čl. 29 st. 1 tač. 4", "čl. 29 st. 1 tač. 5"),
      ([25], "čl. 29 st. 1 tač. 5", "čl. 29 st. 1 tač. 4"),
      ([30], "čl. 29 st. 1 tač. 5", "čl. 29 st. 1 tač. 6"),
      ([30], "čl. 29 st. 1 tač. 6", "čl. 29 st. 1 tač. 5")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c29_1_1 : Text.g29_1_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_2 : Text.g29_1_2.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_2.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_3 : Text.g29_1_3.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_3.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_4 : Text.g29_1_4.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_4.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_5 : Text.g29_1_5.Holds a0 (Logic.vecFun [25]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_5.cond a0) = .found [[25]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_6 : Text.g29_1_6.Holds a0 (Logic.vecFun [30]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_6.cond a0) = .found [[30]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_7 : Text.g29_1_7.Holds a0 (Logic.vecFun [36]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_7.cond a0) = .found [[36]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An unemployed person with the right to the benefit, by the time spent at work before the employment ended, in completed years. -/
structure Benefit where
  /-- vrijeme provedeno na radu, in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Benefit`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Benefit where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Benefit`. -/
def feat (s : Benefit) : Features := ⟨⟩

/-- čl. 29 st. 1 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c29_1_1 : Norm Benefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 1 tač. 1") Text.c29_1_1 []

/-- čl. 29 st. 1 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c29_1_2 : Norm Benefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 1 tač. 2") Text.c29_1_2 []

/-- čl. 29 st. 1 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c29_1_3 : Norm Benefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 1 tač. 3") Text.c29_1_3 []

/-- čl. 29 st. 1 tač. 4, a duty with no exception written elsewhere. -/
abbrev n_c29_1_4 : Norm Benefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 1 tač. 4") Text.c29_1_4 []

/-- čl. 29 st. 1 tač. 5, a duty with no exception written elsewhere. -/
abbrev n_c29_1_5 : Norm Benefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 1 tač. 5") Text.c29_1_5 []

/-- čl. 29 st. 1 tač. 6, a duty with no exception written elsewhere. -/
abbrev n_c29_1_6 : Norm Benefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 1 tač. 6") Text.c29_1_6 []

theorem collide_c29_1_1_c29_1_2 : Collide n_c29_1_1 n_c29_1_2 ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 29 st. 1 tač. 1 only, one under čl. 29 st. 1 tač. 2 only): no
priority rule settles the collision. -/
theorem genuine_c29_1_1_c29_1_2 : GenuineConflictAt n_c29_1_1 n_c29_1_2 ⟨5⟩ :=
  ⟨collide_c29_1_1_c29_1_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c29_1_2_c29_1_3 : Collide n_c29_1_2 n_c29_1_3 ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 29 st. 1 tač. 2 only, one under čl. 29 st. 1 tač. 3 only): no
priority rule settles the collision. -/
theorem genuine_c29_1_2_c29_1_3 : GenuineConflictAt n_c29_1_2 n_c29_1_3 ⟨10⟩ :=
  ⟨collide_c29_1_2_c29_1_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c29_1_3_c29_1_4 : Collide n_c29_1_3 n_c29_1_4 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 29 st. 1 tač. 3 only, one under čl. 29 st. 1 tač. 4 only): no
priority rule settles the collision. -/
theorem genuine_c29_1_3_c29_1_4 : GenuineConflictAt n_c29_1_3 n_c29_1_4 ⟨15⟩ :=
  ⟨collide_c29_1_3_c29_1_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c29_1_4_c29_1_5 : Collide n_c29_1_4 n_c29_1_5 ⟨25⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 29 st. 1 tač. 4 only, one under čl. 29 st. 1 tač. 5 only): no
priority rule settles the collision. -/
theorem genuine_c29_1_4_c29_1_5 : GenuineConflictAt n_c29_1_4 n_c29_1_5 ⟨25⟩ :=
  ⟨collide_c29_1_4_c29_1_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨26⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c29_1_5_c29_1_6 : Collide n_c29_1_5 n_c29_1_6 ⟨30⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 29 st. 1 tač. 5 only, one under čl. 29 st. 1 tač. 6 only): no
priority rule settles the collision. -/
theorem genuine_c29_1_5_c29_1_6 : GenuineConflictAt n_c29_1_5 n_c29_1_6 ⟨30⟩ :=
  ⟨collide_c29_1_5_c29_1_6, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨25⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨31⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.K10Zpu29
