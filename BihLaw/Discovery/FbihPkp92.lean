import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPkp92

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pkp-92.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o kancelarijskom poslovanju čl. 92 st. 1: the format of each form, by its number.

* act: Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 96/19, 91/23; jurisdiction `fbih`, rank `bylaw`;
  version: 96/19 with 91/23 applied (not an official consolidated text; 91/23 left this article as it was).
* situation: A form (obrazac) printed for the rulebook, by its number.
* measures: .
* feature `form` (`f1` (1), `f2` (2), `f3` (3), `f4` (4), `f5` (5), `f6` (6), `f7` (7), `f8` (8), `f9` (9), `f10` (10), `f11` (11), `f12` (12), `f13` (13), `f14` (14), `f15` (15), `f16` (16), `f17` (17), `f18` (18)): broj obrasca (čl. 92 st. 1: "izrađuju se u sljedećim formatima").
* the search runs once per feature assignment (18, `assignments`), each a threshold grid.
* gap domain: every numbered form of the rulebook (čl. 92 st. 1: "izrađuju se u sljedećim formatima").
* reading: A form is made in one format: two different formats for one number clash (Outcomes.exact).
* reading: Form 2 is the receipt stamp (čl. 32 st. 7), a pattern for a stamp and not a printed form; no item names it. The annex is not in the corpus, so the uncovered form is reported and not recorded as a gap.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPkp92

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 96/19, 91/23). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

/-- broj obrasca (čl. 92 st. 1: "izrađuju se u sljedećim formatima"). -/
inductive FormNo where
  /-- 1 (čl. 92 st. 1 tač. e) -/
  | f1
  /-- 2 (čl. 32 st. 7) -/
  | f2
  /-- 3 (čl. 92 st. 1 tač. a) -/
  | f3
  /-- 4 (čl. 92 st. 1 tač. a) -/
  | f4
  /-- 5 (čl. 92 st. 1 tač. b) -/
  | f5
  /-- 6 (čl. 92 st. 1 tač. c) -/
  | f6
  /-- 7 (čl. 92 st. 1 tač. d) -/
  | f7
  /-- 8 (čl. 92 st. 1 tač. d) -/
  | f8
  /-- 9 (čl. 92 st. 1 tač. d) -/
  | f9
  /-- 10 (čl. 92 st. 1 tač. d) -/
  | f10
  /-- 11 (čl. 92 st. 1 tač. c) -/
  | f11
  /-- 12 (čl. 92 st. 1 tač. c) -/
  | f12
  /-- 13 (čl. 92 st. 1 tač. d) -/
  | f13
  /-- 14 (čl. 92 st. 1 tač. b) -/
  | f14
  /-- 15 (čl. 92 st. 1 tač. e) -/
  | f15
  /-- 16 (čl. 92 st. 1 tač. d) -/
  | f16
  /-- 17 (čl. 92 st. 1 tač. c) -/
  | f17
  /-- 18 (čl. 92 st. 1 tač. e) -/
  | f18
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- broj obrasca (čl. 92 st. 1: "izrađuju se u sljedećim formatima") -/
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
/-- form = f17 -/
def a16 : Features := ⟨.f17⟩
/-- form = f18 -/
def a17 : Features := ⟨.f18⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the format in which the form is made. -/
inductive Outcome where
  /-- vodoravnom formatu 50 x 40 cm -/
  | big
  /-- vodoravnom formatu A-3 -/
  | a3
  /-- vodoravnom formatu A- 4 -/
  | a4h
  /-- uspravnom formatu A-4 -/
  | a4v
  /-- vodoravnom formatu A-5 -/
  | a5h
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 92 st. 1 tač. a, its own conditions: "obrasci br. 3. i 4. u vodoravnom formatu 50 x 40 cm" | "obrasci br. 3. i 4. u vodoravnom formatu 50 x 40 cm" -/
def c92_1_a : FRule Features Outcome :=
  ⟨"čl. 92 st. 1 tač. a", [⟨fun f => decide (f.form = .f3), .always⟩, ⟨fun f => decide (f.form = .f4), .always⟩], Outcome.big⟩
