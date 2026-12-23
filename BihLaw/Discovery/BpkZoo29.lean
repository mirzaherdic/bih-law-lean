import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZoo29

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zoo-29.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o osnovnom odgoju i obrazovanju čl. 29 st. 3: the largest number of regular lessons in a day, by grade.

* act: Закон о основном одгоју и образовању, Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 5/16 (Serbian edition, Cyrillic) with 9/20, 8/23 and 6/25 applied.
* situation: A pupil of a primary school, by the grade attended (I to IX).
* measures: .
* feature `grade` (`g1` (I), `g2` (II), `g3` (III), `g4` (IV), `g5` (V), `g6` (VI), `g7` (VII), `g8` (VIII), `g9` (IX)): razred (čl. 29 st. 3: "ученици од I до III разреда").
* the search runs once per feature assignment (9, `assignments`), each a threshold grid.
* gap domain: every pupil of grades I to IX (čl. 29 st. 3: "у току дана ученици од I до III разреда не могу имати више од 4").
* reading: Each band is written out grade by grade, so that a grade in two bands or in none is found. 'завршног разреда' is grade IX: compulsory schooling lasts nine years (čl. 6 st. 1) and čl. 59 names grades up to IX.
* reading: The weekly caps stand in the same sentence on the same three bands (20, 26, 30 lessons), so the bands' answer holds for them too. The daily caps are the searched outcome because ', односно' splits the sentence before each weekly number.
* not modelled (unsupported): čl. 29 st. 3 sentence 2, "30 часова седмично": the weekly caps 20, 26 and 30: the second limit of each band, not a second rule; the same bands decide.
* not modelled (unsupported): čl. 105 st. 5 tač. a, "ученици имају више од наставним планом и програмом предвиђених часова": the offence measures the lessons against the curriculum, a computed value, not against the caps.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZoo29

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о основном одгоју и образовању (Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25", article }

/-- razred (čl. 29 st. 3: "ученици од I до III разреда"). -/
inductive Grade where
  /-- I (čl. 59 st. 2) -/
  | g1
  /-- II (čl. 59 st. 2) -/
  | g2
  /-- III (čl. 59 st. 2) -/
  | g3
  /-- IV (čl. 59 st. 2) -/
  | g4
  /-- V (čl. 59 st. 5) -/
  | g5
  /-- VI (čl. 59 st. 5) -/
  | g6
  /-- VII (čl. 59 st. 5) -/
  | g7
  /-- VIII (čl. 59 st. 5) -/
  | g8
  /-- IX (čl. 59 st. 5) -/
  | g9
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- razred (čl. 29 st. 3: "ученици од I до III разреда") -/
  grade : Grade
  deriving DecidableEq, Repr

/-- grade = g1 -/
def a0 : Features := ⟨.g1⟩
/-- grade = g2 -/
def a1 : Features := ⟨.g2⟩
/-- grade = g3 -/
def a2 : Features := ⟨.g3⟩
/-- grade = g4 -/
def a3 : Features := ⟨.g4⟩
/-- grade = g5 -/
def a4 : Features := ⟨.g5⟩
/-- grade = g6 -/
def a5 : Features := ⟨.g6⟩
/-- grade = g7 -/
def a6 : Features := ⟨.g7⟩
/-- grade = g8 -/
def a7 : Features := ⟨.g8⟩
/-- grade = g9 -/
def a8 : Features := ⟨.g9⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the daily cap on regular lessons. -/
inductive Outcome where
  /-- више од 4 -/
  | four
  /-- више од 6 часова -/
  | six
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 29 st. 3 sentence 2 clause 1, its own conditions: "ученици од I до III разреда не могу имати више од 4" | "ученици од I до III разреда не могу имати више од 4" | "ученици од I до III разреда не могу имати више од 4" -/
def c29_3_s2_k1 : FRule Features Outcome :=
  ⟨"čl. 29 st. 3 sentence 2 clause 1", [⟨fun f => decide (f.grade = .g1), .always⟩, ⟨fun f => decide (f.grade = .g2), .always⟩, ⟨fun f => decide (f.grade = .g3), .always⟩], Outcome.four⟩
def g29_3_s2_k1 : FRule Features Outcome := c29_3_s2_k1
/-- čl. 29 st. 3 sentence 2 clause 3, its own conditions: "од IV до VI разреда више од 6 часова редовне наставе дневно" | "од IV до VI разреда више од 6 часова редовне наставе дневно" | "од IV до VI разреда више од 6 часова редовне наставе дневно" -/
def c29_3_s2_k3 : FRule Features Outcome :=
  ⟨"čl. 29 st. 3 sentence 2 clause 3", [⟨fun f => decide (f.grade = .g4), .always⟩, ⟨fun f => decide (f.grade = .g5), .always⟩, ⟨fun f => decide (f.grade = .g6), .always⟩], Outcome.six⟩
def g29_3_s2_k3 : FRule Features Outcome := c29_3_s2_k3
/-- čl. 29 st. 3 sentence 2 clause 4, its own conditions: "од VII до завршног разреда више од 6 часова редовне наставе дневно" | "од VII до завршног разреда више од 6 часова редовне наставе дневно" | "од VII до завршног разреда више од 6 часова редовне наставе дневно" -/
def c29_3_s2_k4 : FRule Features Outcome :=
  ⟨"čl. 29 st. 3 sentence 2 clause 4", [⟨fun f => decide (f.grade = .g7), .always⟩, ⟨fun f => decide (f.grade = .g8), .always⟩, ⟨fun f => decide (f.grade = .g9), .always⟩], Outcome.six⟩
def g29_3_s2_k4 : FRule Features Outcome := c29_3_s2_k4

def rules : List (FRule Features Outcome) :=
  [g29_3_s2_k1, g29_3_s2_k3, g29_3_s2_k4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every pupil of grades I to IX. -/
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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c29_3_s2_k1 : Text.g29_3_s2_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_3_s2_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_3_s2_k3 : Text.g29_3_s2_k3.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_3_s2_k3.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_3_s2_k4 : Text.g29_3_s2_k4.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_3_s2_k4.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BpkZoo29
