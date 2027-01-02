import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkNvo29

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-nvo-29.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Odluka o standardima i normativima visokog obrazovanja 13/26 čl. 29 st. 1: librarians and senior library clerks, by the number of full-time students.

* act: Odluka o standardima i normativima za obavljanje djelatnosti visokog obrazovanja na području Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona Goražde 13/26; jurisdiction `canton-bosansko-podrinjski`, rank `bylaw`;
  version: 13/26 as published (no amending act found).
* situation: The library of a higher education institution, by its number of enrolled full-time students.
* measures: broj upisanih redovnih studenata (student; čl. 29 st. 1: "utvrđuje se na osnovu broja upisanih redovnih studenata").
* gap domain: every higher education institution: st. 1 sets the number on the basis of the enrolled full-time students (čl. 29 st. 1: "Broj uposlenih bibliotekara i viših knjižničara utvrđuje se na osnovu broja upisanih redovnih studenata").
* reading: Measure: the enrolled full-time students, a whole number. 'Do 250' includes 250, because the next row starts at 251; both ends of the two middle rows are included.
* reading: The outcome is the pair of numbers in one row; st. 2 adds senior library clerks by the size of the collection and is not a second number for the same collection.
* not modelled (unsupported): čl. 29 st. 2, "za svakih narednih 20.000 inventarnih jedinica sistematizira po jedan viši knjižničar": a computed number, in units of the library's collection.
* not modelled (unsupported): čl. 41 st. 3, "Od 1000 do 2000 korisnika | 1 | 1": counted in library users, a unit the tool does not take; compared by hand with this table and within itself (MH-3490).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkNvo29

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Odluka o standardima i normativima za obavljanje djelatnosti visokog obrazovanja na području Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw, act := "Odluka o standardima i normativima za obavljanje djelatnosti visokog obrazovanja na području Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of librarians and of senior library clerks. -/
inductive Outcome where
  /-- 1 | - -/
  | b1v0
  /-- 1 | 1 -/
  | b1v1
  /-- 2 | 1 -/
  | b2v1
  /-- 2 | 2 -/
  | b2v2
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj upisanih redovnih studenata", unit := "student" }]

/-- čl. 29 st. 1 row 1, its own conditions: "Do 250 studenata | 1 | -" -/
def c29_1_r1 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 row 1", [⟨fun _ => true, (.atom (.cmp 0 .le 250 "student"))⟩], Outcome.b1v0⟩
def g29_1_r1 : FRule Features Outcome := c29_1_r1
/-- čl. 29 st. 1 row 2, its own conditions: "Od 251 do 500 studenata | 1 | 1" -/
def c29_1_r2 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 251 "student")) (.atom (.cmp 0 .le 500 "student")))⟩], Outcome.b1v1⟩
def g29_1_r2 : FRule Features Outcome := c29_1_r2
/-- čl. 29 st. 1 row 3, its own conditions: "Od 501 do 1000 studenata | 2 | 1" -/
def c29_1_r3 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 501 "student")) (.atom (.cmp 0 .le 1000 "student")))⟩], Outcome.b2v1⟩
def g29_1_r3 : FRule Features Outcome := c29_1_r3
/-- čl. 29 st. 1 row 4, its own conditions: "Više od 1000 studenata | 2 | 2" -/
def c29_1_r4 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 row 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 1000 "student"))⟩], Outcome.b2v2⟩
def g29_1_r4 : FRule Features Outcome := c29_1_r4

def rules : List (FRule Features Outcome) :=
  [g29_1_r1, g29_1_r2, g29_1_r3, g29_1_r4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every higher education institution: st. 1 sets the number on the basis of the enrolled full-time students. -/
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

theorem text_reach_c29_1_r1 : Text.g29_1_r1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_r1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_r2 : Text.g29_1_r2.Holds a0 (Logic.vecFun [251]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_r2.cond a0) = .found [[251]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_r3 : Text.g29_1_r3.Holds a0 (Logic.vecFun [501]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_r3.cond a0) = .found [[501]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_r4 : Text.g29_1_r4.Holds a0 (Logic.vecFun [1001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_r4.cond a0) = .found [[1001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BpkNvo29
