import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZpp429

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zpp-429.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o parničnom postupku čl. 429, 430, 432: small claims procedure or the ordinary one, by the amount claimed.

* act: Закон о парничном поступку, Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26; jurisdiction `rs`, rank `law`;
  version: 58/03 with the amendments to 29/26 applied by script (not an official consolidation).
* situation: A money claim as it stands in the first-instance proceedings, by its amount and by whether the dispute is one of those čl. 430 leaves out.
* measures: iznos tužbenog zahtjeva (KM; čl. 429 st. 1: "спорови у којима се тужбени захтјев односи на потраживање у новцу који не прелази износ од 5.000 конвертибилних марака").
* feature `excluded` (yes/no): spor o nepokretnosti, iz radnih odnosa ili zbog smetanja posjeda (čl. 430: "Не сматрају се споровима мале вриједности, у смислу одредаба овог закона, спорови о непокретностима, спорови из радних односа и спорови због сметања посједа.").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: that a claim above 5.000 KM from the start follows the ordinary procedure is said by no article of the chapter and follows from čl. 428; a domain would assume it.
* exception read: čl. 429 st. 1 does not apply where excluded = true (čl. 430: "Не сматрају се споровима мале вриједности"): čl. 430 takes these disputes out of the small claims whatever their value
* exception read: čl. 432 st. 2 does not apply where excluded = true (čl. 430: "Не сматрају се споровима мале вриједности"): čl. 430 takes these disputes out of the small claims whatever their value
* reading: Čl. 432 speaks of a change of the claim; the amount is the one after the change.
* reading: Čl. 430 has no words on the ordinary procedure; that it follows is the reading of "ne smatraju se".
* reading: Čl. 429 st. 2 and 3 (a money sum accepted instead, a movable thing) use the same amount and are not modelled.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZpp429

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о парничном поступку (Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о парничном поступку",
    gazette := "Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- spor o nepokretnosti, iz radnih odnosa ili zbog smetanja posjeda (čl. 430: "Не сматрају се споровима мале вриједности, у смислу одредаба овог закона, спорови о непокретностима, спорови из радних односа и спорови због сметања посједа.") -/
  excluded : Bool
  deriving DecidableEq, Repr

/-- excluded = false -/
def a0 : Features := ⟨false⟩
/-- excluded = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the procedure that applies. -/
inductive Outcome where
  /-- мале вриједности -/
  | small
  /-- редовном поступку -/
  | ordinary
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos tužbenog zahtjeva", unit := "KM" }]

/-- čl. 429 st. 1, its own conditions: "Спорови мале вриједности, у смислу одредаба овог закона, јесу спорови у којима се тужбени захтјев односи на потраживање у новцу који не прелази износ од 5.000 конвертибилних марака." -/
def c429_1 : FRule Features Outcome :=
  ⟨"čl. 429 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 5000 "KM"))⟩], Outcome.small⟩
/-- čl. 429 st. 1 as the grid takes it, minus its exceptions (čl. 430: "Не сматрају се споровима мале вриједности"). -/
def g429_1 : FRule Features Outcome := c429_1.minus [(fun f => decide (f.excluded = true))]
/-- čl. 430, its own conditions: "Не сматрају се споровима мале вриједности, у смислу одредаба овог закона, спорови о непокретностима, спорови из радних односа и спорови због сметања посједа." -/
def c430 : FRule Features Outcome :=
  ⟨"čl. 430", [⟨fun f => decide (f.excluded = true), .always⟩], Outcome.ordinary⟩
def g430 : FRule Features Outcome := c430
/-- čl. 432 st. 1, its own conditions: "Ако тужилац преиначи тужбени захтјев тако да вриједност предмета спора прелази износ од 5.000 конвертибилних марака, поступак ће се довршити по одредбама овог закона о редовном поступку." -/
def c432_1 : FRule Features Outcome :=
  ⟨"čl. 432 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 5000 "KM"))⟩], Outcome.ordinary⟩
def g432_1 : FRule Features Outcome := c432_1
/-- čl. 432 st. 2, its own conditions: "смањи тужбени захтјев тако да више не прелази износ од 5.000 конвертибилних марака, даљи поступак спровешће се по одредбама овог закона о поступку у споровима мале вриједности." -/
def c432_2 : FRule Features Outcome :=
  ⟨"čl. 432 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 5000 "KM"))⟩], Outcome.small⟩
/-- čl. 432 st. 2 as the grid takes it, minus its exceptions (čl. 430: "Не сматрају се споровима мале вриједности"). -/
def g432_2 : FRule Features Outcome := c432_2.minus [(fun f => decide (f.excluded = true))]

def rules : List (FRule Features Outcome) :=
  [g429_1, g430, g432_1, g432_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "iznos tužbenog zahtjeva", unit := "KM" }]

