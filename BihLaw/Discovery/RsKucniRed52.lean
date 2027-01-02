import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKucniRed52

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kucni-red-52.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS house rules for prison sentences čl. 52 st. 1, 2 and 4: pay of a working prisoner during sick leave, by its cause.

* act: Правилник о кућном реду за издржавање казне затвора, Službeni glasnik Republike Srpske 58/20; jurisdiction `rs`, rank `bylaw`;
  version: 58/20, as the site of the prison in Banja Luka reprints it.
* situation: The sick leave of a prisoner who works, by whether an injury at work or an occupational disease caused it and whether the prisoner injured themself.
* measures: .
* feature `workRelated` (yes/no): the sick leave follows an injury at work or an occupational disease (st. 1 item 1) (čl. 52 st. 1 tač. 1: "за вријеме боловања усљед повреде на раду или професионалног обољења стеченог у установи").
* feature `selfInflicted` (yes/no): the prisoner is on sick leave for an injury the prisoner caused to themself (st. 4) (čl. 52 st. 4: "због самоповређивања").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every sick leave of a working prisoner: st. 2 takes every one that st. 1 does not (čl. 52 st. 2: "За боловање настало у околностима које нису предвиђене ставом 1. овог члана").
* exception read: čl. 52 st. 1 tač. 1 does not apply where selfInflicted = true (čl. 52 st. 4: "Затвореник не остварује право на накнаду за вријеме боловања на којем се налази због самоповређивања"): st. 4 takes self-inflicted injuries out of st. 1 and 2, which between them cover every sick leave; otherwise st. 4 would never decide a case
* exception read: čl. 52 st. 2 does not apply where selfInflicted = true (čl. 52 st. 4: "Затвореник не остварује право на накнаду за вријеме боловања на којем се налази због самоповређивања"): st. 4 takes self-inflicted injuries out of st. 1 and 2, which between them cover every sick leave; otherwise st. 4 would never decide a case
* reading: st. 4 takes self-inflicted injuries out of both paragraphs before it: every case of st. 4 would otherwise be a case of st. 1 or 2, and the rule would never apply. An inference: the article has no 'osim'. The variant `noexc` shows the two raw collisions without it.
* reading: The law on the execution of sanctions čl. 118 st. 2 makes the same exception ('osim u slučaju samopovređivanja').
* not modelled (not a case): čl. 52 st. 3, "као просјек узима се накнада за рад остварена у посљедњем мјесецу рада у установи": says how the average is taken for a prisoner who has worked less than three months, not what share is paid.
* not modelled (not a case): čl. 52 st. 5, "који издржавају дисциплинску казну упућивања у самицу": pay during an escape and during solitary confinement, not sick leave.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKucniRed52

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Правилник о кућном реду за издржавање казне затвора (Službeni glasnik Republike Srpske 58/20). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора",
    gazette := "Službeni glasnik Republike Srpske 58/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the sick leave follows an injury at work or an occupational disease (st. 1 item 1) (čl. 52 st. 1 tač. 1: "за вријеме боловања усљед повреде на раду или професионалног обољења стеченог у установи") -/
  workRelated : Bool
  /-- the prisoner is on sick leave for an injury the prisoner caused to themself (st. 4) (čl. 52 st. 4: "због самоповређивања") -/
  selfInflicted : Bool
  deriving DecidableEq, Repr

/-- workRelated = false, selfInflicted = false -/
def a0 : Features := ⟨false, false⟩
/-- workRelated = false, selfInflicted = true -/
def a1 : Features := ⟨false, true⟩
/-- workRelated = true, selfInflicted = false -/
def a2 : Features := ⟨true, false⟩
/-- workRelated = true, selfInflicted = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the pay during the sick leave, as a share of the average monthly pay of the last three months. -/
inductive Outcome where
  /-- 100% -/
  | p100
  /-- 80% -/
  | p80
  /-- не остварује право на накнаду -/
  | nothing
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 52 st. 1 tač. 1, its own conditions: "за вријеме боловања усљед повреде на раду или професионалног обољења стеченог у установи" -/
def c52_1_1 : FRule Features Outcome :=
  ⟨"čl. 52 st. 1 tač. 1", [⟨fun f => decide (f.workRelated = true), .always⟩], Outcome.p100⟩
/-- čl. 52 st. 1 tač. 1 as the grid takes it, minus its exceptions (čl. 52 st. 4: "Затвореник не остварује право на накнаду за вријеме боловања на којем се налази због самоповређивања"). -/
def g52_1_1 : FRule Features Outcome := c52_1_1.minus [(fun f => decide (f.selfInflicted = true))]
/-- čl. 52 st. 2, its own conditions: "За боловање настало у околностима које нису предвиђене ставом 1. овог члана затворенику припада накнада у висини од 80% од просјечно остварене мјесечне накнаде у посљедња три мјесеца рада у установи." -/
def c52_2 : FRule Features Outcome :=
  ⟨"čl. 52 st. 2", [⟨fun f => decide (f.workRelated = false), .always⟩], Outcome.p80⟩
