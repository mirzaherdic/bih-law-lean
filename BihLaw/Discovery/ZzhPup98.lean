import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhPup98

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-pup-98.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽZH Pravilnik o uredskom poslovanju čl. 98 st. 1: the format of each form, by its number.

* act: Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj, Narodne novine Županije Zapadnohercegovačke 1/21; jurisdiction `canton-zapadnohercegovacki`, rank `bylaw`;
  version: 1/21 as published.
* situation: A form (obrazac) printed for the rulebook, by its number.
* measures: .
* feature `form` (`f1` (1), `f2` (2), `f3` (3), `f4` (4), `f5` (5), `f6` (6), `f7` (7), `f8` (8), `f9` (9), `f10` (10), `f11` (11), `f12` (12), `f13` (13), `f14` (14), `f15` (15), `f16` (16)): broj obrasca (čl. 98 st. 1: "Obrasci predviđeni ovim pravilnikom izrađuju se u sljedećim formatima").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* gap domain: every numbered form of the rulebook (čl. 98 st. 1: "Obrasci predviđeni ovim pravilnikom izrađuju se u sljedećim formatima").
* reading: A form is made in one format: two different formats for one number clash (Outcomes.exact).
* reading: Form 16 (the receipt of čl. 94 st. 3) is in the domain because the lead-in speaks of all forms the rulebook provides for; no item names it. The printed annex, which may show its size, is not in the corpus, so the uncovered form is reported and not recorded as a gap.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhPup98

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 1/21). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- broj obrasca (čl. 98 st. 1: "Obrasci predviđeni ovim pravilnikom izrađuju se u sljedećim formatima"). -/
inductive FormNo where
  /-- 1 (čl. 98 st. 1 tač. a) -/
  | f1
  /-- 2 (čl. 98 st. 1 tač. a) -/
  | f2
  /-- 3 (čl. 98 st. 1 tač. b) -/
  | f3
  /-- 4 (čl. 98 st. 1 tač. c) -/
  | f4
  /-- 5 (čl. 98 st. 1 tač. d) -/
  | f5
  /-- 6 (čl. 98 st. 1 tač. d) -/
  | f6
  /-- 7 (čl. 98 st. 1 tač. c) -/
  | f7
  /-- 8 (čl. 98 st. 1 tač. c) -/
  | f8
  /-- 9 (čl. 98 st. 1 tač. d) -/
  | f9
  /-- 10 (čl. 98 st. 1 tač. c) -/
  | f10
  /-- 11 (čl. 98 st. 1 tač. e) -/
  | f11
  /-- 12 (čl. 98 st. 1 tač. f) -/
  | f12
  /-- 13 (čl. 98 st. 1 tač. d) -/
  | f13
  /-- 14 (čl. 98 st. 1 tač. d) -/
  | f14
  /-- 15 (čl. 98 st. 1 tač. d) -/
  | f15
  /-- 16 (čl. 94 st. 3) -/
  | f16
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- broj obrasca (čl. 98 st. 1: "Obrasci predviđeni ovim pravilnikom izrađuju se u sljedećim formatima") -/
  form : FormNo
  deriving DecidableEq, Repr

/-- form = f1 -/
def a0 : Features := ⟨.f1⟩
/-- form = f2 -/
def a1 : Features := ⟨.f2⟩
/-- form = f3 -/
def a2 : Features := ⟨.f3⟩
/-- form = f4 -/
def a3 : Features := ⟨.f4⟩
/-- form = f5 -/
def a4 : Features := ⟨.f5⟩
/-- form = f6 -/
def a5 : Features := ⟨.f6⟩
/-- form = f7 -/
def a6 : Features := ⟨.f7⟩
/-- form = f8 -/
def a7 : Features := ⟨.f8⟩
/-- form = f9 -/
def a8 : Features := ⟨.f9⟩
/-- form = f10 -/
def a9 : Features := ⟨.f10⟩
/-- form = f11 -/
def a10 : Features := ⟨.f11⟩
/-- form = f12 -/
def a11 : Features := ⟨.f12⟩
/-- form = f13 -/
def a12 : Features := ⟨.f13⟩
/-- form = f14 -/
def a13 : Features := ⟨.f14⟩
/-- form = f15 -/
def a14 : Features := ⟨.f15⟩
/-- form = f16 -/
def a15 : Features := ⟨.f16⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the format in which the form is made. -/
inductive Outcome where
  /-- vodoravnom formatu 50x40 cm -/
  | big
  /-- vodoravnom formatu A-3 -/
  | a3
  /-- vodoravnom formatu A-4 -/
  | a4h
  /-- okomitom formatu A-4 -/
  | a4v
  /-- vodoravnom formatu A-5 -/
  | a5h
  /-- vodoravnom formatu 7x3 cm -/
  | stamp
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 98 st. 1 tač. a, its own conditions: "obrasci broj 1 i 2 u vodoravnom formatu 50x40 cm" | "obrasci broj 1 i 2 u vodoravnom formatu 50x40 cm" -/
def c98_1_a : FRule Features Outcome :=
  ⟨"čl. 98 st. 1 tač. a", [⟨fun f => decide (f.form = .f1), .always⟩, ⟨fun f => decide (f.form = .f2), .always⟩], Outcome.big⟩
