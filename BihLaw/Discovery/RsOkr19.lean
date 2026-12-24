import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsOkr19

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-okr-19.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Odluka o upravljanju kreditnim rizikom čl. 19 st. 1 tač. 1, čl. 20 st. 2, čl. 21 st. 1 tač. 1: the credit risk level by days past due in a material amount, for low-risk and other exposures.

* act: Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака, Službeni glasnik Republike Srpske 50/26; jurisdiction `rs`, rank `bylaw`;
  version: 50/26 as published (no amendment in the corpus).
* situation: An exposure of a bank past due in a material amount, by the days past due, whether it is a low-risk exposure (čl. 19 st. 2) and whether the delay comes from a technical error (čl. 20 st. 3).
* measures: кашњење у материјално значајном износу (dan; čl. 20 st. 2: "Кашњење у отплати обавеза према банци у материјално значајном износу дуже од 30 дана").
* feature `lowRisk` (yes/no): изложеност са ниским кредитним ризиком (čl. 19 st. 2: "Изложеностима са ниским ризиком сматрају се:").
* feature `technical` (yes/no): кашњење због техничке грешке (čl. 20 st. 3: "Кашњење настало због техничке грешке из става 2. овог члана подразумијева сљедеће ситуације:").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: exposures that meet none of the three rules fall under the criteria left outside (čl. 19 st. 1 tač. 2 and 3, čl. 20 st. 1 and 4, čl. 21 st. 1 tač. 2), so a gap search over these rules alone would report cases the decision covers.
* reading: The exception 'осим у случајевима из члана 19. став 3' is the low-risk exposure with no delay above 60 days: for it the criterion of čl. 20 st. 2 starts above 60 days, for every other exposure above 30.
* reading: Čl. 19 st. 1 tač. 1 is written without a limit of days and is put on the grid so.
* reading: The decision sets minimum requirements and lets the bank apply stricter ones (čl. 1 st. 2); a higher level is the stricter classification (čl. 18 st. 1 and 7). The grid does not know this; every raw collision has to be reread against it, as BIH-0110 was for the FBiH decision.
* not modelled (unsupported): čl. 19 st. 1 tač. 2, "изложености код којих кредитни ризик није значајно повећан након почетног признавања": whether the risk has increased significantly is judged by the bank's own indicators (čl. 20 st. 4).
* not modelled (unsupported): čl. 19 st. 1 tač. 3, "модификације изложености из овог нивоа кредитног ризика које нису узроковане финансијским потешкоћама дужника": the reason of the modification is no measure; its 30 days are those of tač. 2.
* not modelled (unsupported): čl. 20 st. 1, "изложености код којих се ризик након почетног признавања значајно повећао": an open term, filled by the bank's indicators.
* not modelled (unsupported): čl. 21 st. 1 tač. 2, "банка сматра извјесним да дужник неће у потпуности измирити своје обавезе према банци": the bank's own judgment, no count of days.
* not modelled (unsupported): čl. 21 st. 3 tač. 6, "најкасније у року од 60 дана од дана када је извршен протест по основу претходно издате гаранције": days since a protest under a guarantee: another measure.
* not modelled (unsupported): čl. 21 st. 5 tač. 12, "у периоду дужем од 60 дана": days of a blocked account: another measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsOkr19

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака (Službeni glasnik Republike Srpske 50/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака",
    gazette := "Službeni glasnik Republike Srpske 50/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- изложеност са ниским кредитним ризиком (čl. 19 st. 2: "Изложеностима са ниским ризиком сматрају се:") -/
  lowRisk : Bool
  /-- кашњење због техничке грешке (čl. 20 st. 3: "Кашњење настало због техничке грешке из става 2. овог члана подразумијева сљедеће ситуације:") -/
  technical : Bool
  deriving DecidableEq, Repr

/-- lowRisk = false, technical = false -/
def a0 : Features := ⟨false, false⟩
/-- lowRisk = false, technical = true -/
def a1 : Features := ⟨false, true⟩
/-- lowRisk = true, technical = false -/
def a2 : Features := ⟨true, false⟩
/-- lowRisk = true, technical = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the credit risk level the exposure is allocated to. -/
inductive Outcome where
  /-- ниво кредитног ризика 1 -/
  | level1
  /-- ниво кредитног ризика 2 -/
  | level2
  /-- ниво кредитног ризика 3 -/
  | level3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "кашњење у материјално значајном износу", unit := "dan" }]

/-- čl. 19 st. 1 tač. 1, its own conditions: "изложености са ниским кредитним ризиком из става 2. овог члана" -/
def c19_1_1 : FRule Features Outcome :=
  ⟨"čl. 19 st. 1 tač. 1", [⟨fun f => decide (f.lowRisk = true), .always⟩], Outcome.level1⟩
