import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo618

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-618.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 618 st. 3 and 620 st. 4: may the customer rescind the contract for work because of a defect.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text to 57/89 (ekavian edition of a Serbian Government body) with FBiH 29/03 and 42/11; the articles RBiH 2/92 and 13/93 or SRJ 31/93 reworded are left out of the corpus.
* situation: A defect of the work done, notified in time, by whether its removal requires excessive costs and the contractor therefore refused it, and whether it is insignificant.
* measures: .
* feature `excessive` (yes/no): the removal requires excessive costs and the contractor refused it (čl. 618 st. 3: "Ako uklanjanje nedostatka zahteva preterane troškove, poslenik može odbiti da ga izvrši, ali u tom slučaju naručiocu pripada, po njegovom izboru, pravo na sniženje naknade ili raskid ugovora, kao i pravo na naknadu štete.").
* feature `insignificant` (yes/no): the defect is insignificant (čl. 620 st. 4: "Kad se radi o neznatnom nedostatku, naručilac se ne može koristiti pravom na raskid ugovora.").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the other cases in which the customer may rescind (čl. 608, 609, 619, 620 st. 3, 629) turn on periods and open terms; read by hand.
* reading: 'Preterani troškovi' and 'neznatan nedostatak' are open terms, taken here as facts of the case; neither implies the other.
* reading: The outcome is the state of the right to rescind, so the permission and the prohibition are two fixed values.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo618

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the removal requires excessive costs and the contractor refused it (čl. 618 st. 3: "Ako uklanjanje nedostatka zahteva preterane troškove, poslenik može odbiti da ga izvrši, ali u tom slučaju naručiocu pripada, po njegovom izboru, pravo na sniženje naknade ili raskid ugovora, kao i pravo na naknadu štete.") -/
  excessive : Bool
  /-- the defect is insignificant (čl. 620 st. 4: "Kad se radi o neznatnom nedostatku, naručilac se ne može koristiti pravom na raskid ugovora.") -/
  insignificant : Bool
  deriving DecidableEq, Repr

/-- excessive = false, insignificant = false -/
def a0 : Features := ⟨false, false⟩
/-- excessive = false, insignificant = true -/
def a1 : Features := ⟨false, true⟩
/-- excessive = true, insignificant = false -/
def a2 : Features := ⟨true, false⟩
/-- excessive = true, insignificant = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the customer has the right to rescind. -/
inductive Outcome where
  /-- pravo na sniženje naknade ili raskid ugovora -/
  | right
  /-- ne može koristiti pravom na raskid ugovora -/
  | none
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 618 st. 3, its own conditions: "Ako uklanjanje nedostatka zahteva preterane troškove, poslenik može odbiti da ga izvrši, ali u tom slučaju naručiocu pripada, po njegovom izboru, pravo na sniženje naknade ili raskid ugovora, kao i pravo na naknadu štete." -/
def c618_3 : FRule Features Outcome :=
  ⟨"čl. 618 st. 3", [⟨fun f => decide (f.excessive = true), .always⟩], Outcome.right⟩
def g618_3 : FRule Features Outcome := c618_3
/-- čl. 620 st. 4, its own conditions: "Kad se radi o neznatnom nedostatku, naručilac se ne može koristiti pravom na raskid ugovora." -/
def c620_4 : FRule Features Outcome :=
  ⟨"čl. 620 st. 4", [⟨fun f => decide (f.insignificant = true), .always⟩], Outcome.none⟩
def g620_4 : FRule Features Outcome := c620_4

def rules : List (FRule Features Outcome) :=
  [g618_3, g620_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 618 st. 3", "čl. 620 st. 4"),
      ([], "čl. 620 st. 4", "čl. 618 st. 3")] := by decide

theorem text_reach_c618_3 : Text.g618_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g618_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c620_4 : Text.g620_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g620_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A defect of the work done, notified in time, by whether its removal requires excessive costs and the contractor therefore refused it, and whether it is insignificant. -/
structure WorkDefect where
  /-- the removal requires excessive costs and the contractor refused it -/
  excessive : Bool
  /-- the defect is insignificant -/
  insignificant : Bool
  deriving DecidableEq, Repr

/-- The measures of a `WorkDefect`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading WorkDefect where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `WorkDefect`. -/
def feat (s : WorkDefect) : Features := ⟨s.excessive, s.insignificant⟩

/-- čl. 618 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c618_3 : Norm WorkDefect Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 618 st. 3") Text.c618_3 []

/-- čl. 620 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c620_4 : Norm WorkDefect Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 620 st. 4") Text.c620_4 []

theorem collide_c618_3_c620_4 : Collide n_c618_3 n_c620_4 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 618 st. 3 only, one under čl. 620 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c618_3_c620_4 : GenuineConflictAt n_c618_3 n_c620_4 ⟨true, true⟩ :=
  ⟨collide_c618_3_c620_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZoo618