def g98_1_a : FRule Features Outcome := c98_1_a
/-- čl. 98 st. 1 tač. b, its own conditions: "obrazac broj 3 u vodoravnom formatu A-3" -/
def c98_1_b : FRule Features Outcome :=
  ⟨"čl. 98 st. 1 tač. b", [⟨fun f => decide (f.form = .f3), .always⟩], Outcome.a3⟩
def g98_1_b : FRule Features Outcome := c98_1_b
/-- čl. 98 st. 1 tač. c, its own conditions: "obrasci broj 4,7,8 i 10 u vodoravnom formatu A-4" | "obrasci broj 4,7,8 i 10 u vodoravnom formatu A-4" | "obrasci broj 4,7,8 i 10 u vodoravnom formatu A-4" | "obrasci broj 4,7,8 i 10 u vodoravnom formatu A-4" -/
def c98_1_c : FRule Features Outcome :=
  ⟨"čl. 98 st. 1 tač. c", [⟨fun f => decide (f.form = .f4), .always⟩, ⟨fun f => decide (f.form = .f7), .always⟩, ⟨fun f => decide (f.form = .f8), .always⟩, ⟨fun f => decide (f.form = .f10), .always⟩], Outcome.a4h⟩
def g98_1_c : FRule Features Outcome := c98_1_c
/-- čl. 98 st. 1 tač. d, its own conditions: "obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu A-4" | "obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu A-4" | "obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu A-4" | "obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu A-4" | "obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu A-4" | "obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu A-4" -/
def c98_1_d : FRule Features Outcome :=
  ⟨"čl. 98 st. 1 tač. d", [⟨fun f => decide (f.form = .f5), .always⟩, ⟨fun f => decide (f.form = .f6), .always⟩, ⟨fun f => decide (f.form = .f9), .always⟩, ⟨fun f => decide (f.form = .f13), .always⟩, ⟨fun f => decide (f.form = .f14), .always⟩, ⟨fun f => decide (f.form = .f15), .always⟩], Outcome.a4v⟩
def g98_1_d : FRule Features Outcome := c98_1_d
/-- čl. 98 st. 1 tač. e, its own conditions: "obrasci broj 11 i 15 u vodoravnom formatu A-5" | "obrasci broj 11 i 15 u vodoravnom formatu A-5" -/
def c98_1_e : FRule Features Outcome :=
  ⟨"čl. 98 st. 1 tač. e", [⟨fun f => decide (f.form = .f11), .always⟩, ⟨fun f => decide (f.form = .f15), .always⟩], Outcome.a5h⟩
def g98_1_e : FRule Features Outcome := c98_1_e
/-- čl. 98 st. 1 tač. f, its own conditions: "obrazac broj 12 u vodoravnom formatu 7x3 cm" -/
def c98_1_f : FRule Features Outcome :=
  ⟨"čl. 98 st. 1 tač. f", [⟨fun f => decide (f.form = .f12), .always⟩], Outcome.stamp⟩
def g98_1_f : FRule Features Outcome := c98_1_f

def rules : List (FRule Features Outcome) :=
  [g98_1_a, g98_1_b, g98_1_c, g98_1_d, g98_1_e, g98_1_f]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every numbered form of the rulebook. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 98 st. 1 tač. d", "čl. 98 st. 1 tač. e"),
      ([], "čl. 98 st. 1 tač. e", "čl. 98 st. 1 tač. d")] := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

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

/-- Text, a15: values of the domain with no outcome. -/
theorem text_gaps_15 : checkGaps (Text.schedule.at a15) Text.domain = .found [[]] := by decide

theorem text_reach_c98_1_a : Text.g98_1_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g98_1_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c98_1_b : Text.g98_1_b.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g98_1_b.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c98_1_c : Text.g98_1_c.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g98_1_c.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c98_1_d : Text.g98_1_d.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g98_1_d.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c98_1_e : Text.g98_1_e.Holds a10 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g98_1_e.cond a10) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c98_1_f : Text.g98_1_f.Holds a11 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g98_1_f.cond a11) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A form (obrazac) printed for the rulebook, by its number. -/
structure Form where
  /-- broj obrasca -/
  form : FormNo
  deriving DecidableEq, Repr

/-- The measures of a `Form`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Form where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.f1⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Form`. -/
def feat (s : Form) : Features := ⟨s.form⟩

/-- čl. 98 st. 1 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c98_1_d : Norm Form Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 98 st. 1 tač. d") Text.c98_1_d []

/-- čl. 98 st. 1 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c98_1_e : Norm Form Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 98 st. 1 tač. e") Text.c98_1_e []

theorem collide_c98_1_d_c98_1_e : Collide n_c98_1_d n_c98_1_e ⟨.f15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 98 st. 1 tač. d only, one under čl. 98 st. 1 tač. e only): no
priority rule settles the collision. -/
theorem genuine_c98_1_d_c98_1_e : GenuineConflictAt n_c98_1_d n_c98_1_e ⟨.f15⟩ :=
  ⟨collide_c98_1_d_c98_1_e, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.f5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.f11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZzhPup98
