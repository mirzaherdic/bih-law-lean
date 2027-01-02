import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsNvo21

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-nvo-21.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS Normativi i standardi 41/26 čl. 21 st. 1: staff of the student office, by the number of students.

* act: Normativi i standardi za obavljanje djelatnosti visokog obrazovanja na području Kantona Sarajevo, Službene novine Kantona Sarajevo 41/26; jurisdiction `canton-sarajevo`, rank `bylaw`;
  version: 41/26 as published (no amending act found, MH-3009).
* situation: The student office of a higher education institution or member, by its number of enrolled students.
* measures: broj studenata (student; čl. 21 st. 1: "Broj studenata | Broj ostalih zaposlenika u studentskoj službi").
* gap domain: every student office: st. 1 sets the number of employees on the basis of the enrolled students (čl. 21 st. 1: "Broj zaposlenika u studentskim službama utvrđuje se na bazi upisanih studenata").
* reading: Measure: the enrolled students of all the cycles and programmes st. 1 lists, a whole number. 'do 350' includes 350, because the next row starts at 351; both ends of the two middle rows are included.
* reading: The last row gives four employees from 1.301 students; st. 2 adds to that number and is not a second number for the same office.
* not modelled (unsupported): čl. 21 st. 2, "za svakih narednih 500 studenata vrši prijem jednog zaposlenika": a computed number: one more employee for each further 500 students.
* not modelled (unsupported): čl. 21 st. 3, "mogu imati i veći broj zaposlenika naznačenih u tabeli iz stava (1) ovog člana": a permission to exceed the table for specific needs, no count.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsNvo21

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Normativi i standardi za obavljanje djelatnosti visokog obrazovanja na području Kantona Sarajevo (Službene novine Kantona Sarajevo 41/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw, act := "Normativi i standardi za obavljanje djelatnosti visokog obrazovanja na području Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 41/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of employees of the student office, its head included. -/
inductive Outcome where
  /-- 1 -/
  | n1
  /-- 2 -/
  | n2
  /-- 3 -/
  | n3
  /-- 4 -/
  | n4
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj studenata", unit := "student" }]

/-- čl. 21 st. 1 row 1, its own conditions: "do 350 studenata | 1" -/
def c21_1_r1 : FRule Features Outcome :=
  ⟨"čl. 21 st. 1 row 1", [⟨fun _ => true, (.atom (.cmp 0 .le 350 "student"))⟩], Outcome.n1⟩
def g21_1_r1 : FRule Features Outcome := c21_1_r1
/-- čl. 21 st. 1 row 2, its own conditions: "od 351 do 800 studenata | 2" -/
def c21_1_r2 : FRule Features Outcome :=
  ⟨"čl. 21 st. 1 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 351 "student")) (.atom (.cmp 0 .le 800 "student")))⟩], Outcome.n2⟩
def g21_1_r2 : FRule Features Outcome := c21_1_r2
/-- čl. 21 st. 1 row 3, its own conditions: "od 801 do 1.300 studenata | 3" -/
def c21_1_r3 : FRule Features Outcome :=
  ⟨"čl. 21 st. 1 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 801 "student")) (.atom (.cmp 0 .le 1300 "student")))⟩], Outcome.n3⟩
def g21_1_r3 : FRule Features Outcome := c21_1_r3
/-- čl. 21 st. 1 row 4, its own conditions: "od 1.301 i više studenata | 4" -/
def c21_1_r4 : FRule Features Outcome :=
  ⟨"čl. 21 st. 1 row 4", [⟨fun _ => true, (.atom (.cmp 0 .ge 1301 "student"))⟩], Outcome.n4⟩
def g21_1_r4 : FRule Features Outcome := c21_1_r4

def rules : List (FRule Features Outcome) :=
  [g21_1_r1, g21_1_r2, g21_1_r3, g21_1_r4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every student office: st. 1 sets the number of employees on the basis of the enrolled students. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c21_1_r1 : Text.g21_1_r1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_1_r1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_1_r2 : Text.g21_1_r2.Holds a0 (Logic.vecFun [351]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_1_r2.cond a0) = .found [[351]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_1_r3 : Text.g21_1_r3.Holds a0 (Logic.vecFun [801]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_1_r3.cond a0) = .found [[801]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_1_r4 : Text.g21_1_r4.Holds a0 (Logic.vecFun [1301]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_1_r4.cond a0) = .found [[1301]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsNvo21