/-- čl. 429 st. 1, its own conditions: "Спорови мале вриједности, у смислу одредаба овог закона, јесу спорови у којима се тужбени захтјев односи на потраживање у новцу који не прелази износ од 5.000 конвертибилних марака." -/
def c429_1 : FRule Features Outcome :=
  ⟨"čl. 429 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 5000 "KM"))⟩], Outcome.small⟩
def g429_1 : FRule Features Outcome := c429_1
/-- čl. 430, its own conditions: "Не сматрају се споровима мале вриједности, у смислу одредаба овог закона, спорови о непокретностима, спорови из радних односа и спорови због сметања посједа." -/
def c430 : FRule Features Outcome :=
  ⟨"čl. 430", [⟨fun f => decide (f.excluded = true), .always⟩], Outcome.ordinary⟩
def g430 : FRule Features Outcome := c430
/-- čl. 432 st. 1, its own conditions: "Ако тужилац преиначи тужбени захтјев тако да вриједност предмета спора прелази износ од 5.000 конвертибилних марака, поступак ће се довршити по одредбама овог закона о редовном поступку." -/
def c432_1 : FRule Features Outcome :=
  ⟨"čl. 432 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 5000 "KM"))⟩], Outcome.ordinary⟩
def g432_1 : FRule Features Outcome := c432_1
/-- čl. 432 st. 2, its own conditions: "смањи тужбени захтјев тако да више не прелази износ од 5.000 конвертибилних марака, даљи поступак спровешће се по одредбама овог закона о поступку у споровима мале вриједности." -/
def c432_2 : FRule Features Outcome :=
  ⟨"čl. 432 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 5000 "KM"))⟩], Outcome.small⟩
def g432_2 : FRule Features Outcome := c432_2

def rules : List (FRule Features Outcome) :=
  [g429_1, g430, g432_1, g432_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c429_1 : Text.g429_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g429_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c430 : Text.g430.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g430.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c432_1 : Text.g432_1.Holds a0 (Logic.vecFun [5001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g432_1.cond a0) = .found [[5001]] by decide)
    (List.Mem.head _)

theorem text_reach_c432_2 : Text.g432_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g432_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([0], "čl. 429 st. 1", "čl. 430"),
      ([0], "čl. 430", "čl. 429 st. 1"),
      ([0], "čl. 430", "čl. 432 st. 2"),
      ([0], "čl. 432 st. 2", "čl. 430")] := by decide

theorem noexc_reach_c429_1 : Noexc.g429_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g429_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c430 : Noexc.g430.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g430.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c432_1 : Noexc.g432_1.Holds a0 (Logic.vecFun [5001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g432_1.cond a0) = .found [[5001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c432_2 : Noexc.g432_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g432_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A money claim as it stands in the first-instance proceedings, by its amount and by whether the dispute is one of those čl. 430 leaves out. -/
structure MoneyClaim where
  /-- spor o nepokretnosti, iz radnih odnosa ili zbog smetanja posjeda -/
  excluded : Bool
  /-- iznos tužbenog zahtjeva, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `MoneyClaim`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading MoneyClaim where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `MoneyClaim`. -/
def feat (s : MoneyClaim) : Features := ⟨s.excluded⟩

/-- čl. 429 st. 1, a duty with its exceptions čl. 430. -/
abbrev n_c429_1 : Norm MoneyClaim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 429 st. 1") Text.c429_1 [(src "čl. 430", fun f => decide (f.excluded = true))]

/-- čl. 430, a duty with no exception written elsewhere. -/
abbrev n_c430 : Norm MoneyClaim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 430") Text.c430 []

/-- čl. 432 st. 2, a duty with its exceptions čl. 430. -/
abbrev n_c432_2 : Norm MoneyClaim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 432 st. 2") Text.c432_2 [(src "čl. 430", fun f => decide (f.excluded = true))]

/-- Without the exceptions čl. 429 st. 1 and čl. 430 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c429_1_c430 : ∀ s, ¬ Collide n_c429_1 n_c430 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 430 and čl. 432 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c430_c432_2 : ∀ s, ¬ Collide n_c430 n_c432_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.RsZpp429