def g92_1_a : FRule Features Outcome := c92_1_a
/-- čl. 92 st. 1 tač. b, its own conditions: "obrasci br. 5. i 14. u vodoravnom formatu A-3" | "obrasci br. 5. i 14. u vodoravnom formatu A-3" -/
def c92_1_b : FRule Features Outcome :=
  ⟨"čl. 92 st. 1 tač. b", [⟨fun f => decide (f.form = .f5), .always⟩, ⟨fun f => decide (f.form = .f14), .always⟩], Outcome.a3⟩
def g92_1_b : FRule Features Outcome := c92_1_b
/-- čl. 92 st. 1 tač. c, its own conditions: "obrasci br. 6., 11., 12. i 17. u vodoravnom formatu A- 4" | "obrasci br. 6., 11., 12. i 17. u vodoravnom formatu A- 4" | "obrasci br. 6., 11., 12. i 17. u vodoravnom formatu A- 4" | "obrasci br. 6., 11., 12. i 17. u vodoravnom formatu A- 4" -/
def c92_1_c : FRule Features Outcome :=
  ⟨"čl. 92 st. 1 tač. c", [⟨fun f => decide (f.form = .f6), .always⟩, ⟨fun f => decide (f.form = .f11), .always⟩, ⟨fun f => decide (f.form = .f12), .always⟩, ⟨fun f => decide (f.form = .f17), .always⟩], Outcome.a4h⟩
def g92_1_c : FRule Features Outcome := c92_1_c
/-- čl. 92 st. 1 tač. d, its own conditions: "obrasci br. 7., 8., 9., 10., 13. i 16. u uspravnom formatu A-4" | "obrasci br. 7., 8., 9., 10., 13. i 16. u uspravnom formatu A-4" | "obrasci br. 7., 8., 9., 10., 13. i 16. u uspravnom formatu A-4" | "obrasci br. 7., 8., 9., 10., 13. i 16. u uspravnom formatu A-4" | "obrasci br. 7., 8., 9., 10., 13. i 16. u uspravnom formatu A-4" | "obrasci br. 7., 8., 9., 10., 13. i 16. u uspravnom formatu A-4" -/
def c92_1_d : FRule Features Outcome :=
  ⟨"čl. 92 st. 1 tač. d", [⟨fun f => decide (f.form = .f7), .always⟩, ⟨fun f => decide (f.form = .f8), .always⟩, ⟨fun f => decide (f.form = .f9), .always⟩, ⟨fun f => decide (f.form = .f10), .always⟩, ⟨fun f => decide (f.form = .f13), .always⟩, ⟨fun f => decide (f.form = .f16), .always⟩], Outcome.a4v⟩
def g92_1_d : FRule Features Outcome := c92_1_d
/-- čl. 92 st. 1 tač. e, its own conditions: "obrasci br. 1., 15. i 18. u vodoravnom formatu A-5" | "obrasci br. 1., 15. i 18. u vodoravnom formatu A-5" | "obrasci br. 1., 15. i 18. u vodoravnom formatu A-5" -/
def c92_1_e : FRule Features Outcome :=
  ⟨"čl. 92 st. 1 tač. e", [⟨fun f => decide (f.form = .f1), .always⟩, ⟨fun f => decide (f.form = .f15), .always⟩, ⟨fun f => decide (f.form = .f18), .always⟩], Outcome.a5h⟩
def g92_1_e : FRule Features Outcome := c92_1_e

def rules : List (FRule Features Outcome) :=
  [g92_1_a, g92_1_b, g92_1_c, g92_1_d, g92_1_e]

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

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: no two rules give different outcomes for any value. -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: values of the domain with no outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .found [[]] := by decide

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

/-- Text, a16: every value of the domain has an outcome. -/
theorem text_gaps_16 : checkGaps (Text.schedule.at a16) Text.domain = .none := by decide

/-- Text, a17: every value of the domain has an outcome. -/
theorem text_gaps_17 : checkGaps (Text.schedule.at a17) Text.domain = .none := by decide

theorem text_reach_c92_1_a : Text.g92_1_a.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g92_1_a.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c92_1_b : Text.g92_1_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g92_1_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c92_1_c : Text.g92_1_c.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g92_1_c.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c92_1_d : Text.g92_1_d.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g92_1_d.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c92_1_e : Text.g92_1_e.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g92_1_e.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihPkp92
