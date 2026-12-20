import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkZg59

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-zg-59.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK Zakon o građenju čl. 59 st. 2–4: whether a building for which no use permit was issued may be entered in the land register, by the day it was built and whether it has a building permit.

* act: Zakon o građenju, Službene novine Srednjobosanskog kantona 10/14, 1/25; jurisdiction `canton-srednjobosanski`, rank `law`;
  version: the corpus text of 10/14 with the Zakon o dopunama 1/25 applied (čl. 59 is 10/14 text, unchanged by 1/25).
* situation: A building for which no use permit (upotrebna dozvola) was issued, whose entry in the land register is sought, by the day it was built (days from 1. 1. 1900) and whether it has a building permit (odobrenje za građenje).
* measures: dan izgradnje građevine (dan od 1.1.1900; čl. 59 st. 3: "građevine izgrađene do 23. maja 1974. godine").
* feature `odobrenje` (yes/no): građevina posjeduje odobrenje za građenje (čl. 59 st. 4: "uz uvjet da posjeduje odobrenje za građenje").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: čl. 59 names no domain of buildings it undertakes to decide in full; st. 2 is the general rule for every building without a use permit, so a gap search would find nothing it does not already cover.
* reading: Every situation is a building for which no use permit was issued, the condition of čl. 59 st. 2 ('Građevina za koju nije izdana upotrebna dozvola'), so that condition holds in every situation and is the situation type, not a feature; st. 3 and st. 4 are written as exceptions to st. 2 and so concern the same buildings.
* reading: The day of building is counted in whole calendar days from 1. 1. 1900; 'do 23. maja 1974.' includes that day (le 27170), 'poslije 23. maja1974' excludes it (gt 27170) and 'do 31. decembra 1991.' includes the last day (le 33601). The printed '23. maja1974' (no space) is read as the date 23. 5. 1974 (corpus notes, MH-199).
* reading: The outcomes exclude each other for one building (Outcomes.exact): st. 2 forbids the entry ('ne može se upisati'); st. 3 and st. 4 allow it on the document of the spatial planning authority ('mogu se upisati'), each 'Izuzetno od odredbi stava (2)', an express exception that the grid's priority verdict (lex specialis on conditions) should confirm.
* reading: st. 3 names no building-permit condition; st. 4 does ('uz uvjet da posjeduje odobrenje za građenje'). The document's evidence list of st. 6 (which names the building permit among the proofs 'kojom se potvrđuje da su ispunjeni uvjeti iz prethodnih stavova') is read as proving the conditions of each paragraph, not as adding a permit condition to st. 3.
* not modelled (unsupported): čl. 59 st. 5, "Za građevine kod kojih je došlo do odstupanja (nadogradnja, proširenje, promjena namjene) kod izgradnje u odnosu na odobrenje za građenje": a procedure for buildings that departed from their permit, not an outcome on the entry; the departure is a fact the schedule does not model.
* not modelled (unsupported): čl. 59 st. 6, "Isprave iz stava (3) ovoga člana nadležni organ će izdati nakon provedenog postupka": the procedure and proofs for the document of st. 3, not a rule on the entry.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkZg59

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o građenju (Službene novine Srednjobosanskog kantona 10/14, 1/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o građenju",
    gazette := "Službene novine Srednjobosanskog kantona 10/14, 1/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- građevina posjeduje odobrenje za građenje (čl. 59 st. 4: "uz uvjet da posjeduje odobrenje za građenje") -/
  odobrenje : Bool
  deriving DecidableEq, Repr

/-- odobrenje = false -/
def a0 : Features := ⟨false⟩
/-- odobrenje = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the building may be entered in the land register (on the document of the spatial planning authority) or not. -/
inductive Outcome where
  /-- ne može se upisati u zemljišne knjige -/
  | neUpis
  /-- mogu se upisati u zemljišnu knjigu na osnovu isprave -/
  | upis
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dan izgradnje građevine", unit := "dan od 1.1.1900" }]

/-- čl. 59 st. 2, its own conditions: "Građevina za koju nije izdana upotrebna dozvola ne može se upisati u zemljišne knjige." -/
def c59_2 : FRule Features Outcome :=
  ⟨"čl. 59 st. 2", [⟨fun _ => true, .always⟩], Outcome.neUpis⟩
def g59_2 : FRule Features Outcome := c59_2
/-- čl. 59 st. 3, its own conditions: "Izuzetno od odredbi stava (2) ovoga člana, građevine izgrađene do 23. maja 1974. godine mogu se upisati u zemljišnu knjigu na osnovu isprave, izdate od nadležnog organa za prostorno uređenje, kojom se potvrđuje da je građevina izgrađena prije utvrđenog roka." -/
def c59_3 : FRule Features Outcome :=
  ⟨"čl. 59 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .le 27170 "dan od 1.1.1900"))⟩], Outcome.upis⟩
def g59_3 : FRule Features Outcome := c59_3
/-- čl. 59 st. 4, its own conditions: "Izuzetno od odredbi spomenutog stava (2) ovoga člana, građevine izgrađene poslije 23. maja1974 a do 31. decembra 1991. godine, uz uvjet da posjeduje odobrenje za građenje mogu se upisati u zemljišnu knjigu na osnovu isprave, izdate od nadležnog organa za prostorno uređenje kojom se potvrđuje da je građevina izgrađena u utvrđenom razdoblju." -/
def c59_4 : FRule Features Outcome :=
  ⟨"čl. 59 st. 4", [⟨fun f => decide (f.odobrenje = true), (.and (.atom (.cmp 0 .gt 27170 "dan od 1.1.1900")) (.atom (.cmp 0 .le 33601 "dan od 1.1.1900")))⟩], Outcome.upis⟩
def g59_4 : FRule Features Outcome := c59_4

def rules : List (FRule Features Outcome) :=
  [g59_2, g59_3, g59_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 59 st. 2", "čl. 59 st. 3"),
      ([0], "čl. 59 st. 3", "čl. 59 st. 2")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 59 st. 2", "čl. 59 st. 3"),
      ([0], "čl. 59 st. 3", "čl. 59 st. 2"),
      ([27171], "čl. 59 st. 2", "čl. 59 st. 4"),
      ([27171], "čl. 59 st. 4", "čl. 59 st. 2")] := by decide

theorem text_reach_c59_2 : Text.g59_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g59_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c59_3 : Text.g59_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g59_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c59_4 : Text.g59_4.Holds a1 (Logic.vecFun [27171]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g59_4.cond a1) = .found [[27171]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A building for which no use permit (upotrebna dozvola) was issued, whose entry in the land register is sought, by the day it was built (days from 1. 1. 1900) and whether it has a building permit (odobrenje za građenje). -/
structure BuildingWithoutUsePermit where
  /-- građevina posjeduje odobrenje za građenje -/
  odobrenje : Bool
  /-- dan izgradnje građevine, in dan od 1.1.1900 -/
  izgradjena : Nat
  deriving DecidableEq, Repr

/-- The measures of a `BuildingWithoutUsePermit`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading BuildingWithoutUsePermit where
  measures := Text.measures
  read s _ := s.izgradjena
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `BuildingWithoutUsePermit`. -/
def feat (s : BuildingWithoutUsePermit) : Features := ⟨s.odobrenje⟩

/-- čl. 59 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c59_2 : Norm BuildingWithoutUsePermit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 59 st. 2") Text.c59_2 []

/-- čl. 59 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c59_3 : Norm BuildingWithoutUsePermit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 59 st. 3") Text.c59_3 []

/-- čl. 59 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c59_4 : Norm BuildingWithoutUsePermit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 59 st. 4") Text.c59_4 []

theorem collide_c59_2_c59_3 : Collide n_c59_2 n_c59_3 ⟨false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 59 st. 3 is strictly narrower than čl. 59 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c59_2_c59_3 : Settled n_c59_3 n_c59_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 27171⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c59_2_c59_3 : ¬ GenuineConflict n_c59_2 n_c59_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c59_2_c59_3)

theorem collide_c59_2_c59_4 : Collide n_c59_2 n_c59_4 ⟨true, 27171⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 59 st. 4 is strictly narrower than čl. 59 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c59_2_c59_4 : Settled n_c59_4 n_c59_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c59_2_c59_4 : ¬ GenuineConflict n_c59_2 n_c59_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c59_2_c59_4)

end BihLaw.Discovery.SbkZg59