/-- čl. 52 st. 2 as the grid takes it, minus its exceptions (čl. 52 st. 4: "Затвореник не остварује право на накнаду за вријеме боловања на којем се налази због самоповређивања"). -/
def g52_2 : FRule Features Outcome := c52_2.minus [(fun f => decide (f.selfInflicted = true))]
/-- čl. 52 st. 4, its own conditions: "Затвореник не остварује право на накнаду за вријеме боловања на којем се налази због самоповређивања." -/
def c52_4 : FRule Features Outcome :=
  ⟨"čl. 52 st. 4", [⟨fun f => decide (f.selfInflicted = true), .always⟩], Outcome.nothing⟩
def g52_4 : FRule Features Outcome := c52_4

def rules : List (FRule Features Outcome) :=
  [g52_1_1, g52_2, g52_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sick leave of a working prisoner: st. 2 takes every one that st. 1 does not. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 52 st. 1 tač. 1, its own conditions: "за вријеме боловања усљед повреде на раду или професионалног обољења стеченог у установи" -/
def c52_1_1 : FRule Features Outcome :=
  ⟨"čl. 52 st. 1 tač. 1", [⟨fun f => decide (f.workRelated = true), .always⟩], Outcome.p100⟩
def g52_1_1 : FRule Features Outcome := c52_1_1
/-- čl. 52 st. 2, its own conditions: "За боловање настало у околностима које нису предвиђене ставом 1. овог члана затворенику припада накнада у висини од 80% од просјечно остварене мјесечне накнаде у посљедња три мјесеца рада у установи." -/
def c52_2 : FRule Features Outcome :=
  ⟨"čl. 52 st. 2", [⟨fun f => decide (f.workRelated = false), .always⟩], Outcome.p80⟩
def g52_2 : FRule Features Outcome := c52_2
/-- čl. 52 st. 4, its own conditions: "Затвореник не остварује право на накнаду за вријеме боловања на којем се налази због самоповређивања." -/
def c52_4 : FRule Features Outcome :=
  ⟨"čl. 52 st. 4", [⟨fun f => decide (f.selfInflicted = true), .always⟩], Outcome.nothing⟩
def g52_4 : FRule Features Outcome := c52_4

def rules : List (FRule Features Outcome) :=
  [g52_1_1, g52_2, g52_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sick leave of a working prisoner: st. 2 takes every one that st. 1 does not. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c52_1_1 : Text.g52_1_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g52_1_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c52_2 : Text.g52_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g52_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c52_4 : Text.g52_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g52_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 52 st. 2", "čl. 52 st. 4"),
      ([], "čl. 52 st. 4", "čl. 52 st. 2")] := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 52 st. 1 tač. 1", "čl. 52 st. 4"),
      ([], "čl. 52 st. 4", "čl. 52 st. 1 tač. 1")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c52_1_1 : Noexc.g52_1_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g52_1_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c52_2 : Noexc.g52_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g52_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c52_4 : Noexc.g52_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g52_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The sick leave of a prisoner who works, by whether an injury at work or an occupational disease caused it and whether the prisoner injured themself. -/
structure SickLeave52 where
  /-- the sick leave follows an injury at work or an occupational disease (st. 1 item 1) -/
  workRelated : Bool
  /-- the prisoner is on sick leave for an injury the prisoner caused to themself (st. 4) -/
  selfInflicted : Bool
  deriving DecidableEq, Repr

/-- The measures of a `SickLeave52`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading SickLeave52 where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `SickLeave52`. -/
def feat (s : SickLeave52) : Features := ⟨s.workRelated, s.selfInflicted⟩

/-- čl. 52 st. 2, a duty with its exceptions čl. 52 st. 4. -/
abbrev n_c52_2 : Norm SickLeave52 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 52 st. 2") Text.c52_2 [(src "čl. 52 st. 4", fun f => decide (f.selfInflicted = true))]

/-- čl. 52 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c52_4 : Norm SickLeave52 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 52 st. 4") Text.c52_4 []

/-- čl. 52 st. 1 tač. 1, a duty with its exceptions čl. 52 st. 4. -/
abbrev n_c52_1_1 : Norm SickLeave52 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 52 st. 1 tač. 1") Text.c52_1_1 [(src "čl. 52 st. 4", fun f => decide (f.selfInflicted = true))]

/-- Without the exceptions čl. 52 st. 2 and čl. 52 st. 4 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c52_2_c52_4 : ∀ s, ¬ Collide n_c52_2 n_c52_4 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 52 st. 1 tač. 1 and čl. 52 st. 4 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c52_1_1_c52_4 : ∀ s, ¬ Collide n_c52_1_1 n_c52_4 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.RsKucniRed52
