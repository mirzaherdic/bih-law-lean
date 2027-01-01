import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZzo33

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zzo-33.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o zdravstvenom osiguranju čl. 33 st. 1, 48 st. 1 and 49: who bears the salary compensation, by the part of the absence and its ground.

* act: Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 14/24; jurisdiction `brcko`, rank `law`;
  version: 19/20 (prečišćeni tekst) with 14/24 applied (corpus/).
* situation: An insured employee temporarily prevented from work in the sense of čl. 32, during the first twelve months, by whether the day is one of the first thirty and by the ground.
* measures: .
* feature `first30` (yes/no): do 30-tog dana privremene spriječenosti za rad (čl. 33 st. 1: "do 30-tog dana privremene spriječenosti za rad").
* feature `transplant` (yes/no): transplantacija organa i tkiva u korist druge osobe (čl. 37 st. 2 tač. c: "zbog transplantacije organa i živog tkiva u korist neke druge osobe").
* feature `malignant` (yes/no): maligno oboljenje čije je liječenje u toku (čl. 37 st. 2 tač. e: "zbog malignog oboljenja, čije je liječenje u toku").
* feature `workInjury` (yes/no): povreda na radu ili profesionalno oboljenje (čl. 49: "zbog povrede na radu ili profesionalnog oboljenja").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* gap domain: every absence of čl. 32 within the first twelve months (čl. 33 st. 1: "Naknada plate u slučajevima iz člana 32 ovog zakona").
* reading: 'A dalje' in čl. 33 st. 1 is every day after the thirtieth; the twelve-month end of the same sentence is outside the situation type.
* reading: Čl. 48 st. 1 takes over two grounds of čl. 37 st. 2 by reference; tač. e was added to both articles by 14/24.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZzo33

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 14/24). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 14/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- do 30-tog dana privremene spriječenosti za rad (čl. 33 st. 1: "do 30-tog dana privremene spriječenosti za rad") -/
  first30 : Bool
  /-- transplantacija organa i tkiva u korist druge osobe (čl. 37 st. 2 tač. c: "zbog transplantacije organa i živog tkiva u korist neke druge osobe") -/
  transplant : Bool
  /-- maligno oboljenje čije je liječenje u toku (čl. 37 st. 2 tač. e: "zbog malignog oboljenja, čije je liječenje u toku") -/
  malignant : Bool
  /-- povreda na radu ili profesionalno oboljenje (čl. 49: "zbog povrede na radu ili profesionalnog oboljenja") -/
  workInjury : Bool
  deriving DecidableEq, Repr

/-- first30 = false, transplant = false, malignant = false, workInjury = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- first30 = false, transplant = false, malignant = false, workInjury = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- first30 = false, transplant = false, malignant = true, workInjury = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- first30 = false, transplant = false, malignant = true, workInjury = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- first30 = false, transplant = true, malignant = false, workInjury = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- first30 = false, transplant = true, malignant = false, workInjury = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- first30 = false, transplant = true, malignant = true, workInjury = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- first30 = false, transplant = true, malignant = true, workInjury = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- first30 = true, transplant = false, malignant = false, workInjury = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- first30 = true, transplant = false, malignant = false, workInjury = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- first30 = true, transplant = false, malignant = true, workInjury = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- first30 = true, transplant = false, malignant = true, workInjury = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- first30 = true, transplant = true, malignant = false, workInjury = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- first30 = true, transplant = true, malignant = false, workInjury = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- first30 = true, transplant = true, malignant = true, workInjury = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- first30 = true, transplant = true, malignant = true, workInjury = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- from whose funds the compensation is paid. -/
inductive Outcome where
  /-- na teret poslodavca -/
  | employer
  /-- na teret Fonda -/
  | fund
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 33 st. 1 clause 1, its own conditions: "Naknada plate u slučajevima iz člana 32 ovog zakona, osiguraniku pripada i isplaćuje se na teret poslodavca do 30-tog dana privremene spriječenosti za rad" -/
def c33_1_k1 : FRule Features Outcome :=
  ⟨"čl. 33 st. 1 clause 1", [⟨fun f => decide (f.first30 = true), .always⟩], Outcome.employer⟩
def g33_1_k1 : FRule Features Outcome := c33_1_k1
/-- čl. 33 st. 1 clause 2, its own conditions: "dalje na teret Fonda zdravstvenog osiguranja" -/
def c33_1_k2 : FRule Features Outcome :=
  ⟨"čl. 33 st. 1 clause 2", [⟨fun f => decide (f.first30 = false), .always⟩], Outcome.fund⟩
def g33_1_k2 : FRule Features Outcome := c33_1_k2
/-- čl. 48 st. 1, its own conditions: "Naknada plate u vezi sa korištenjem zdravstvene zaštite iz člana 37, stav 2, tačka c) i tačka e) ovog zakona obračunava se i isplaćuje osiguraniku na teret sredstava Fonda zdravstvenog osiguranja, od prvog dana korištenja prava." | "Naknada plate u vezi sa korištenjem zdravstvene zaštite iz člana 37, stav 2, tačka c) i tačka e) ovog zakona obračunava se i isplaćuje osiguraniku na teret sredstava Fonda zdravstvenog osiguranja, od prvog dana korištenja prava." -/
def c48_1 : FRule Features Outcome :=
  ⟨"čl. 48 st. 1", [⟨fun f => decide (f.transplant = true), .always⟩, ⟨fun f => decide (f.malignant = true), .always⟩], Outcome.fund⟩
