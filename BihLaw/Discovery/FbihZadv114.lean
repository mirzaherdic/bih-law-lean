import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZadv114

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zadv-114.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o advokaturi čl. 114 st. 5 and čl. 119 st. 2: disciplinary fines by person and gravity of the breach.

* act: Zakon o advokaturi Federacije Bosne i Hercegovine, Službene novine Federacije BiH 1/25; jurisdiction `fbih`, rank `law`;
  version: 1/25 as adopted (Parliament's text, not compared with the gazette pages).
* situation: A disciplinary breach fined under the law, by who committed it and how grave it is.
* measures: .
* feature `lawyer` (yes/no): počinilac je advokat (inače stručni saradnik ili pripravnik) (čl. 114 st. 5: "Advokatu se za lakšu disciplinsku povredu može izreći novčana kazna").
* feature `grave` (yes/no): teža disciplinska povreda (čl. 114 st. 5: "za težu disciplinsku povredu").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every disciplinary breach of a lawyer, legal associate or trainee (čl. 111 st. 2: "Advokati odgovaraju za lakše i teže povrede dužnosti i ugled advokature.").
* reading: Čl. 119 st. 1 applies the provisions on lawyers to associates and trainees; st. 2 sets their fines, so čl. 114 st. 5 ('Advokatu') is read for lawyers only.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZadv114

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o advokaturi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 1/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- počinilac je advokat (inače stručni saradnik ili pripravnik) (čl. 114 st. 5: "Advokatu se za lakšu disciplinsku povredu može izreći novčana kazna") -/
  lawyer : Bool
  /-- teža disciplinska povreda (čl. 114 st. 5: "za težu disciplinsku povredu") -/
  grave : Bool
  deriving DecidableEq, Repr

/-- lawyer = false, grave = false -/
def a0 : Features := ⟨false, false⟩
/-- lawyer = false, grave = true -/
def a1 : Features := ⟨false, true⟩
/-- lawyer = true, grave = false -/
def a2 : Features := ⟨true, false⟩
/-- lawyer = true, grave = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- range of the fine. -/
inductive Outcome where
  /-- od 100 KM do 2.000 KM -/
  | a
  /-- od 500 KM do 10.000 KM -/
  | b
  /-- od 50 KM do 1.000 KM -/
  | c
  /-- od 250 KM do 5.000 KM -/
  | d
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 114 st. 5 clause 1, its own conditions: "Advokatu se za lakšu disciplinsku povredu može izreći novčana kazna od 100 KM do 2.000 KM" -/
def c114_5_k1 : FRule Features Outcome :=
  ⟨"čl. 114 st. 5 clause 1", [⟨fun f => decide (f.lawyer = true) && decide (f.grave = false), .always⟩], Outcome.a⟩
def g114_5_k1 : FRule Features Outcome := c114_5_k1
/-- čl. 114 st. 5, its own conditions: "Advokatu se za lakšu disciplinsku povredu može izreći novčana kazna od 100 KM do 2.000 KM, a za težu disciplinsku povredu novčana kazna od 500 KM do 10.000 KM." -/
def c114_5 : FRule Features Outcome :=
  ⟨"čl. 114 st. 5", [⟨fun f => decide (f.lawyer = true) && decide (f.grave = true), .always⟩], Outcome.b⟩
def g114_5 : FRule Features Outcome := c114_5
/-- čl. 119 st. 2, its own conditions: "Advokatskom stručnom saradniku i advokatskom pripravniku može se za lakšu disciplinsku povredu izreći novčana kazna od 50 KM do 1.000 KM" -/
def c119_2 : FRule Features Outcome :=
  ⟨"čl. 119 st. 2", [⟨fun f => decide (f.lawyer = false) && decide (f.grave = false), .always⟩], Outcome.c⟩
def g119_2 : FRule Features Outcome := c119_2
/-- čl. 119, its own conditions: "Advokatskom stručnom saradniku i advokatskom pripravniku može se za lakšu disciplinsku povredu izreći novčana kazna od 50 KM do 1.000 KM i za težu disciplinsku povredu novčana kazna od 250 KM do 5.000 KM." -/
def c119 : FRule Features Outcome :=
  ⟨"čl. 119", [⟨fun f => decide (f.lawyer = false) && decide (f.grave = true), .always⟩], Outcome.d⟩
def g119 : FRule Features Outcome := c119

def rules : List (FRule Features Outcome) :=
  [g114_5_k1, g114_5, g119_2, g119]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every disciplinary breach of a lawyer, legal associate or trainee. -/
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

theorem text_reach_c114_5_k1 : Text.g114_5_k1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g114_5_k1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c114_5 : Text.g114_5.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g114_5.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c119_2 : Text.g119_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g119_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c119 : Text.g119.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g119.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZadv114