def g19_1_1 : FRule Features Outcome := c19_1_1
/-- čl. 20 st. 2, its own conditions: "Кашњење у отплати обавеза према банци у материјално значајном износу дуже од 30 дана, осим у случајевима када банка може доказати да кашњење није резултат значајног повећања кредитног ризика (кашњење због техничке грешке), обавезан је критеријум за распоређивање изложености у ниво кредитног ризика 2, осим у случајевима из члана 19. став 3. ове одлуке." | "Кашњење у отплати обавеза према банци у материјално значајном износу дуже од 30 дана, осим у случајевима када банка може доказати да кашњење није резултат значајног повећања кредитног ризика (кашњење због техничке грешке), обавезан је критеријум за распоређивање изложености у ниво кредитног ризика 2, осим у случајевима из члана 19. став 3. ове одлуке." -/
def c20_2 : FRule Features Outcome :=
  ⟨"čl. 20 st. 2", [⟨fun f => decide (f.lowRisk = false) && decide (f.technical = false), (.atom (.cmp 0 .gt 30 "dan"))⟩, ⟨fun f => decide (f.lowRisk = true) && decide (f.technical = false), (.atom (.cmp 0 .gt 60 "dan"))⟩], Outcome.level2⟩
def g20_2 : FRule Features Outcome := c20_2
/-- čl. 21 st. 1 tač. 1, its own conditions: "дужник касни са отплатом доспјелих обавеза према банци дуже од 90 дана у материјално значајном износу, осим у случајевима када банка може доказати кашњење због техничке грешке на основу ситуација из члана 20. став 3. ове одлуке" -/
def c21_1_1 : FRule Features Outcome :=
  ⟨"čl. 21 st. 1 tač. 1", [⟨fun f => decide (f.technical = false), (.atom (.cmp 0 .gt 90 "dan"))⟩], Outcome.level3⟩
def g21_1_1 : FRule Features Outcome := c21_1_1

def rules : List (FRule Features Outcome) :=
  [g19_1_1, g20_2, g21_1_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([91], "čl. 20 st. 2", "čl. 21 st. 1 tač. 1"),
      ([91], "čl. 21 st. 1 tač. 1", "čl. 20 st. 2")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([61], "čl. 19 st. 1 tač. 1", "čl. 20 st. 2"),
      ([61], "čl. 20 st. 2", "čl. 19 st. 1 tač. 1"),
      ([91], "čl. 19 st. 1 tač. 1", "čl. 20 st. 2"),
      ([91], "čl. 19 st. 1 tač. 1", "čl. 21 st. 1 tač. 1"),
      ([91], "čl. 20 st. 2", "čl. 19 st. 1 tač. 1"),
      ([91], "čl. 20 st. 2", "čl. 21 st. 1 tač. 1"),
      ([91], "čl. 21 st. 1 tač. 1", "čl. 19 st. 1 tač. 1"),
      ([91], "čl. 21 st. 1 tač. 1", "čl. 20 st. 2")] := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

theorem text_reach_c19_1_1 : Text.g19_1_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_1_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_2 : Text.g20_2.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_2.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_1_1 : Text.g21_1_1.Holds a0 (Logic.vecFun [91]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_1_1.cond a0) = .found [[91]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An exposure of a bank past due in a material amount, by the days past due, whether it is a low-risk exposure (čl. 19 st. 2) and whether the delay comes from a technical error (čl. 20 st. 3). -/
structure ExposurePastDue where
  /-- изложеност са ниским кредитним ризиком -/
  lowRisk : Bool
  /-- кашњење због техничке грешке -/
  technical : Bool
  /-- кашњење у материјално значајном износу, in dan -/
  days : Nat
  deriving DecidableEq, Repr

/-- The measures of a `ExposurePastDue`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ExposurePastDue where
  measures := Text.measures
  read s _ := s.days
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `ExposurePastDue`. -/
def feat (s : ExposurePastDue) : Features := ⟨s.lowRisk, s.technical⟩

/-- čl. 20 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c20_2 : Norm ExposurePastDue Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 20 st. 2") Text.c20_2 []

/-- čl. 21 st. 1 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c21_1_1 : Norm ExposurePastDue Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 21 st. 1 tač. 1") Text.c21_1_1 []

/-- čl. 19 st. 1 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c19_1_1 : Norm ExposurePastDue Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 1 tač. 1") Text.c19_1_1 []

theorem collide_c20_2_c21_1_1 : Collide n_c20_2 n_c21_1_1 ⟨false, false, 91⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 21 st. 1 tač. 1 is strictly narrower than čl. 20 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c20_2_c21_1_1 : Settled n_c21_1_1 n_c20_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 31⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c20_2_c21_1_1 : ¬ GenuineConflict n_c20_2 n_c21_1_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c20_2_c21_1_1)

theorem collide_c19_1_1_c20_2 : Collide n_c19_1_1 n_c20_2 ⟨true, false, 61⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 19 st. 1 tač. 1 only, one under čl. 20 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c19_1_1_c20_2 : GenuineConflictAt n_c19_1_1 n_c20_2 ⟨true, false, 61⟩ :=
  ⟨collide_c19_1_1_c20_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, 31⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c19_1_1_c21_1_1 : Collide n_c19_1_1 n_c21_1_1 ⟨true, false, 91⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 19 st. 1 tač. 1 only, one under čl. 21 st. 1 tač. 1 only): no
priority rule settles the collision. -/
theorem genuine_c19_1_1_c21_1_1 : GenuineConflictAt n_c19_1_1 n_c21_1_1 ⟨true, false, 91⟩ :=
  ⟨collide_c19_1_1_c21_1_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, 91⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsOkr19