def g48_1 : FRule Features Outcome := c48_1
/-- čl. 49, its own conditions: "Naknadu plate zbog povrede na radu ili profesionalnog oboljenja obračunava i isplaćuje u skladu sa članom 37 stav 2 ovog zakona pravno/fizičko lice kod koga je osiguranik zaposlen, iz svojih sredstava." -/
def c49 : FRule Features Outcome :=
  ⟨"čl. 49", [⟨fun f => decide (f.workInjury = true), .always⟩], Outcome.employer⟩
def g49 : FRule Features Outcome := c49

def rules : List (FRule Features Outcome) :=
  [g33_1_k1, g33_1_k2, g48_1, g49]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every absence of čl. 32 within the first twelve months. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 33 st. 1 clause 2", "čl. 49"),
      ([], "čl. 49", "čl. 33 st. 1 clause 2")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 33 st. 1 clause 2", "čl. 49"),
      ([], "čl. 48 st. 1", "čl. 49"),
      ([], "čl. 49", "čl. 33 st. 1 clause 2"),
      ([], "čl. 49", "čl. 48 st. 1")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 33 st. 1 clause 2", "čl. 49"),
      ([], "čl. 48 st. 1", "čl. 49"),
      ([], "čl. 49", "čl. 33 st. 1 clause 2"),
      ([], "čl. 49", "čl. 48 st. 1")] := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 33 st. 1 clause 2", "čl. 49"),
      ([], "čl. 48 st. 1", "čl. 49"),
      ([], "čl. 49", "čl. 33 st. 1 clause 2"),
      ([], "čl. 49", "čl. 48 st. 1")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 33 st. 1 clause 1", "čl. 48 st. 1"),
      ([], "čl. 48 st. 1", "čl. 33 st. 1 clause 1")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 33 st. 1 clause 1", "čl. 48 st. 1"),
      ([], "čl. 48 st. 1", "čl. 33 st. 1 clause 1"),
      ([], "čl. 48 st. 1", "čl. 49"),
      ([], "čl. 49", "čl. 48 st. 1")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 33 st. 1 clause 1", "čl. 48 st. 1"),
      ([], "čl. 48 st. 1", "čl. 33 st. 1 clause 1")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 33 st. 1 clause 1", "čl. 48 st. 1"),
      ([], "čl. 48 st. 1", "čl. 33 st. 1 clause 1"),
      ([], "čl. 48 st. 1", "čl. 49"),
      ([], "čl. 49", "čl. 48 st. 1")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 33 st. 1 clause 1", "čl. 48 st. 1"),
      ([], "čl. 48 st. 1", "čl. 33 st. 1 clause 1")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 33 st. 1 clause 1", "čl. 48 st. 1"),
      ([], "čl. 48 st. 1", "čl. 33 st. 1 clause 1"),
      ([], "čl. 48 st. 1", "čl. 49"),
      ([], "čl. 49", "čl. 48 st. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: every value of the domain has an outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .none := by decide

/-- Text, a11: every value of the domain has an outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .none := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text, a13: every value of the domain has an outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .none := by decide

/-- Text, a14: every value of the domain has an outcome. -/
theorem text_gaps_14 : checkGaps (Text.schedule.at a14) Text.domain = .none := by decide

/-- Text, a15: every value of the domain has an outcome. -/
theorem text_gaps_15 : checkGaps (Text.schedule.at a15) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c33_1_k1 : Text.g33_1_k1.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_1_k1.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c33_1_k2 : Text.g33_1_k2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_1_k2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c48_1 : Text.g48_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c49 : Text.g49.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g49.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An insured employee temporarily prevented from work in the sense of čl. 32, during the first twelve months, by whether the day is one of the first thirty and by the ground. -/
structure Absence where
  /-- do 30-tog dana privremene spriječenosti za rad -/
  first30 : Bool
  /-- transplantacija organa i tkiva u korist druge osobe -/
  transplant : Bool
  /-- maligno oboljenje čije je liječenje u toku -/
  malignant : Bool
  /-- povreda na radu ili profesionalno oboljenje -/
  workInjury : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Absence`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Absence where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Absence`. -/
def feat (s : Absence) : Features := ⟨s.first30, s.transplant, s.malignant, s.workInjury⟩

/-- čl. 33 st. 1 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c33_1_k2 : Norm Absence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 33 st. 1 clause 2") Text.c33_1_k2 []

/-- čl. 49, a duty with no exception written elsewhere. -/
abbrev n_c49 : Norm Absence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 49") Text.c49 []

/-- čl. 48 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c48_1 : Norm Absence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 48 st. 1") Text.c48_1 []

/-- čl. 33 st. 1 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c33_1_k1 : Norm Absence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 33 st. 1 clause 1") Text.c33_1_k1 []

theorem collide_c33_1_k2_c49 : Collide n_c33_1_k2 n_c49 ⟨false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 33 st. 1 clause 2 only, one under čl. 49 only): no
priority rule settles the collision. -/
theorem genuine_c33_1_k2_c49 : GenuineConflictAt n_c33_1_k2 n_c49 ⟨false, false, false, true⟩ :=
  ⟨collide_c33_1_k2_c49, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c48_1_c49 : Collide n_c48_1 n_c49 ⟨false, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 48 st. 1 only, one under čl. 49 only): no
priority rule settles the collision. -/
theorem genuine_c48_1_c49 : GenuineConflictAt n_c48_1 n_c49 ⟨false, false, true, true⟩ :=
  ⟨collide_c48_1_c49, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c33_1_k1_c48_1 : Collide n_c33_1_k1 n_c48_1 ⟨true, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 33 st. 1 clause 1 only, one under čl. 48 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c33_1_k1_c48_1 : GenuineConflictAt n_c33_1_k1 n_c48_1 ⟨true, false, true, false⟩ :=
  ⟨collide_c33_1_k1_c48_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BrckoZzo33
